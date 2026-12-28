#!/usr/bin/env python3
"""Open-source Cocoa XIB 3.0 -> NSKeyedArchiver .nib compiler (ibtool-compatible).

Compiles Xcode Interface Builder 3.0 Cocoa .xib XML files into standard macOS
NSKeyedArchiver binary plist .nib files loadable by AppKit/NSNib/NSIBObjectData.

Usage:
    xib2nib.py [ibtool flags...] --compile <output.nib> <input.xib>
    xib2nib.py <input.xib> <output.nib>
"""

import os
import plistlib
import sys
import xml.etree.ElementTree as ET


class KeyedArchiver:
    """Minimal NSKeyedArchiver producing binary plist ($archiver/$objects/$top)."""

    def __init__(self):
        self.objects = ["$null"]
        self._class_uids = {}
        self._str_uids = {}
        self._obj_uids = {}

    def _add(self, val):
        uid = plistlib.UID(len(self.objects))
        self.objects.append(val)
        return uid

    def ref_class(self, name, superclasses):
        key = (name, tuple(superclasses))
        if key not in self._class_uids:
            self._class_uids[key] = self._add({
                "$classname": name,
                "$classes": [name] + list(superclasses),
            })
        return self._class_uids[key]

    def ref_str(self, s):
        if s is None:
            return plistlib.UID(0)
        if s not in self._str_uids:
            self._str_uids[s] = self._add(str(s))
        return self._str_uids[s]

    def ref_array(self, items, mutable=False):
        cls = self.ref_class("NSMutableArray", ["NSArray", "NSObject"]) if mutable else self.ref_class("NSArray", ["NSObject"])
        return self._add({
            "$class": cls,
            "NS.objects": list(items),
        })

    def ref_set(self, items, mutable=False):
        cls = self.ref_class("NSMutableSet", ["NSSet", "NSObject"]) if mutable else self.ref_class("NSSet", ["NSObject"])
        return self._add({
            "$class": cls,
            "NS.objects": list(items),
        })

    def reserve(self, key_obj=None):
        uid = plistlib.UID(len(self.objects))
        self.objects.append({})
        if key_obj is not None:
            self._obj_uids[key_obj] = uid
        return uid

    def fill(self, uid, cls_name, superclasses, fields):
        d = {"$class": self.ref_class(cls_name, superclasses)}
        d.update(fields)
        self.objects[uid.data] = d
        return uid

    def make(self, cls_name, superclasses, fields):
        uid = self.reserve()
        return self.fill(uid, cls_name, superclasses, fields)

    def dump(self, root_uid):
        archive = {
            "$version": 100000,
            "$archiver": "NSKeyedArchiver",
            "$top": {"IB.objectdata": root_uid},
            "$objects": self.objects,
        }
        return plistlib.dumps(archive, fmt=plistlib.FMT_BINARY)


# Class hierarchy map for NSKeyedArchiver $classes metadata
CLASS_HIERARCHY = {
    "NSObject": [],
    "NSResponder": ["NSObject"],
    "NSView": ["NSResponder", "NSObject"],
    "NSCustomObject": ["NSObject"],
    "NSCustomView": ["NSView", "NSResponder", "NSObject"],
    "NSClassSwapper": ["NSObject"],
    "NSWindowTemplate": ["NSObject"],
    "NSMenu": ["NSObject"],
    "NSMenuItem": ["NSObject"],
    "NSControl": ["NSView", "NSResponder", "NSObject"],
    "NSButton": ["NSControl", "NSView", "NSResponder", "NSObject"],
    "NSPopUpButton": ["NSButton", "NSControl", "NSView", "NSResponder", "NSObject"],
    "NSTextField": ["NSControl", "NSView", "NSResponder", "NSObject"],
    "NSSecureTextField": ["NSTextField", "NSControl", "NSView", "NSResponder", "NSObject"],
    "NSSearchField": ["NSTextField", "NSControl", "NSView", "NSResponder", "NSObject"],
    "NSComboBox": ["NSTextField", "NSControl", "NSView", "NSResponder", "NSObject"],
    "NSSlider": ["NSControl", "NSView", "NSResponder", "NSObject"],
    "NSStepper": ["NSControl", "NSView", "NSResponder", "NSObject"],
    "NSImageView": ["NSControl", "NSView", "NSResponder", "NSObject"],
    "NSScroller": ["NSControl", "NSView", "NSResponder", "NSObject"],
    "NSSegmentedControl": ["NSControl", "NSView", "NSResponder", "NSObject"],
    "NSColorWell": ["NSControl", "NSView", "NSResponder", "NSObject"],
    "NSDatePicker": ["NSControl", "NSView", "NSResponder", "NSObject"],
    "NSLevelIndicator": ["NSControl", "NSView", "NSResponder", "NSObject"],
    "NSMatrix": ["NSControl", "NSView", "NSResponder", "NSObject"],
    "NSTableView": ["NSControl", "NSView", "NSResponder", "NSObject"],
    "NSOutlineView": ["NSTableView", "NSControl", "NSView", "NSResponder", "NSObject"],
    "NSTableHeaderView": ["NSView", "NSResponder", "NSObject"],
    "NSTableColumn": ["NSObject"],
    "NSScrollView": ["NSView", "NSResponder", "NSObject"],
    "NSClipView": ["NSView", "NSResponder", "NSObject"],
    "NSBox": ["NSView", "NSResponder", "NSObject"],
    "NSTabView": ["NSView", "NSResponder", "NSObject"],
    "NSTabViewItem": ["NSObject"],
    "NSSplitView": ["NSView", "NSResponder", "NSObject"],
    "NSProgressIndicator": ["NSView", "NSResponder", "NSObject"],
    "NSVisualEffectView": ["NSView", "NSResponder", "NSObject"],
    "NSStackView": ["NSView", "NSResponder", "NSObject"],
    "NSOpenGLView": ["NSView", "NSResponder", "NSObject"],
    "NSTextView": ["NSText", "NSView", "NSResponder", "NSObject"],
    "NSText": ["NSView", "NSResponder", "NSObject"],
    "NSCell": ["NSObject"],
    "NSActionCell": ["NSCell", "NSObject"],
    "NSButtonCell": ["NSActionCell", "NSCell", "NSObject"],
    "NSPopUpButtonCell": ["NSMenuItemCell", "NSButtonCell", "NSActionCell", "NSCell", "NSObject"],
    "NSTextFieldCell": ["NSActionCell", "NSCell", "NSObject"],
    "NSSecureTextFieldCell": ["NSTextFieldCell", "NSActionCell", "NSCell", "NSObject"],
    "NSSearchFieldCell": ["NSTextFieldCell", "NSActionCell", "NSCell", "NSObject"],
    "NSComboBoxCell": ["NSTextFieldCell", "NSActionCell", "NSCell", "NSObject"],
    "NSSliderCell": ["NSActionCell", "NSCell", "NSObject"],
    "NSStepperCell": ["NSActionCell", "NSCell", "NSObject"],
    "NSImageCell": ["NSCell", "NSObject"],
    "NSTableHeaderCell": ["NSTextFieldCell", "NSActionCell", "NSCell", "NSObject"],
    "NSColor": ["NSObject"],
    "NSFont": ["NSObject"],
    "NSNumberFormatter": ["NSFormatter", "NSObject"],
    "NSNibOutletConnector": ["NSNibConnector", "NSObject"],
    "NSNibControlConnector": ["NSNibConnector", "NSObject"],
    "NSLayoutConstraint": ["NSObject"],
    "NSIBObjectData": ["NSObject"],
}

LAYOUT_ATTRIBUTES = {
    "left": 1, "right": 2, "top": 3, "bottom": 4,
    "leading": 5, "trailing": 6, "width": 7, "height": 8,
    "centerX": 9, "centerY": 10, "baseline": 11, "lastBaseline": 11,
    "firstBaseline": 12,
}

LAYOUT_RELATIONS = {
    "lessThanOrEqual": -1,
    "equal": 0,
    "greaterThanOrEqual": 1,
}

SYSTEM_MENU_NAMES = {
    "main": "_NSMainMenu",
    "apple": "_NSAppleMenu",
    "window": "_NSWindowsMenu",
    "services": "_NSServicesMenu",
    "help": "_NSHelpMenu",
    "font": "_NSFontMenu",
    "recentDocuments": "_NSRecentDocumentsMenu",
}

TAG_TO_CLASS = {
    "view": "NSView",
    "customView": "NSCustomView",
    "button": "NSButton",
    "popUpButton": "NSPopUpButton",
    "textField": "NSTextField",
    "secureTextField": "NSSecureTextField",
    "searchField": "NSSearchField",
    "comboBox": "NSComboBox",
    "slider": "NSSlider",
    "stepper": "NSStepper",
    "imageView": "NSImageView",
    "scroller": "NSScroller",
    "segmentedControl": "NSSegmentedControl",
    "colorWell": "NSColorWell",
    "datePicker": "NSDatePicker",
    "levelIndicator": "NSLevelIndicator",
    "matrix": "NSMatrix",
    "tableView": "NSTableView",
    "outlineView": "NSOutlineView",
    "tableHeaderView": "NSTableHeaderView",
    "scrollView": "NSScrollView",
    "clipView": "NSClipView",
    "box": "NSBox",
    "tabView": "NSTabView",
    "splitView": "NSSplitView",
    "progressIndicator": "NSProgressIndicator",
    "visualEffectView": "NSVisualEffectView",
    "stackView": "NSStackView",
    "openGLView": "NSOpenGLView",
    "textView": "NSTextView",
    "buttonCell": "NSButtonCell",
    "popUpButtonCell": "NSPopUpButtonCell",
    "textFieldCell": "NSTextFieldCell",
    "secureTextFieldCell": "NSSecureTextFieldCell",
    "searchFieldCell": "NSSearchFieldCell",
    "comboBoxCell": "NSComboBoxCell",
    "sliderCell": "NSSliderCell",
    "stepperCell": "NSStepperCell",
    "imageCell": "NSImageCell",
    "tableHeaderCell": "NSTableHeaderCell",
    "menu": "NSMenu",
    "menuItem": "NSMenuItem",
    "window": "NSWindowTemplate",
    "customObject": "NSCustomObject",
    "tableColumn": "NSTableColumn",
    "tabViewItem": "NSTabViewItem",
    "numberFormatter": "NSNumberFormatter",
    "constraint": "NSLayoutConstraint",
}

NON_OBJECT_TAGS = {
    "rect", "size", "point", "color", "font", "autoresizingMask", "behavior",
    "modifierMask", "windowStyleMask", "windowPositionMask", "connections",
    "outlet", "action", "binding", "constraints", "subviews",
    "items", "tableColumns", "tabViewItems", "segments", "segment", "image",
    "string", "real", "integer", "boolean", "dictionary", "array", "mutableArray",
    "userDefinedRuntimeAttributes", "userDefinedRuntimeAttribute", "metadata",
    "dependencies", "deployment", "development", "plugIn", "capability",
    "resources", "objects", "accessibility", "edgeInsets", "contentFilters",
    "backgroundFilters", "shadow", "fontDescription", "attributedString",
    "fragment", "paragraphStyle", "tabStops", "sortDescriptorPrototype",
    "prototypeCellViews", "tableCellView", "headerView", "cornerView",
    "layoutManager", "textStorage", "textContainer", "allowedInputSourceLocales",
}


def parse_float(val, default=0.0):
    try:
        return float(val)
    except (TypeError, ValueError):
        return default


def parse_int(val, default=0):
    try:
        return int(val)
    except (TypeError, ValueError):
        return default


def rect_str(el):
    if el is None:
        return "{{0, 0}, {100, 100}}"
    x = parse_float(el.attrib.get("x", 0))
    y = parse_float(el.attrib.get("y", 0))
    w = parse_float(el.attrib.get("width", 0))
    h = parse_float(el.attrib.get("height", 0))
    return f"{{{{{x:g}, {y:g}}}, {{{w:g}, {h:g}}}}}"


def size_str(el, default="{0, 0}"):
    if el is None:
        return default
    w = parse_float(el.attrib.get("width", 0))
    h = parse_float(el.attrib.get("height", 0))
    return f"{{{w:g}, {h:g}}}"


def find_child(el, tag, key=None):
    for c in el:
        if c.tag == tag and (key is None or c.attrib.get("key") == key):
            return c
    return None


def modifier_mask(el):
    mm = find_child(el, "modifierMask")
    if mm is None:
        return 1 << 20  # NSCommandKeyMask default for key equivalents if present
    mask = 0
    if mm.attrib.get("shift") == "YES":
        mask |= 1 << 17
    if mm.attrib.get("control") == "YES":
        mask |= 1 << 18
    if mm.attrib.get("option") == "YES":
        mask |= 1 << 19
    if mm.attrib.get("command") == "YES":
        mask |= 1 << 20
    return mask


def window_style_mask(el):
    sm = find_child(el, "windowStyleMask")
    if sm is None:
        return 1 | 2 | 4 | 8  # titled|closable|miniaturizable|resizable
    mask = 0
    if sm.attrib.get("titled") == "YES":
        mask |= 1 << 0
    if sm.attrib.get("closable") == "YES":
        mask |= 1 << 1
    if sm.attrib.get("miniaturizable") == "YES":
        mask |= 1 << 2
    if sm.attrib.get("resizable") == "YES":
        mask |= 1 << 3
    if sm.attrib.get("texturedBackground") == "YES":
        mask |= 1 << 8
    if sm.attrib.get("utility") == "YES":
        mask |= 1 << 4
    if sm.attrib.get("nonactivatingPanel") == "YES":
        mask |= 1 << 7
    if sm.attrib.get("HUD") == "YES":
        mask |= 1 << 13
    if sm.attrib.get("fullSizeContentView") == "YES":
        mask |= 1 << 15
    return mask


def autoresizing_vflags(el):
    # NSView vFlags: low 6 bits are autoresizing mask; bit 31 = hidden (0x80000000)
    vflags = 0
    am = find_child(el, "autoresizingMask")
    if am is not None:
        if am.attrib.get("flexibleMaxX") == "YES":
            vflags |= 1 << 2
        if am.attrib.get("flexibleMinX") == "YES":
            vflags |= 1 << 0
        if am.attrib.get("widthSizable") == "YES":
            vflags |= 1 << 1
        if am.attrib.get("flexibleMinY") == "YES":
            vflags |= 1 << 3
        if am.attrib.get("heightSizable") == "YES":
            vflags |= 1 << 4
        if am.attrib.get("flexibleMaxY") == "YES":
            vflags |= 1 << 5
    if el.attrib.get("hidden") == "YES":
        vflags |= 0x80000000
    # bit 8 (0x100) marks autoresizesSubviews in AppKit NSvFlags
    if el.attrib.get("autoresizesSubviews", "YES") != "NO":
        vflags |= 0x100
    return vflags


class XibCompiler:
    def __init__(self, root):
        self.root = root
        self.ar = KeyedArchiver()
        self.id_to_uid = {}
        self.id_to_el = {}
        self.obj_parents = []  # (obj_uid, parent_uid)
        self.names = []        # (obj_uid, name_str)
        self.connections = []  # connector_uids
        self.visible_windows = []
        self.oids = []         # (obj_uid, oid_int)
        self.next_oid = 100
        self.pending_connections = []  # (src_id, conn_el)

    def _alloc_oid(self, uid):
        oid = self.next_oid
        self.next_oid += 1
        self.oids.append((uid, oid))
        return oid

    def _record_connections(self, el):
        el_id = el.attrib.get("id")
        conns = find_child(el, "connections")
        if conns is not None and el_id:
            for c in conns:
                if c.tag in ("outlet", "action"):
                    self.pending_connections.append((el_id, c))

    def _pre_register(self, el):
        el_id = el.attrib.get("id")
        if el_id and el.tag in TAG_TO_CLASS and el_id not in self.id_to_uid:
            self.id_to_uid[el_id] = self.ar.reserve()
            self.id_to_el[el_id] = el
        for c in el:
            self._pre_register(c)

    def _get_or_make_uid(self, el):
        el_id = el.attrib.get("id")
        if el_id and el_id in self.id_to_uid:
            return self.id_to_uid[el_id]
        uid = self.ar.reserve()
        if el_id:
            self.id_to_uid[el_id] = uid
        return uid

    def _encode_view_common(self, el, superview_uid=None, window_uid=None):
        fields = {}
        frame_el = find_child(el, "rect", "frame")
        if frame_el is not None:
            fields["NSFrame"] = self.ar.ref_str(rect_str(frame_el))
        else:
            fields["NSFrame"] = self.ar.ref_str("{{0, 0}, {100, 100}}")
        fields["NSvFlags"] = autoresizing_vflags(el)
        if "tag" in el.attrib:
            fields["NSTag"] = parse_int(el.attrib["tag"])
        if "identifier" in el.attrib:
            fields["NSUserInterfaceItemIdentifier"] = self.ar.ref_str(el.attrib["identifier"])
        if el.attrib.get("translatesAutoresizingMaskIntoConstraints") == "NO":
            fields["NSDoNotTranslateAutoresizingMask"] = True
        if superview_uid is not None:
            fields["NSSuperview"] = superview_uid
        return fields

    def _encode_cell(self, el, parent_uid):
        uid = self._get_or_make_uid(el)
        self._alloc_oid(uid)
        self._record_connections(el)
        tag = el.tag
        base_cls = TAG_TO_CLASS.get(tag, "NSCell")
        custom_cls = el.attrib.get("customClass")
        fields = {}
        # NSCell flags: bit 30 (0x40000000) enabled, bit 29 editable, bit 28 selectable
        cflags = 0
        if el.attrib.get("enabled", "YES") != "NO":
            cflags |= 0x40000000
        if el.attrib.get("editable") == "YES":
            cflags |= 0x20000000
        if el.attrib.get("selectable") == "YES":
            cflags |= 0x10000000
        if el.attrib.get("bordered") == "YES":
            cflags |= 0x04000000
        if el.attrib.get("bezeled") == "YES":
            cflags |= 0x02000000
        if el.attrib.get("state") == "on":
            cflags |= 0x80000000
        fields["NSCellFlags"] = cflags
        fields["NSCellFlags2"] = 0

        title = el.attrib.get("title")
        if title is not None:
            fields["NSContents"] = self.ar.ref_str(title)
        if "alternateTitle" in el.attrib:
            fields["NSAlternateContents"] = self.ar.ref_str(el.attrib["alternateTitle"])
        if "placeholderString" in el.attrib:
            fields["NSPlaceholderString"] = self.ar.ref_str(el.attrib["placeholderString"])
        if "keyEquivalent" in el.attrib:
            fields["NSKeyEquivalent"] = self.ar.ref_str(el.attrib["keyEquivalent"])
        if el.attrib.get("drawsBackground") == "YES":
            fields["NSDrawsBackground"] = True
        if tag == "sliderCell":
            fields["NSMinValue"] = parse_float(el.attrib.get("minValue", 0.0))
            fields["NSMaxValue"] = parse_float(el.attrib.get("maxValue", 100.0))
            fields["NSNumberOfTickMarks"] = parse_int(el.attrib.get("numberOfTickMarks", 0))
            if el.attrib.get("allowsTickMarkValuesOnly") == "YES":
                fields["NSAllowsTickMarkValuesOnly"] = True
        if tag == "popUpButtonCell":
            fields["NSPullDown"] = el.attrib.get("pullsDown") == "YES"
            menu_el = find_child(el, "menu")
            if menu_el is not None:
                m_uid = self._encode_object(menu_el, uid)
                fields["NSMenu"] = m_uid
        if tag == "buttonCell":
            fields["NSButtonFlags"] = 0x08000000
            fields["NSButtonFlags2"] = 0

        if custom_cls and custom_cls != base_cls:
            fields["NSClassName"] = self.ar.ref_str(custom_cls)
            fields["NSOriginalClassName"] = self.ar.ref_str(base_cls)
            self.ar.fill(uid, "NSClassSwapper", CLASS_HIERARCHY["NSClassSwapper"], fields)
        else:
            self.ar.fill(uid, base_cls, CLASS_HIERARCHY.get(base_cls, ["NSObject"]), fields)
        if parent_uid is not None:
            self.obj_parents.append((uid, parent_uid))
        return uid

    def _encode_constraint(self, el, owner_view_uid):
        uid = self._get_or_make_uid(el)
        self._alloc_oid(uid)
        self._record_connections(el)
        first_id = el.attrib.get("firstItem")
        first_uid = self.id_to_uid.get(first_id) if first_id else owner_view_uid
        if first_uid is None:
            first_uid = owner_view_uid
        first_attr = LAYOUT_ATTRIBUTES.get(el.attrib.get("firstAttribute", ""), 0)

        second_id = el.attrib.get("secondItem")
        second_attr_name = el.attrib.get("secondAttribute")
        second_uid = None
        second_attr = 0
        if second_id:
            second_uid = self.id_to_uid.get(second_id)
            second_attr = LAYOUT_ATTRIBUTES.get(second_attr_name or "", 0)
        elif second_attr_name:
            second_uid = owner_view_uid
            second_attr = LAYOUT_ATTRIBUTES.get(second_attr_name, 0)

        fields = {
            "NSFirstItem": first_uid,
            "NSFirstAttribute": first_attr,
            "NSFirstAttributeV2": first_attr,
            "NSRelation": LAYOUT_RELATIONS.get(el.attrib.get("relation", "equal"), 0),
            "NSShouldBeArchived": True,
        }
        if second_uid is not None:
            fields["NSSecondItem"] = second_uid
            fields["NSSecondAttribute"] = second_attr
            fields["NSSecondAttributeV2"] = second_attr

        mult_str = el.attrib.get("multiplier")
        if mult_str:
            if ":" in mult_str:
                parts = mult_str.split(":", 1)
                denom = parse_float(parts[1], 1.0)
                fields["NSMultiplier"] = parse_float(parts[0], 1.0) / (denom if denom != 0 else 1.0)
            else:
                fields["NSMultiplier"] = parse_float(mult_str, 1.0)

        const_str = el.attrib.get("constant")
        if const_str in ("standard", "symbolic"):
            fields["NSSymbolicConstant"] = self.ar.ref_str("NSSpace")
        elif const_str is not None:
            cval = parse_float(const_str, 0.0)
            fields["NSConstant"] = cval
            fields["NSConstantV2"] = cval

        if "priority" in el.attrib:
            fields["NSPriority"] = parse_float(el.attrib["priority"], 1000.0)
        if "identifier" in el.attrib:
            fields["NSLayoutIdentifier"] = self.ar.ref_str(el.attrib["identifier"])

        self.ar.fill(uid, "NSLayoutConstraint", CLASS_HIERARCHY["NSLayoutConstraint"], fields)
        if owner_view_uid is not None:
            self.obj_parents.append((uid, owner_view_uid))
        return uid

    def _encode_object(self, el, parent_uid, window_uid=None, superview_uid=None):
        tag = el.tag
        if tag in NON_OBJECT_TAGS:
            return None
        uid = self._get_or_make_uid(el)
        self._alloc_oid(uid)
        self._record_connections(el)

        if tag == "customObject":
            cls_name = el.attrib.get("customClass", "NSObject")
            el_id = el.attrib.get("id")
            if el_id == "-3":
                cls_name = "NSApplication"
            elif el_id == "-1":
                cls_name = "NSObject"
            self.ar.fill(uid, "NSCustomObject", CLASS_HIERARCHY["NSCustomObject"], {
                "NSClassName": self.ar.ref_str(cls_name),
            })
            if parent_uid is not None:
                self.obj_parents.append((uid, parent_uid))
            return uid

        if tag == "menu":
            items_el = find_child(el, "items")
            item_uids = []
            if items_el is not None:
                for it in items_el:
                    if it.tag == "menuItem":
                        iu = self._encode_object(it, uid)
                        if iu is not None:
                            item_uids.append(iu)
            fields = {
                "NSTitle": self.ar.ref_str(el.attrib.get("title", "")),
                "NSMenuItems": self.ar.ref_array(item_uids, mutable=True),
            }
            if el.attrib.get("autoenablesItems") == "NO":
                fields["NSNoAutoenable"] = True
            sys_menu = el.attrib.get("systemMenu")
            if sys_menu in SYSTEM_MENU_NAMES:
                fields["NSName"] = self.ar.ref_str(SYSTEM_MENU_NAMES[sys_menu])
            elif el.attrib.get("title") == "AMainMenu":
                fields["NSName"] = self.ar.ref_str("_NSMainMenu")
            if "identifier" in el.attrib:
                fields["NSMenuIdentifier"] = self.ar.ref_str(el.attrib["identifier"])
            self.ar.fill(uid, "NSMenu", CLASS_HIERARCHY["NSMenu"], fields)
            if parent_uid is not None:
                self.obj_parents.append((uid, parent_uid))
            return uid

        if tag == "menuItem":
            fields = {
                "NSTitle": self.ar.ref_str(el.attrib.get("title", "")),
                "NSKeyEquiv": self.ar.ref_str(el.attrib.get("keyEquivalent", "")),
                "NSKeyEquivModMask": modifier_mask(el) if el.attrib.get("keyEquivalent") else 0,
                "NSTag": parse_int(el.attrib.get("tag", 0)),
            }
            if el.attrib.get("isSeparatorItem") == "YES":
                fields["NSIsSeparator"] = True
            if el.attrib.get("hidden") == "YES":
                fields["NSIsHidden"] = True
            if el.attrib.get("enabled") == "NO":
                fields["NSIsDisabled"] = True
            if el.attrib.get("state") == "on":
                fields["NSState"] = 1
            sub = find_child(el, "menu")
            if sub is not None:
                sub_uid = self._encode_object(sub, uid)
                fields["NSSubmenu"] = sub_uid
            self.ar.fill(uid, "NSMenuItem", CLASS_HIERARCHY["NSMenuItem"], fields)
            if parent_uid is not None:
                self.obj_parents.append((uid, parent_uid))
            return uid

        if tag == "window":
            content_el = find_child(el, "view", "contentView")
            if content_el is None:
                content_el = find_child(el, "view")
            content_uid = self._encode_object(content_el, uid, window_uid=uid) if content_el is not None else plistlib.UID(0)
            rect_el = find_child(el, "rect", "contentRect")
            screen_el = find_child(el, "rect", "screenRect")
            min_el = find_child(el, "value", "minSize")
            max_el = find_child(el, "value", "maxSize")
            win_cls = el.attrib.get("customClass", "NSWindow")
            # NSWTFlags: bit 29 = releasedWhenClosed, bit 30 = hidesOnDeactivate, bit 31 = deferred
            wt_flags = 0
            if el.attrib.get("releasedWhenClosed", "YES") != "NO":
                wt_flags |= 1 << 29
            if el.attrib.get("hidesOnDeactivate") == "YES":
                wt_flags |= 1 << 30
            if el.attrib.get("oneShot", "YES") != "NO":
                wt_flags |= 1 << 28
            fields = {
                "NSWindowClass": self.ar.ref_str(win_cls),
                "NSViewClass": self.ar.ref_str("NSView"),
                "NSWindowTitle": self.ar.ref_str(el.attrib.get("title", "")),
                "NSWindowRect": self.ar.ref_str(rect_str(rect_el)),
                "NSScreenRect": self.ar.ref_str(rect_str(screen_el) if screen_el is not None else "{{0, 0}, {1280, 800}}"),
                "NSWindowStyleMask": window_style_mask(el),
                "NSWindowBacking": 2,  # NSBackingStoreBuffered
                "NSWTFlags": wt_flags,
                "NSWindowView": content_uid,
                "NSMinSize": self.ar.ref_str(size_str(min_el, "{0, 0}")),
                "NSMaxSize": self.ar.ref_str(size_str(max_el, "{10000000, 10000000}")),
            }
            if "frameAutosaveName" in el.attrib:
                fields["NSFrameAutosaveName"] = self.ar.ref_str(el.attrib["frameAutosaveName"])
            if "identifier" in el.attrib:
                fields["NSUserInterfaceItemIdentifier"] = self.ar.ref_str(el.attrib["identifier"])
            self.ar.fill(uid, "NSWindowTemplate", CLASS_HIERARCHY["NSWindowTemplate"], fields)
            if el.attrib.get("visibleAtLaunch", "YES") != "NO":
                self.visible_windows.append(uid)
            if parent_uid is not None:
                self.obj_parents.append((uid, parent_uid))
            return uid

        if tag == "tableColumn":
            hdr_el = find_child(el, "tableHeaderCell")
            data_el = find_child(el, "textFieldCell")
            if data_el is None:
                data_el = find_child(el, "buttonCell")
            if data_el is None:
                data_el = find_child(el, "imageCell")
            fields = {
                "NSIdentifier": self.ar.ref_str(el.attrib.get("identifier", "")),
                "NSWidth": parse_float(el.attrib.get("width", 100.0)),
                "NSMinWidth": parse_float(el.attrib.get("minWidth", 10.0)),
                "NSMaxWidth": parse_float(el.attrib.get("maxWidth", 1000.0)),
                "NSIsResizeable": True,
                "NSIsEditable": el.attrib.get("editable", "YES") != "NO",
            }
            if hdr_el is not None:
                fields["NSHeaderCell"] = self._encode_cell(hdr_el, uid)
            if data_el is not None:
                fields["NSDataCell"] = self._encode_cell(data_el, uid)
            self.ar.fill(uid, "NSTableColumn", CLASS_HIERARCHY["NSTableColumn"], fields)
            if parent_uid is not None:
                self.obj_parents.append((uid, parent_uid))
            return uid

        if tag == "tabViewItem":
            view_el = find_child(el, "view")
            fields = {
                "NSIdentifier": self.ar.ref_str(el.attrib.get("identifier", "")),
                "NSLabel": self.ar.ref_str(el.attrib.get("label", "")),
            }
            if parent_uid is not None:
                fields["NSTabView"] = parent_uid
            if view_el is not None:
                fields["NSView"] = self._encode_object(view_el, uid, window_uid=window_uid)
            self.ar.fill(uid, "NSTabViewItem", CLASS_HIERARCHY["NSTabViewItem"], fields)
            if parent_uid is not None:
                self.obj_parents.append((uid, parent_uid))
            return uid

        if tag == "numberFormatter":
            self.ar.fill(uid, "NSNumberFormatter", CLASS_HIERARCHY["NSNumberFormatter"], {})
            if parent_uid is not None:
                self.obj_parents.append((uid, parent_uid))
            return uid

        if tag.endswith("Cell"):
            return self._encode_cell(el, parent_uid)

        if tag == "constraint":
            return self._encode_constraint(el, superview_uid or parent_uid)

        # Generic NSView / NSControl / container views
        base_cls = TAG_TO_CLASS.get(tag, "NSView")
        custom_cls = el.attrib.get("customClass")
        fields = self._encode_view_common(el, superview_uid=superview_uid, window_uid=window_uid)

        # Child subviews
        subview_uids = []
        svs = find_child(el, "subviews")
        if svs is not None:
            for sv in svs:
                if sv.tag in TAG_TO_CLASS and sv.tag != "constraint":
                    su = self._encode_object(sv, uid, window_uid=window_uid, superview_uid=uid)
                    if su is not None:
                        subview_uids.append(su)

        # Auto Layout constraints on this view
        cons_el = find_child(el, "constraints")
        if cons_el is not None:
            con_uids = []
            for con in cons_el:
                if con.tag == "constraint":
                    cu = self._encode_constraint(con, uid)
                    if cu is not None:
                        con_uids.append(cu)
            if con_uids:
                fields["NSViewConstraints"] = self.ar.ref_array(con_uids, mutable=True)

        # Special container handling
        if tag == "box":
            cv_el = find_child(el, "view", "contentView")
            if cv_el is not None:
                cv_uid = self._encode_object(cv_el, uid, window_uid=window_uid, superview_uid=uid)
                fields["NSContentView"] = cv_uid
                if cv_uid not in subview_uids:
                    subview_uids.append(cv_uid)
            fields["NSBoxType"] = 0
            fields["NSBorderType"] = 2
            fields["NSTitlePosition"] = 2 if el.attrib.get("titlePosition") != "noTitle" else 0
            fields["NSOffsets"] = self.ar.ref_str("{5, 5}")
            tcell_uid = self.ar.make("NSTextFieldCell", CLASS_HIERARCHY["NSTextFieldCell"], {
                "NSContents": self.ar.ref_str(el.attrib.get("title", "")),
                "NSCellFlags": 0x40000000,
            })
            fields["NSTitleCell"] = tcell_uid

        elif tag == "scrollView":
            clip_el = find_child(el, "clipView")
            if clip_el is not None:
                clip_uid = self._encode_object(clip_el, uid, window_uid=window_uid, superview_uid=uid)
                fields["NSContentView"] = clip_uid
                if clip_uid not in subview_uids:
                    subview_uids.append(clip_uid)
            for sc in el:
                if sc.tag == "scroller":
                    sc_uid = self._encode_object(sc, uid, window_uid=window_uid, superview_uid=uid)
                    if sc.attrib.get("key") == "horizontalScroller":
                        fields["NSHScroller"] = sc_uid
                    elif sc.attrib.get("key") == "verticalScroller":
                        fields["NSVScroller"] = sc_uid
                    if sc_uid not in subview_uids:
                        subview_uids.append(sc_uid)
            hv_el = find_child(el, "tableHeaderView")
            if hv_el is not None:
                self._encode_object(hv_el, uid, window_uid=window_uid, superview_uid=uid)
            fields["NSsFlags"] = 0x10 | 0x20  # has vertical & horizontal scrollers

        elif tag == "clipView":
            doc_el = None
            for c in el:
                if c.tag in TAG_TO_CLASS and c.attrib.get("key") == "documentView":
                    doc_el = c
                    break
            if doc_el is None and svs is not None:
                for c in svs:
                    if c.tag in TAG_TO_CLASS:
                        doc_el = c
                        break
            if doc_el is not None:
                doc_uid = self.id_to_uid.get(doc_el.attrib.get("id"))
                if doc_uid is None or self.ar.objects[doc_uid.data] == {}:
                    doc_uid = self._encode_object(doc_el, uid, window_uid=window_uid, superview_uid=uid)
                fields["NSDocView"] = doc_uid
                if doc_uid not in subview_uids:
                    subview_uids.append(doc_uid)
            fields["NScvFlags"] = 0

        elif tag in ("tableView", "outlineView"):
            cols_el = find_child(el, "tableColumns")
            col_uids = []
            if cols_el is not None:
                for col in cols_el:
                    if col.tag == "tableColumn":
                        cu = self._encode_object(col, uid, window_uid=window_uid)
                        if cu is not None:
                            col_uids.append(cu)
            fields["NSTableColumns"] = self.ar.ref_array(col_uids, mutable=True)
            fields["NSRowHeight"] = parse_float(el.attrib.get("rowHeight", 17.0))
            fields["NSTvFlags"] = 0

        elif tag == "tabView":
            tvis = find_child(el, "tabViewItems")
            tvi_uids = []
            if tvis is not None:
                for tvi in tvis:
                    if tvi.tag == "tabViewItem":
                        tu = self._encode_object(tvi, uid, window_uid=window_uid)
                        if tu is not None:
                            tvi_uids.append(tu)
            fields["NSTabViewItems"] = self.ar.ref_array(tvi_uids, mutable=True)
            if tvi_uids:
                fields["NSSelectedTabViewItem"] = tvi_uids[0]
            fields["NSTvFlags"] = 0

        # Cell child for NSControl subclasses
        for c in el:
            if c.tag.endswith("Cell") and c.attrib.get("key") == "cell":
                fields["NSCell"] = self._encode_cell(c, uid)
                break

        if subview_uids:
            fields["NSSubviews"] = self.ar.ref_array(subview_uids, mutable=True)

        if tag == "customView":
            fields["NSClassName"] = self.ar.ref_str(custom_cls or "NSView")
            self.ar.fill(uid, "NSCustomView", CLASS_HIERARCHY["NSCustomView"], fields)
        elif custom_cls and custom_cls != base_cls:
            fields["NSClassName"] = self.ar.ref_str(custom_cls)
            fields["NSOriginalClassName"] = self.ar.ref_str(base_cls)
            self.ar.fill(uid, "NSClassSwapper", CLASS_HIERARCHY["NSClassSwapper"], fields)
        else:
            self.ar.fill(uid, base_cls, CLASS_HIERARCHY.get(base_cls, ["NSView", "NSResponder", "NSObject"]), fields)

        if parent_uid is not None:
            self.obj_parents.append((uid, parent_uid))
        return uid

    def compile(self):
        objects_el = find_child(self.root, "objects")
        if objects_el is None:
            raise ValueError("XIB missing <objects> element")

        # Pre-reserve UIDs for every object with an id so outlets/actions resolve forward refs
        self._pre_register(objects_el)

        # Reserve root NSIBObjectData first (UID 1)
        ib_uid = self.ar.reserve()

        # Find File's Owner (-2), First Responder (-1), Application (-3)
        owner_uid = None
        top_children = list(objects_el)
        for el in top_children:
            if el.tag == "customObject" and el.attrib.get("id") == "-2":
                owner_uid = self._encode_object(el, None)
                self.names.append((owner_uid, "File's Owner"))
                break
        if owner_uid is None:
            owner_uid = self.ar.make("NSCustomObject", CLASS_HIERARCHY["NSCustomObject"], {
                "NSClassName": self.ar.ref_str("NSObject"),
            })
            self.names.append((owner_uid, "File's Owner"))

        for el in top_children:
            el_id = el.attrib.get("id")
            if el.tag == "customObject" and el_id == "-2":
                continue
            uid = self._encode_object(el, owner_uid)
            if uid is None:
                continue
            if el.tag == "customObject" and el_id == "-1":
                self.names.append((uid, "First Responder"))
            elif el.tag == "customObject" and el_id == "-3":
                self.names.append((uid, "Application"))

        # Encode outlet & action connectors
        for src_id, conn_el in self.pending_connections:
            src_uid = self.id_to_uid.get(src_id)
            if src_uid is None:
                continue
            if conn_el.tag == "outlet":
                dst_id = conn_el.attrib.get("destination")
                prop = conn_el.attrib.get("property", "")
                dst_uid = self.id_to_uid.get(dst_id)
                if dst_uid is not None and prop:
                    c_uid = self.ar.make("NSNibOutletConnector", CLASS_HIERARCHY["NSNibOutletConnector"], {
                        "NSSource": src_uid,
                        "NSDestination": dst_uid,
                        "NSLabel": self.ar.ref_str(prop),
                    })
                    self.connections.append(c_uid)
            elif conn_el.tag == "action":
                tgt_id = conn_el.attrib.get("target")
                sel = conn_el.attrib.get("selector", "")
                dst_uid = self.id_to_uid.get(tgt_id) if tgt_id else plistlib.UID(0)
                if dst_uid is not None and sel:
                    c_uid = self.ar.make("NSNibControlConnector", CLASS_HIERARCHY["NSNibControlConnector"], {
                        "NSSource": src_uid,
                        "NSDestination": dst_uid,
                        "NSLabel": self.ar.ref_str(sel),
                    })
                    self.connections.append(c_uid)

        # Build NSIBObjectData
        obj_keys = [k for k, _ in self.obj_parents]
        obj_vals = [v for _, v in self.obj_parents]
        name_keys = [k for k, _ in self.names]
        name_vals = [self.ar.ref_str(v) for _, v in self.names]
        oid_keys = [k for k, _ in self.oids]
        oid_vals = [self.ar._add(v) for _, v in self.oids]

        self.ar.fill(ib_uid, "NSIBObjectData", CLASS_HIERARCHY["NSIBObjectData"], {
            "NSRoot": owner_uid,
            "NSObjectsKeys": self.ar.ref_array(obj_keys, mutable=True),
            "NSObjectsValues": self.ar.ref_array(obj_vals, mutable=True),
            "NSNamesKeys": self.ar.ref_array(name_keys, mutable=True),
            "NSNamesValues": self.ar.ref_array(name_vals, mutable=True),
            "NSClassesKeys": self.ar.ref_array([], mutable=True),
            "NSClassesValues": self.ar.ref_array([], mutable=True),
            "NSOidsKeys": self.ar.ref_array(oid_keys, mutable=True),
            "NSOidsValues": self.ar.ref_array(oid_vals, mutable=True),
            "NSConnections": self.ar.ref_array(self.connections, mutable=True),
            "NSVisibleWindows": self.ar.ref_set(self.visible_windows, mutable=True),
            "NSAccessibilityConnectors": self.ar.ref_array([], mutable=True),
            "NSAccessibilityOidsKeys": self.ar.ref_array([], mutable=True),
            "NSAccessibilityOidsValues": self.ar.ref_array([], mutable=True),
            "NSFramework": self.ar.ref_str("IBCocoaFramework"),
            "NSNextOid": self.next_oid,
        })
        return self.ar.dump(ib_uid)


def main(argv):
    out_path = None
    in_path = None
    i = 1
    while i < len(argv):
        arg = argv[i]
        if arg == "--compile":
            out_path = argv[i + 1]
            i += 2
        elif arg in ("--module", "--target-device", "--minimum-deployment-target", "--output-format", "--sdk", "--flatten"):
            i += 2
        elif arg.startswith("--"):
            i += 1
        else:
            if in_path is None:
                in_path = arg
            elif out_path is None:
                out_path = arg
            i += 1

    if not in_path or not out_path:
        print("usage: xib2nib.py [--compile out.nib] in.xib", file=sys.stderr)
        return 1

    tree = ET.parse(in_path)
    data = XibCompiler(tree.getroot()).compile()
    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    with open(out_path, "wb") as f:
        f.write(data)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
