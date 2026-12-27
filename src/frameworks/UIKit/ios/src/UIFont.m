/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Team

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.
*/

#import <UIKit/UIFont.h>
#import <UIKit/UIFontDescriptor.h>
#import "UIKitPrivate.h"

@implementation UIFont (UIKit)

+ (CGFloat)systemFontSize { return 14; }
+ (CGFloat)smallSystemFontSize { return 12; }
+ (CGFloat)labelFontSize { return 17; }
+ (CGFloat)buttonFontSize { return 18; }

+ (UIFont *)systemFontOfSize:(CGFloat)size weight:(UIFontWeight)weight width:(UIFontWidth)width
{
	return [self systemFontOfSize:size weight:weight];
}

+ (UIFont *)monospacedSystemFontOfSize:(CGFloat)size weight:(UIFontWeight)weight
{
	(void)weight;
	UIFont *mono = [UIFont fontWithName:@"Courier" size:size];
	return mono ?: [self systemFontOfSize:size weight:weight];
}

+ (UIFont *)monospacedDigitSystemFontOfSize:(CGFloat)size weight:(UIFontWeight)weight
{
	return [self systemFontOfSize:size weight:weight];
}

- (NSFont *)nsFont
{
	return [self _wrappedFont];
}

/* A nib's font: the system font (in its traits, 1 italic and 2 bold) or a named one. */
+ (UIFont *)uikitFontWithNibCoder:(NSCoder *)coder
{
	CGFloat size = [coder containsValueForKey:@"UIFontPointSize"] ? [coder decodeDoubleForKey:@"UIFontPointSize"] : [coder decodeDoubleForKey:@"NSSize"];
	NSString *name = [coder decodeObjectForKey:@"UIFontName"] ?: [coder decodeObjectForKey:@"NSName"];
	NSInteger traits = [coder decodeIntegerForKey:@"UIFontTraits"];
	if (size <= 0)
		size = 17;
	if (![coder decodeBoolForKey:@"UISystemFont"] && name != nil && ![name hasPrefix:@"."]) {
		UIFont *font = [UIFont fontWithName:name size:size];
		if (font != nil)
			return font;
	}
	if (traits & 2)
		return [UIFont boldSystemFontOfSize:size];
	if (traits & 1)
		return [UIFont italicSystemFontOfSize:size];
	return [UIFont systemFontOfSize:size];
}

@end
