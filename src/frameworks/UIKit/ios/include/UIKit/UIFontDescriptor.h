/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Team

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.
*/

#ifndef UIKIT_UIFONTDESCRIPTOR_H
#define UIKIT_UIFONTDESCRIPTOR_H

#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIFont.h>
/* The feature type and selector numbers (kNumberSpacingType, ...) that feature settings take. */
#import <CoreText/SFNTLayoutTypes.h>

/* AppKit defines the class and most of the names; these are its types under their iOS names. */
typedef NSFontDescriptorAttributeName UIFontDescriptorAttributeName;
typedef NSFontDescriptorTraitKey UIFontDescriptorTraitKey;
typedef NSFontDescriptorFeatureKey UIFontDescriptorFeatureKey;
typedef NSString *UIFontTextStyle;

extern UIFontDescriptorAttributeName const UIFontDescriptorFamilyAttribute;
extern UIFontDescriptorAttributeName const UIFontDescriptorNameAttribute;
extern UIFontDescriptorAttributeName const UIFontDescriptorFaceAttribute;
extern UIFontDescriptorAttributeName const UIFontDescriptorSizeAttribute;
extern UIFontDescriptorAttributeName const UIFontDescriptorTraitsAttribute;
extern UIFontDescriptorAttributeName const UIFontDescriptorTextStyleAttribute;
extern UIFontDescriptorAttributeName const UIFontDescriptorFixedAdvanceAttribute;
/* An array of dictionaries, each a feature type and selector. Recorded, not yet applied to drawing. */
extern UIFontDescriptorAttributeName const UIFontDescriptorFeatureSettingsAttribute;
extern UIFontDescriptorFeatureKey const UIFontFeatureTypeIdentifierKey;
extern UIFontDescriptorFeatureKey const UIFontFeatureSelectorIdentifierKey;
extern UIFontDescriptorTraitKey const UIFontSymbolicTrait;
extern UIFontDescriptorTraitKey const UIFontWeightTrait;

@interface UIFontDescriptor (UIKit)
+ (UIFontDescriptor *)preferredFontDescriptorWithTextStyle:(UIFontTextStyle)style;
@end

@interface UIFont (UIFontDescriptor)
+ (UIFont *)preferredFontForTextStyle:(UIFontTextStyle)style;
@end

#endif /* UIKIT_UIFONTDESCRIPTOR_H */
