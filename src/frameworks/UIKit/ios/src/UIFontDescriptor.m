/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Team

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.
*/


#import <UIKit/UIFontDescriptor.h>
#import <UIKit/UIMotionEffect.h>
#import <UIKit/UIKit.h>
#import "UIKitPrivate.h"
#import <objc/runtime.h>

#pragma mark - UIFontDescriptor

/* AppKit defines the other names (UIFontNames.m). */
UIFontDescriptorAttributeName const UIFontDescriptorFixedAdvanceAttribute = @"NSCTFontFixedAdvanceAttribute";
UIFontDescriptorTraitKey const UIFontSymbolicTrait = @"NSCTFontSymbolicTrait";

/* The point sizes iOS gives text styles at the default text size. */
static CGFloat UIKitTextStyleSize(NSString *style, BOOL *bold)
{
	static NSDictionary *sizes;
	static dispatch_once_t once;
	dispatch_once(&once, ^{
		sizes = @{
			UIFontTextStyleTitle1: @28, UIFontTextStyleTitle2: @22, UIFontTextStyleTitle3: @20,
			UIFontTextStyleHeadline: @17, UIFontTextStyleSubheadline: @15, UIFontTextStyleBody: @17,
			UIFontTextStyleCallout: @16, UIFontTextStyleFootnote: @13,
			UIFontTextStyleCaption1: @12, UIFontTextStyleCaption2: @11,
		};
	});
	if (bold != NULL)
		*bold = [style isEqualToString:UIFontTextStyleHeadline];
	NSNumber *size = style != nil ? [sizes objectForKey:style] : nil;
	return size != nil ? [size doubleValue] : 17;
}

@implementation UIFontDescriptor (UIKit)

+ (UIFontDescriptor *)preferredFontDescriptorWithTextStyle:(UIFontTextStyle)style
{
	BOOL bold;
	CGFloat size = UIKitTextStyleSize(style, &bold);
	NSMutableDictionary *attributes = [NSMutableDictionary dictionaryWithDictionary:@{
		UIFontDescriptorSizeAttribute: @(size),
		UIFontDescriptorTextStyleAttribute: style ?: UIFontTextStyleBody,
	}];
	if (bold)
		[attributes setObject:@{ UIFontSymbolicTrait: @(UIFontDescriptorTraitBold) } forKey:UIFontDescriptorTraitsAttribute];
	return (UIFontDescriptor *)[self fontDescriptorWithFontAttributes:attributes];
}

/* NSFontDescriptor matches nothing; iOS apps expect at least the descriptor itself. */
- (NSArray *)matchingFontDescriptorsWithMandatoryKeys:(NSSet *)keys
{
	return @[ self ];
}

- (BOOL)isEqual:(id)other
{
	return [other isKindOfClass:[UIFontDescriptor class]] && [[self fontAttributes] isEqual:[other fontAttributes]];
}

- (NSUInteger)hash { return [[self fontAttributes] hash]; }

@end

@implementation UIFont (UIFontDescriptor)

+ (UIFont *)preferredFontForTextStyle:(UIFontTextStyle)style
{
	BOOL bold;
	CGFloat size = UIKitTextStyleSize(style, &bold);
	return bold ? [UIFont boldSystemFontOfSize:size] : [UIFont systemFontOfSize:size];
}

@end

#pragma mark - Motion effects

@implementation UIMotionEffect

- (id)copyWithZone:(NSZone *)zone { return self; }
- (void)encodeWithCoder:(NSCoder *)coder { }
- (instancetype)initWithCoder:(NSCoder *)coder { return [self init]; }
- (NSDictionary *)keyPathsAndRelativeValuesForViewerOffset:(UIOffset)viewerOffset { return nil; }

@end

@implementation UIInterpolatingMotionEffect {
	NSString *_keyPath;
	UIInterpolatingMotionEffectType _type;
}

@synthesize minimumRelativeValue = _minimumRelativeValue;
@synthesize maximumRelativeValue = _maximumRelativeValue;

- (instancetype)initWithKeyPath:(NSString *)keyPath type:(UIInterpolatingMotionEffectType)type
{
	if ((self = [super init])) {
		_keyPath = [keyPath copy];
		_type = type;
	}
	return self;
}

- (NSString *)keyPath { return _keyPath; }
- (UIInterpolatingMotionEffectType)type { return _type; }

@end

@implementation UIMotionEffectGroup

@synthesize motionEffects = _motionEffects;

@end

static char UIKitMotionEffectsKey;

@implementation UIView (UIMotionEffects)

- (NSArray *)motionEffects
{
	return [objc_getAssociatedObject(self, &UIKitMotionEffectsKey) copy] ?: @[];
}

- (void)setMotionEffects:(NSArray *)effects
{
	objc_setAssociatedObject(self, &UIKitMotionEffectsKey, [effects mutableCopy], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (void)addMotionEffect:(UIMotionEffect *)effect
{
	if (effect == nil)
		return;
	NSMutableArray *effects = objc_getAssociatedObject(self, &UIKitMotionEffectsKey);
	if (effects == nil) {
		effects = [NSMutableArray array];
		objc_setAssociatedObject(self, &UIKitMotionEffectsKey, effects, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
	}
	[effects addObject:effect];
}

- (void)removeMotionEffect:(UIMotionEffect *)effect
{
	[objc_getAssociatedObject(self, &UIKitMotionEffectsKey) removeObject:effect];
}

@end
