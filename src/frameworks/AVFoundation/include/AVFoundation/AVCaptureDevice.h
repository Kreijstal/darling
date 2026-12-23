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

#include <Foundation/Foundation.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVCaptureDeviceFormat.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, AVAuthorizationStatus) {
	AVAuthorizationStatusNotDetermined = 0,
	AVAuthorizationStatusRestricted = 1,
	AVAuthorizationStatusDenied = 2,
	AVAuthorizationStatusAuthorized = 3,
};

typedef NSString * AVCaptureDeviceType NS_TYPED_ENUM NS_SWIFT_NAME(AVCaptureDevice.DeviceType);

extern AVCaptureDeviceType const AVCaptureDeviceTypeBuiltInWideAngleCamera;
extern AVCaptureDeviceType const AVCaptureDeviceTypeBuiltInTelephotoCamera;
extern AVCaptureDeviceType const AVCaptureDeviceTypeBuiltInUltraWideCamera;
extern AVCaptureDeviceType const AVCaptureDeviceTypeBuiltInDualCamera;
extern AVCaptureDeviceType const AVCaptureDeviceTypeBuiltInDualWideCamera;
extern AVCaptureDeviceType const AVCaptureDeviceTypeBuiltInTripleCamera;
extern AVCaptureDeviceType const AVCaptureDeviceTypeBuiltInTrueDepthCamera;
extern AVCaptureDeviceType const AVCaptureDeviceTypeBuiltInLiDARDepthCamera;
extern AVCaptureDeviceType const AVCaptureDeviceTypeBuiltInMicrophone;
extern AVCaptureDeviceType const AVCaptureDeviceTypeMicrophone;
extern AVCaptureDeviceType const AVCaptureDeviceTypeExternalUnknown;
extern AVCaptureDeviceType const AVCaptureDeviceTypeExternal;
extern AVCaptureDeviceType const AVCaptureDeviceTypeContinuityCamera;
extern AVCaptureDeviceType const AVCaptureDeviceTypeDeskViewCamera;

typedef NSString *AVCaptureDeviceType;

typedef NSString * AVCaptureReactionType;
typedef NSString * AVCaptureSceneMonitoringStatus;
typedef NSString * AVSpatialCaptureDiscomfortReason;

extern AVCaptureReactionType const AVCaptureReactionTypeBalloons API_AVAILABLE(macos(14.0));
extern AVCaptureReactionType const AVCaptureReactionTypeConfetti API_AVAILABLE(macos(14.0));
extern AVCaptureReactionType const AVCaptureReactionTypeFireworks API_AVAILABLE(macos(14.0));
extern AVCaptureReactionType const AVCaptureReactionTypeHeart API_AVAILABLE(macos(14.0));
extern AVCaptureReactionType const AVCaptureReactionTypeLasers API_AVAILABLE(macos(14.0));
extern AVCaptureReactionType const AVCaptureReactionTypeRain API_AVAILABLE(macos(14.0));
extern AVCaptureReactionType const AVCaptureReactionTypeThumbsDown API_AVAILABLE(macos(14.0));
extern AVCaptureReactionType const AVCaptureReactionTypeThumbsUp API_AVAILABLE(macos(14.0));
extern AVCaptureSceneMonitoringStatus const AVCaptureSceneMonitoringStatusNotEnoughLight API_AVAILABLE(macos(26.0));
extern AVSpatialCaptureDiscomfortReason const AVSpatialCaptureDiscomfortReasonNotEnoughLight API_AVAILABLE(macos(15.0));
extern AVSpatialCaptureDiscomfortReason const AVSpatialCaptureDiscomfortReasonSubjectTooClose API_AVAILABLE(macos(15.0));

@interface AVCaptureDevice : NSObject

+ (NSArray<AVCaptureDevice *> *)devices;
+ (NSArray<AVCaptureDevice *> *)devicesWithMediaType:(AVMediaType)mediaType;
+ (nullable AVCaptureDevice *)defaultDeviceWithMediaType:(AVMediaType)mediaType;

+ (AVAuthorizationStatus)authorizationStatusForMediaType:(AVMediaType)mediaType;
+ (void)requestAccessForMediaType:(AVMediaType)mediaType completionHandler:(void (^)(BOOL granted))handler;

@property(nonatomic, readonly) NSString *uniqueID;
@property(nonatomic, readonly) AVCaptureDeviceType deviceType;
@property(nonatomic, readonly) NSString *localizedName;
@property(nonatomic, readonly) NSArray<AVCaptureDeviceFormat *> *formats;
@property(nonatomic, retain) AVCaptureDeviceFormat *activeFormat;

- (BOOL)hasMediaType:(AVMediaType)mediaType;

@end

NS_ASSUME_NONNULL_END
