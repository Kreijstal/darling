/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Team

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.
*/

#ifndef UIKIT_UIFONT_H
#define UIKIT_UIFONT_H

/* The class is AppKit's: UIKit-for-Mac apps link it from there. */
#import <AppKit/UIFont.h>

typedef CGFloat UIFontWeight;
extern const UIFontWeight UIFontWeightUltraLight;
extern const UIFontWeight UIFontWeightThin;
extern const UIFontWeight UIFontWeightLight;
extern const UIFontWeight UIFontWeightRegular;
extern const UIFontWeight UIFontWeightMedium;
extern const UIFontWeight UIFontWeightSemibold;
extern const UIFontWeight UIFontWeightBold;
extern const UIFontWeight UIFontWeightHeavy;
extern const UIFontWeight UIFontWeightBlack;

typedef CGFloat UIFontWidth;
extern const UIFontWidth UIFontWidthCompressed;
extern const UIFontWidth UIFontWidthCondensed;
extern const UIFontWidth UIFontWidthStandard;
extern const UIFontWidth UIFontWidthExpanded;

@interface UIFont (UIKit)
/* The system font comes in one width: every width answers it. */
+ (UIFont *)systemFontOfSize:(CGFloat)size weight:(UIFontWeight)weight width:(UIFontWidth)width;
@property (class, nonatomic, readonly) CGFloat systemFontSize;
@property (class, nonatomic, readonly) CGFloat smallSystemFontSize;
@property (class, nonatomic, readonly) CGFloat labelFontSize;
@property (class, nonatomic, readonly) CGFloat buttonFontSize;
@end

#endif /* UIKIT_UIFONT_H */
