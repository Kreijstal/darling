/*
 This file is part of Darling.

 Copyright (C) 2023 Darling Team

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

#import <IconServices/ISConcreteIcon.h>
#import <CoreGraphics/CoreGraphics.h>

@class ISImageDescriptor, IFImage;

@interface ISBundleIcon : ISConcreteIcon <NSCopying> {
@private
	NSURL *_url;
	NSString *_type;
	NSString *_tag;
	NSString *_tagClass;
}

@property (readonly, copy) NSURL *url;
@property (readonly, copy) NSString *type;
@property (readonly, copy) NSString *tag;
@property (readonly, copy) NSString *tagClass;

- (instancetype)initWithBundleURL:(NSURL *)url type:(NSString *)type;
- (instancetype)initWithBundleURL:(NSURL *)url;
- (instancetype)initWithBundleURL:(NSURL *)url fileExtension:(NSString *)extension;
- (instancetype)initWithBundleURL:(NSURL *)url type:(NSString *)type tag:(NSString *)tag tagClass:(NSString *)tagClass;
- (NSURL *)URL;

/* The image drawn for descriptor, from the image files the bundle's Info.plist names, or nil when it
   has no icon file IconServices can read. */
- (IFImage *)imageForImageDescriptor:(ISImageDescriptor *)descriptor;
- (CGImageRef)CGImageForImageDescriptor:(ISImageDescriptor *)descriptor;

@end
