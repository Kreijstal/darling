/*
 This file is part of Darling.

 Copyright (C) 2017 Lubos Dolezel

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

#import <CoreImage/CIImage.h>

@implementation CIImage (CVImageBuffers)

+ (CIImage *) imageWithCVPixelBuffer: (CVPixelBufferRef) pixelBuffer options: (NSDictionary *) options {
    return [self imageWithCVPixelBuffer: pixelBuffer];
}

+ (CIImage *) imageWithCVImageBuffer: (CVImageBufferRef) imageBuffer {
    return [self imageWithCVPixelBuffer: imageBuffer];
}

+ (CIImage *) imageWithCVImageBuffer: (CVImageBufferRef) imageBuffer options: (NSDictionary *) options {
    return [self imageWithCVPixelBuffer: imageBuffer];
}

- (instancetype) initWithCVPixelBuffer: (CVPixelBufferRef) pixelBuffer options: (NSDictionary *) options {
    return [self initWithCVPixelBuffer: pixelBuffer];
}

- (instancetype) initWithCVImageBuffer: (CVImageBufferRef) imageBuffer {
    return [self initWithCVPixelBuffer: imageBuffer];
}

- (instancetype) initWithCVImageBuffer: (CVImageBufferRef) imageBuffer options: (NSDictionary *) options {
    return [self initWithCVPixelBuffer: imageBuffer];
}

@end

@implementation CIImage (OrientationTransforms)

/* The transform that shows an image stored in the EXIF orientation upright, in Core Image's
   coordinates (origin bottom left), its result's origin at zero. */
- (CGAffineTransform) imageTransformForCGOrientation: (CGImagePropertyOrientation) orientation {
    CGRect extent = [self extent];
    if (CGRectIsInfinite(extent) || CGRectIsNull(extent))
        return CGAffineTransformIdentity;
    CGFloat w = extent.size.width, h = extent.size.height;
    switch (orientation) {
    case kCGImagePropertyOrientationUpMirrored:    return CGAffineTransformMake(-1, 0, 0, 1, w, 0);
    case kCGImagePropertyOrientationDown:          return CGAffineTransformMake(-1, 0, 0, -1, w, h);
    case kCGImagePropertyOrientationDownMirrored:  return CGAffineTransformMake(1, 0, 0, -1, 0, h);
    case kCGImagePropertyOrientationLeftMirrored:  return CGAffineTransformMake(0, -1, -1, 0, h, w);
    case kCGImagePropertyOrientationRight:         return CGAffineTransformMake(0, -1, 1, 0, 0, w);
    case kCGImagePropertyOrientationRightMirrored: return CGAffineTransformMake(0, 1, 1, 0, 0, 0);
    case kCGImagePropertyOrientationLeft:          return CGAffineTransformMake(0, 1, -1, 0, h, 0);
    case kCGImagePropertyOrientationUp:
    default:                                       return CGAffineTransformIdentity;
    }
}

- (CGAffineTransform) imageTransformForOrientation: (int) orientation {
    return [self imageTransformForCGOrientation: (CGImagePropertyOrientation)orientation];
}

@end
