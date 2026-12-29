/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Team

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.
*/


#import <UIKit/UIKit.h>
#import "UIKitPrivate.h"
#include <stdlib.h>
#include <string.h>

/*
 * UIKit here is far from all of iOS's. A message one of the common UIKit
 * classes does not implement is logged (once) and answers nil or zero,
 * instead of raising, so an app runs on to the next thing it needs and one
 * run shows everything it is missing. DARLING_UIKIT_STRICT=1 raises as iOS
 * would. respondsToSelector: still tells the truth.
 */

static BOOL UIKitStrict(void)
{
	static int strict = -1;
	if (strict < 0) {
		const char *value = getenv("DARLING_UIKIT_STRICT");
		strict = value != NULL && strcmp(value, "0") != 0;
	}
	return strict;
}

/* Every argument an object: only how many there are matters, and what
 * comes back is zero. */
static NSMethodSignature *UIKitStubSignature(SEL selector)
{
	if (UIKitStrict())
		return nil;
	const char *name = sel_getName(selector);
	char types[64] = "@@:";
	size_t length = strlen(types);
	for (const char *c = name; *c != '\0' && length < sizeof(types) - 1; c++)
		if (*c == ':')
			types[length++] = '@';
	types[length] = '\0';
	return [NSMethodSignature signatureWithObjCTypes:types];
}

static void UIKitStubInvoke(id receiver, NSInvocation *invocation, BOOL classMethod)
{
	static NSMutableSet *logged;
	Class cls = classMethod ? (Class)receiver : [receiver class];
	NSString *key = [NSString stringWithFormat:@"%c[%@ %@]", classMethod ? '+' : '-', NSStringFromClass(cls), NSStringFromSelector([invocation selector])];
	@synchronized ([NSMethodSignature class]) {
		if (logged == nil)
			logged = [NSMutableSet set];
		if (![logged containsObject:key]) {
			[logged addObject:key];
			NSLog(@"UIKit: unimplemented %@, answering nil", key);
		}
	}
	char zero[64] = { 0 };
	if ([[invocation methodSignature] methodReturnLength] <= sizeof(zero))
		[invocation setReturnValue:zero];
}

#define UIKIT_STUB_FORWARDING \
- (NSMethodSignature *)methodSignatureForSelector:(SEL)selector \
{ \
	return [super methodSignatureForSelector:selector] ?: UIKitStubSignature(selector); \
} \
\
- (void)forwardInvocation:(NSInvocation *)invocation \
{ \
	if ([self methodSignatureForSelector:[invocation selector]] == nil) \
		[super forwardInvocation:invocation]; \
	else \
		UIKitStubInvoke(self, invocation, NO); \
} \
\
+ (NSMethodSignature *)methodSignatureForSelector:(SEL)selector \
{ \
	return [super methodSignatureForSelector:selector] ?: UIKitStubSignature(selector); \
} \
\
+ (void)forwardInvocation:(NSInvocation *)invocation \
{ \
	UIKitStubInvoke(self, invocation, YES); \
}

@implementation UIView (UIKitStubs)
UIKIT_STUB_FORWARDING
@end

@implementation UIResponder (UIKitStubs)
UIKIT_STUB_FORWARDING
@end

@implementation UIScreen (UIKitStubs)
UIKIT_STUB_FORWARDING
@end

@implementation UIDevice (UIKitStubs)
- (BOOL)proximityState { return NO; }
- (BOOL)isProximityMonitoringEnabled { return NO; }
- (void)setProximityMonitoringEnabled:(BOOL)enabled { (void)enabled; }
UIKIT_STUB_FORWARDING
@end

@implementation UIColor (UIKitStubs)
UIKIT_STUB_FORWARDING
@end

@implementation UIImage (UIKitStubs)
UIKIT_STUB_FORWARDING
@end

@implementation UIBarItem (UIKitStubs)
UIKIT_STUB_FORWARDING
@end

@implementation UINavigationItem (UIKitStubs)
UIKIT_STUB_FORWARDING
@end

@implementation UIGestureRecognizer (UIKitStubs)
UIKIT_STUB_FORWARDING
@end

@implementation UICollectionViewLayout (UIKitStubs)
UIKIT_STUB_FORWARDING
@end

@implementation UICollectionViewLayoutAttributes (UIKitStubs)
UIKIT_STUB_FORWARDING
@end

@implementation UIFontDescriptor (UIKitStubs)
UIKIT_STUB_FORWARDING
@end

/*
 * Classes of newer iOS releases that apps reference but Darling's UIKit has no
 * behaviour for yet. They exist so the apps link and can allocate them; every
 * message answers nil or zero through the forwarding above.
 */
@interface UIBarAppearance : NSObject <NSCopying>
@property (nonatomic, copy) UIColor *backgroundColor;
@property (nonatomic, strong) UIImage *backgroundImage;
@property (nonatomic, copy) UIColor *shadowColor;
@property (nonatomic, strong) UIImage *shadowImage;
- (void)configureWithDefaultBackground;
- (void)configureWithOpaqueBackground;
- (void)configureWithTransparentBackground;
@end
@implementation UIBarAppearance
UIKIT_STUB_FORWARDING
- (void)configureWithDefaultBackground { }
- (void)configureWithOpaqueBackground { _backgroundColor = [UIColor whiteColor]; }
- (void)configureWithTransparentBackground { _backgroundColor = [UIColor clearColor]; _shadowColor = nil; _shadowImage = nil; }
- (id)copyWithZone:(NSZone *)zone
{
	UIBarAppearance *copy = [[[self class] allocWithZone:zone] init];
	copy.backgroundColor = _backgroundColor;
	copy.backgroundImage = _backgroundImage;
	copy.shadowColor = _shadowColor;
	copy.shadowImage = _shadowImage;
	return copy;
}
@end
@interface UINavigationBarAppearance : UIBarAppearance
@property (nonatomic, copy) NSDictionary<NSAttributedStringKey, id> *titleTextAttributes;
@property (nonatomic, copy) NSDictionary<NSAttributedStringKey, id> *largeTitleTextAttributes;
@end
@implementation UINavigationBarAppearance
- (id)copyWithZone:(NSZone *)zone
{
	UINavigationBarAppearance *copy = [super copyWithZone:zone];
	copy.titleTextAttributes = _titleTextAttributes;
	copy.largeTitleTextAttributes = _largeTitleTextAttributes;
	return copy;
}
@end
@interface UITabBarAppearance : UIBarAppearance @end
@implementation UITabBarAppearance @end
@interface UITabBarItemAppearance : NSObject @end
@implementation UITabBarItemAppearance
UIKIT_STUB_FORWARDING
@end
@implementation UIImageConfiguration
UIKIT_STUB_FORWARDING
@end
@implementation UIImageSymbolConfiguration @end
@interface UIHoverGestureRecognizer : UIGestureRecognizer @end
@implementation UIHoverGestureRecognizer @end
@interface UIPress : NSObject @end
@implementation UIPress
UIKIT_STUB_FORWARDING
@end
@implementation UIPointerStyle
- (id)copyWithZone:(NSZone *)zone { return self; }
UIKIT_STUB_FORWARDING
@end
@implementation UITargetedPreview {
	UIView *_view;
}
- (instancetype)initWithView:(UIView *)view
{
	if ((self = [super init]))
		_view = view;
	return self;
}
- (UIView *)view { return _view; }
- (CGSize)size { return _view.bounds.size; }
- (id)copyWithZone:(NSZone *)zone { return self; }
@end
@interface UIContextualAction : NSObject @end
@implementation UIContextualAction
UIKIT_STUB_FORWARDING
@end
@interface UISwipeActionsConfiguration : NSObject @end
@implementation UISwipeActionsConfiguration
UIKIT_STUB_FORWARDING
@end
@interface UISheetPresentationControllerDetent : NSObject @end
@implementation UISheetPresentationControllerDetent
UIKIT_STUB_FORWARDING
@end
@interface UITab : NSObject @end
@implementation UITab
UIKIT_STUB_FORWARDING
@end
@interface UITabAccessory : NSObject @end
@implementation UITabAccessory
UIKIT_STUB_FORWARDING
@end
@interface UIWindowSceneGeometryPreferences : NSObject @end
@implementation UIWindowSceneGeometryPreferences
UIKIT_STUB_FORWARDING
@end
@interface UIWindowSceneGeometryPreferencesIOS : UIWindowSceneGeometryPreferences @end
@implementation UIWindowSceneGeometryPreferencesIOS @end
@interface UIDocumentPickerViewController : UIViewController @end
@implementation UIDocumentPickerViewController @end
@interface UICollectionViewLayoutInvalidationContext : NSObject @end
@implementation UICollectionViewLayoutInvalidationContext
UIKIT_STUB_FORWARDING
@end
@interface UICollectionViewFlowLayoutInvalidationContext : UICollectionViewLayoutInvalidationContext
@property (nonatomic) BOOL invalidateFlowLayoutDelegateMetrics;
@property (nonatomic) BOOL invalidateFlowLayoutAttributes;
@end
@implementation UICollectionViewFlowLayoutInvalidationContext @end
@interface UIInputViewController : UIViewController @end
@implementation UIInputViewController @end
@interface UIPasteConfiguration : NSObject <NSCopying>
@property (nonatomic, copy) NSArray<NSString *> *acceptableTypeIdentifiers;
- (instancetype)initWithAcceptableTypeIdentifiers:(NSArray<NSString *> *)acceptableTypeIdentifiers;
@end
@implementation UIPasteConfiguration
UIKIT_STUB_FORWARDING
- (instancetype)initWithAcceptableTypeIdentifiers:(NSArray<NSString *> *)acceptableTypeIdentifiers
{
	if ((self = [super init]))
		_acceptableTypeIdentifiers = [acceptableTypeIdentifiers copy] ?: @[];
	return self;
}
- (id)copyWithZone:(NSZone *)zone { return [[[self class] allocWithZone:zone] initWithAcceptableTypeIdentifiers:_acceptableTypeIdentifiers]; }
@end
@interface UIActivityItemProvider : NSOperation
@property (nonatomic, readonly, strong) id placeholderItem;
@property (nonatomic, readonly, copy) UIActivityType activityType;
- (instancetype)initWithPlaceholderItem:(id)placeholderItem;
- (id)item;
@end
@implementation UIActivityItemProvider
UIKIT_STUB_FORWARDING
- (instancetype)initWithPlaceholderItem:(id)placeholderItem
{
	if ((self = [super init]))
		_placeholderItem = placeholderItem;
	return self;
}
- (id)item { return _placeholderItem; }
@end
@interface UIDragInteraction : NSObject
@property (nonatomic, weak, readonly) id delegate;
@property (nonatomic, getter=isEnabled) BOOL enabled;
- (instancetype)initWithDelegate:(id)delegate;
@end
@implementation UIDragInteraction
UIKIT_STUB_FORWARDING
- (instancetype)initWithDelegate:(id)delegate
{
	if ((self = [super init]))
		_delegate = delegate;
	return self;
}
@end
@interface UILocalizedIndexedCollation : NSObject
+ (instancetype)currentCollation;
@property (nonatomic, readonly) NSArray<NSString *> *sectionTitles;
@property (nonatomic, readonly) NSArray<NSString *> *sectionIndexTitles;
- (NSInteger)sectionForSectionIndexTitleAtIndex:(NSInteger)indexTitleIndex;
- (NSInteger)sectionForObject:(id)object collationStringSelector:(SEL)selector;
- (NSArray *)sortedArrayFromArray:(NSArray *)array collationStringSelector:(SEL)selector;
@end
@implementation UILocalizedIndexedCollation
UIKIT_STUB_FORWARDING
+ (instancetype)currentCollation
{
	static UILocalizedIndexedCollation *shared;
	static dispatch_once_t once;
	dispatch_once(&once, ^{ shared = [[self alloc] init]; });
	return shared;
}
- (NSArray<NSString *> *)sectionTitles { return @[]; }
- (NSArray<NSString *> *)sectionIndexTitles { return @[]; }
- (NSInteger)sectionForSectionIndexTitleAtIndex:(NSInteger)indexTitleIndex { return indexTitleIndex; }
- (NSInteger)sectionForObject:(id)object collationStringSelector:(SEL)selector { return 0; }
- (NSArray *)sortedArrayFromArray:(NSArray *)array collationStringSelector:(SEL)selector { return array ?: @[]; }
@end

/* UIGraphicsImageRenderer draws through the UIGraphics image context. */
@interface UIGraphicsRendererFormat : NSObject
@property (nonatomic) CGFloat scale;
@property (nonatomic) BOOL opaque;
@end
@implementation UIGraphicsRendererFormat
UIKIT_STUB_FORWARDING
+ (instancetype)defaultFormat { return [[self alloc] init]; }
+ (instancetype)preferredFormat { return [self defaultFormat]; }
- (instancetype)init
{
	if ((self = [super init]))
		_scale = [[UIScreen mainScreen] scale];
	return self;
}
@end
@interface UIGraphicsImageRendererFormat : UIGraphicsRendererFormat @end
@implementation UIGraphicsImageRendererFormat @end

@interface UIGraphicsImageRendererContext : NSObject
@end
@implementation UIGraphicsImageRendererContext
UIKIT_STUB_FORWARDING
- (CGContextRef)CGContext { return UIGraphicsGetCurrentContext(); }
- (UIImage *)currentImage { return UIGraphicsGetImageFromCurrentImageContext(); }
- (void)fillRect:(CGRect)rect { UIRectFill(rect); }
- (void)strokeRect:(CGRect)rect { UIRectFrame(rect); }
@end

@interface UIGraphicsImageRenderer : NSObject {
	CGSize _size;
	UIGraphicsImageRendererFormat *_format;
}
@end
@implementation UIGraphicsImageRenderer
UIKIT_STUB_FORWARDING
- (instancetype)initWithSize:(CGSize)size format:(UIGraphicsImageRendererFormat *)format
{
	if ((self = [super init])) {
		_size = size;
		_format = format ?: [UIGraphicsImageRendererFormat defaultFormat];
	}
	return self;
}
- (instancetype)initWithSize:(CGSize)size { return [self initWithSize:size format:nil]; }
- (instancetype)initWithBounds:(CGRect)bounds format:(UIGraphicsImageRendererFormat *)format { return [self initWithSize:bounds.size format:format]; }
- (instancetype)initWithBounds:(CGRect)bounds { return [self initWithSize:bounds.size format:nil]; }
- (UIImage *)imageWithActions:(void (^)(UIGraphicsImageRendererContext *))actions
{
	UIGraphicsBeginImageContextWithOptions(_size, [_format opaque], [_format scale]);
	UIGraphicsImageRendererContext *context = [[UIGraphicsImageRendererContext alloc] init];
	if (actions)
		actions(context);
	UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
	UIGraphicsEndImageContext();
	return image;
}
- (NSData *)PNGDataWithActions:(void (^)(UIGraphicsImageRendererContext *))actions
{
	return UIImagePNGRepresentation([self imageWithActions:actions]);
}
- (NSData *)JPEGDataWithCompressionQuality:(CGFloat)quality actions:(void (^)(UIGraphicsImageRendererContext *))actions
{
	return UIImageJPEGRepresentation([self imageWithActions:actions], quality);
}
@end

@interface UIAccessibilityElement : NSObject {
	__weak id _accessibilityContainer;
	BOOL _isAccessibilityElement;
	NSString *_accessibilityLabel;
	NSString *_accessibilityHint;
	NSString *_accessibilityValue;
	CGRect _accessibilityFrame;
	uint64_t _accessibilityTraits;
}
@property (nonatomic, weak) id accessibilityContainer;
@property (nonatomic) BOOL isAccessibilityElement;
@property (nonatomic, copy) NSString *accessibilityLabel;
@property (nonatomic, copy) NSString *accessibilityHint;
@property (nonatomic, copy) NSString *accessibilityValue;
@property (nonatomic) CGRect accessibilityFrame;
@property (nonatomic) uint64_t accessibilityTraits;
- (instancetype)initWithAccessibilityContainer:(id)container;
@end
@implementation UIAccessibilityElement
@synthesize accessibilityContainer = _accessibilityContainer;
@synthesize isAccessibilityElement = _isAccessibilityElement;
@synthesize accessibilityLabel = _accessibilityLabel;
@synthesize accessibilityHint = _accessibilityHint;
@synthesize accessibilityValue = _accessibilityValue;
@synthesize accessibilityFrame = _accessibilityFrame;
@synthesize accessibilityTraits = _accessibilityTraits;
- (instancetype)initWithAccessibilityContainer:(id)container
{
	if ((self = [super init])) {
		_accessibilityContainer = container;
		_isAccessibilityElement = YES;
	}
	return self;
}
UIKIT_STUB_FORWARDING
@end

@interface UIAccessibilityCustomAction : NSObject {
	NSString *_name;
	__weak id _target;
	SEL _selector;
}
@property (nonatomic, copy) NSString *name;
@property (nonatomic, weak) id target;
@property (nonatomic) SEL selector;
- (instancetype)initWithName:(NSString *)name target:(id)target selector:(SEL)selector;
@end
@implementation UIAccessibilityCustomAction
@synthesize name = _name, target = _target, selector = _selector;
- (instancetype)initWithName:(NSString *)name target:(id)target selector:(SEL)selector
{
	if ((self = [super init])) {
		_name = [name copy];
		_target = target;
		_selector = selector;
	}
	return self;
}
UIKIT_STUB_FORWARDING
@end

@interface UILargeContentViewerInteraction : NSObject @end
@implementation UILargeContentViewerInteraction UIKIT_STUB_FORWARDING @end

@interface UIPointerInteraction : NSObject @end
@implementation UIPointerInteraction UIKIT_STUB_FORWARDING @end

@interface UIPointerLiftEffect : NSObject @end
@implementation UIPointerLiftEffect UIKIT_STUB_FORWARDING @end

@interface UIPointerHoverEffect : NSObject @end
@implementation UIPointerHoverEffect UIKIT_STUB_FORWARDING @end

@interface UITextInputPasswordRules : NSObject @end
@implementation UITextInputPasswordRules UIKIT_STUB_FORWARDING @end

@interface UITextDropProposal : NSObject @end
@implementation UITextDropProposal UIKIT_STUB_FORWARDING @end

@interface UIPasteControlConfiguration : NSObject @end
@implementation UIPasteControlConfiguration UIKIT_STUB_FORWARDING @end

@interface UIPasteControl : UIControl @end
@implementation UIPasteControl UIKIT_STUB_FORWARDING @end

@interface UIEditMenuInteraction : NSObject @end
@implementation UIEditMenuInteraction UIKIT_STUB_FORWARDING @end

@interface UIEditMenuConfiguration : NSObject @end
@implementation UIEditMenuConfiguration UIKIT_STUB_FORWARDING @end

@interface UIApplicationShortcutIcon : NSObject @end
@implementation UIApplicationShortcutIcon
+ (instancetype)iconWithType:(NSInteger)type { return [[self alloc] init]; }
+ (instancetype)iconWithTemplateImageName:(NSString *)templateImageName { return [[self alloc] init]; }
+ (instancetype)iconWithSystemImageName:(NSString *)systemImageName { return [[self alloc] init]; }
UIKIT_STUB_FORWARDING
@end

@interface UIApplicationShortcutItem : NSObject <NSCopying, NSMutableCopying> {
	NSString *_type;
	NSString *_localizedTitle;
	NSString *_localizedSubtitle;
	UIApplicationShortcutIcon *_icon;
	NSDictionary *_userInfo;
	id _targetContentIdentifier;
}
@property (nonatomic, copy) NSString *type;
@property (nonatomic, copy) NSString *localizedTitle;
@property (nonatomic, copy, nullable) NSString *localizedSubtitle;
@property (nonatomic, copy, nullable) UIApplicationShortcutIcon *icon;
@property (nonatomic, copy, nullable) NSDictionary *userInfo;
@property (nonatomic, copy, nullable) id targetContentIdentifier;
- (instancetype)initWithType:(NSString *)type
              localizedTitle:(NSString *)localizedTitle
           localizedSubtitle:(nullable NSString *)localizedSubtitle
                        icon:(nullable UIApplicationShortcutIcon *)icon
                    userInfo:(nullable NSDictionary *)userInfo;
- (instancetype)initWithType:(NSString *)type localizedTitle:(NSString *)localizedTitle;
@end

@implementation UIApplicationShortcutItem
@synthesize type = _type, localizedTitle = _localizedTitle, localizedSubtitle = _localizedSubtitle,
            icon = _icon, userInfo = _userInfo, targetContentIdentifier = _targetContentIdentifier;
- (instancetype)initWithType:(NSString *)type
              localizedTitle:(NSString *)localizedTitle
           localizedSubtitle:(nullable NSString *)localizedSubtitle
                        icon:(nullable UIApplicationShortcutIcon *)icon
                    userInfo:(nullable NSDictionary *)userInfo
{
	if ((self = [super init])) {
		_type = [type copy];
		_localizedTitle = [localizedTitle copy];
		_localizedSubtitle = [localizedSubtitle copy];
		_icon = icon;
		_userInfo = [userInfo copy];
	}
	return self;
}
- (instancetype)initWithType:(NSString *)type localizedTitle:(NSString *)localizedTitle
{
	return [self initWithType:type localizedTitle:localizedTitle localizedSubtitle:nil icon:nil userInfo:nil];
}
- (id)copyWithZone:(NSZone *)zone { return self; }
- (id)mutableCopyWithZone:(NSZone *)zone
{
	return [[UIApplicationShortcutItem alloc] initWithType:_type localizedTitle:_localizedTitle localizedSubtitle:_localizedSubtitle icon:_icon userInfo:_userInfo];
}
UIKIT_STUB_FORWARDING
@end

@interface UIMutableApplicationShortcutItem : UIApplicationShortcutItem @end
@implementation UIMutableApplicationShortcutItem UIKIT_STUB_FORWARDING @end

@interface UIApplication (ShortcutItems)
@property (nonatomic, copy, nullable) NSArray<UIApplicationShortcutItem *> *shortcutItems;
@end
@implementation UIApplication (ShortcutItems)
static NSArray<UIApplicationShortcutItem *> *sShortcutItems;
- (NSArray<UIApplicationShortcutItem *> *)shortcutItems { return sShortcutItems; }
- (void)setShortcutItems:(NSArray<UIApplicationShortcutItem *> *)items { sShortcutItems = [items copy]; }
@end

@interface UITraitHorizontalSizeClass : NSObject @end
@implementation UITraitHorizontalSizeClass UIKIT_STUB_FORWARDING @end

@interface UITraitVerticalSizeClass : NSObject @end
@implementation UITraitVerticalSizeClass UIKIT_STUB_FORWARDING @end

@interface UITraitUserInterfaceStyle : NSObject @end
@implementation UITraitUserInterfaceStyle UIKIT_STUB_FORWARDING @end

@interface UIFocusHaloEffect : NSObject @end
@implementation UIFocusHaloEffect UIKIT_STUB_FORWARDING @end

@interface UIPopoverPresentationController : NSObject @end
@implementation UIPopoverPresentationController UIKIT_STUB_FORWARDING @end

@interface UIPopoverBackgroundView : UIView @end
@implementation UIPopoverBackgroundView UIKIT_STUB_FORWARDING @end

@interface UIBackgroundConfiguration : NSObject <NSCopying> @end
@implementation UIBackgroundConfiguration
+ (instancetype)clearConfiguration { return [[self alloc] init]; }
+ (instancetype)listPlainCellConfiguration { return [[self alloc] init]; }
+ (instancetype)listGroupedCellConfiguration { return [[self alloc] init]; }
+ (instancetype)listSidebarCellConfiguration { return [[self alloc] init]; }
- (id)copyWithZone:(NSZone *)zone { return self; }
UIKIT_STUB_FORWARDING
@end

@interface UISearchTextField : UITextField @end
@implementation UISearchTextField UIKIT_STUB_FORWARDING @end

@interface UIMarkupTextPrintFormatter : NSObject @end
@implementation UIMarkupTextPrintFormatter UIKIT_STUB_FORWARDING @end

@interface UIHoverStyle : NSObject @end
@implementation UIHoverStyle UIKIT_STUB_FORWARDING @end

@interface UICollectionViewCompositionalLayout : UICollectionViewLayout @end
@implementation UICollectionViewCompositionalLayout UIKIT_STUB_FORWARDING @end

@interface UIPrintPaper : NSObject @end
@implementation UIPrintPaper UIKIT_STUB_FORWARDING @end

@interface UIPrintPageRenderer : NSObject @end
@implementation UIPrintPageRenderer UIKIT_STUB_FORWARDING @end

@interface UITableViewRowAction : NSObject <NSCopying>
@property (nonatomic, readonly) NSInteger style;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) UIColor *backgroundColor;
@property (nonatomic, copy) UIVisualEffect *backgroundEffect;
@end
@implementation UITableViewRowAction
+ (instancetype)rowActionWithStyle:(NSInteger)style title:(NSString *)title handler:(void (^)(UITableViewRowAction *, NSIndexPath *))handler {
    UITableViewRowAction *a = [[self alloc] init];
    a->_style = style;
    a->_title = [title copy];
    return a;
}
- (id)copyWithZone:(NSZone *)zone { return self; }
UIKIT_STUB_FORWARDING
@end

@interface UIDocumentMenuViewController : UIViewController @end
@implementation UIDocumentMenuViewController UIKIT_STUB_FORWARDING @end

static char kUIKitA11yLabelKey;
static char kUIKitA11yHintKey;
static char kUIKitA11yValueKey;
static char kUIKitA11yIdentKey;
static char kUIKitA11yElemKey;
static char kUIKitA11yTraitsKey;
static char kUIKitA11yHiddenKey;
static char kUIKitA11yModalKey;
static char kUIKitA11yLangKey;

@implementation NSObject (UIKitAccessibilitySupport)
- (NSString *)accessibilityLabel { return objc_getAssociatedObject(self, &kUIKitA11yLabelKey); }
- (void)setAccessibilityLabel:(NSString *)v { objc_setAssociatedObject(self, &kUIKitA11yLabelKey, v, OBJC_ASSOCIATION_COPY_NONATOMIC); }
- (NSString *)accessibilityHint { return objc_getAssociatedObject(self, &kUIKitA11yHintKey); }
- (void)setAccessibilityHint:(NSString *)v { objc_setAssociatedObject(self, &kUIKitA11yHintKey, v, OBJC_ASSOCIATION_COPY_NONATOMIC); }
- (NSString *)accessibilityValue { return objc_getAssociatedObject(self, &kUIKitA11yValueKey); }
- (void)setAccessibilityValue:(NSString *)v { objc_setAssociatedObject(self, &kUIKitA11yValueKey, v, OBJC_ASSOCIATION_COPY_NONATOMIC); }
- (NSString *)accessibilityIdentifier { return objc_getAssociatedObject(self, &kUIKitA11yIdentKey); }
- (void)setAccessibilityIdentifier:(NSString *)v { objc_setAssociatedObject(self, &kUIKitA11yIdentKey, v, OBJC_ASSOCIATION_COPY_NONATOMIC); }
- (BOOL)isAccessibilityElement { return [objc_getAssociatedObject(self, &kUIKitA11yElemKey) boolValue]; }
- (void)setIsAccessibilityElement:(BOOL)v { objc_setAssociatedObject(self, &kUIKitA11yElemKey, @(v), OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
- (uint64_t)accessibilityTraits { return [objc_getAssociatedObject(self, &kUIKitA11yTraitsKey) unsignedLongLongValue]; }
- (void)setAccessibilityTraits:(uint64_t)v { objc_setAssociatedObject(self, &kUIKitA11yTraitsKey, @(v), OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
- (BOOL)accessibilityElementsHidden { return [objc_getAssociatedObject(self, &kUIKitA11yHiddenKey) boolValue]; }
- (void)setAccessibilityElementsHidden:(BOOL)v { objc_setAssociatedObject(self, &kUIKitA11yHiddenKey, @(v), OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
- (BOOL)accessibilityViewIsModal { return [objc_getAssociatedObject(self, &kUIKitA11yModalKey) boolValue]; }
- (void)setAccessibilityViewIsModal:(BOOL)v { objc_setAssociatedObject(self, &kUIKitA11yModalKey, @(v), OBJC_ASSOCIATION_RETAIN_NONATOMIC); }
- (NSString *)accessibilityLanguage { return objc_getAssociatedObject(self, &kUIKitA11yLangKey); }
- (void)setAccessibilityLanguage:(NSString *)v { objc_setAssociatedObject(self, &kUIKitA11yLangKey, v, OBJC_ASSOCIATION_COPY_NONATOMIC); }
@end
