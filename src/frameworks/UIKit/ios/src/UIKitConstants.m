/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Team

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.
*/


#import <UIKit/UIKit.h>

/*
 * Constants iOS apps link from UIKit that nothing here reads yet. The
 * values are the ones iOS uses, since apps compare against them and some
 * store them.
 */

const UIWindowLevel UIWindowLevelNormal = 0;
const UIWindowLevel UIWindowLevelStatusBar = 1000;
const UIWindowLevel UIWindowLevelAlert = 2000;

const UIBackgroundTaskIdentifier UIBackgroundTaskInvalid = 0;

UIAccessibilityTraits UIAccessibilityTraitNone = 0;
UIAccessibilityTraits UIAccessibilityTraitButton = 1ULL << 0;
UIAccessibilityTraits UIAccessibilityTraitLink = 1ULL << 1;
UIAccessibilityTraits UIAccessibilityTraitImage = 1ULL << 2;
UIAccessibilityTraits UIAccessibilityTraitSelected = 1ULL << 3;
UIAccessibilityTraits UIAccessibilityTraitPlaysSound = 1ULL << 4;
UIAccessibilityTraits UIAccessibilityTraitKeyboardKey = 1ULL << 5;
UIAccessibilityTraits UIAccessibilityTraitStaticText = 1ULL << 6;
UIAccessibilityTraits UIAccessibilityTraitSummaryElement = 1ULL << 7;
UIAccessibilityTraits UIAccessibilityTraitNotEnabled = 1ULL << 8;
UIAccessibilityTraits UIAccessibilityTraitUpdatesFrequently = 1ULL << 9;
UIAccessibilityTraits UIAccessibilityTraitSearchField = 1ULL << 10;
UIAccessibilityTraits UIAccessibilityTraitStartsMediaSession = 1ULL << 11;
UIAccessibilityTraits UIAccessibilityTraitAdjustable = 1ULL << 12;
UIAccessibilityTraits UIAccessibilityTraitCausesPageTurn = 1ULL << 14;
UIAccessibilityTraits UIAccessibilityTraitTabBar = 1ULL << 15;
UIAccessibilityTraits UIAccessibilityTraitHeader = 1ULL << 16;

typedef uint32_t UIAccessibilityNotifications;
UIAccessibilityNotifications UIAccessibilityScreenChangedNotification = 1000;
UIAccessibilityNotifications UIAccessibilityLayoutChangedNotification = 1001;
UIAccessibilityNotifications UIAccessibilityAnnouncementNotification = 1008;
UIAccessibilityNotifications UIAccessibilityPageScrolledNotification = 1009;
UIAccessibilityNotifications UIAccessibilityPauseAssistiveTechnologyNotification = 1010;
UIAccessibilityNotifications UIAccessibilityResumeAssistiveTechnologyNotification = 1011;

NSString *const UIAccessibilityAnnouncementDidFinishNotification = @"UIAccessibilityAnnouncementDidFinishNotification";
NSString *const UIAccessibilityAnnouncementKeyStringValue = @"UIAccessibilityAnnouncementKeyStringValue";
NSString *const UIAccessibilityAnnouncementKeyWasSuccessful = @"UIAccessibilityAnnouncementKeyWasSuccessful";
NSString *const UIAccessibilitySpeechAttributePunctuation = @"UIAccessibilitySpeechAttributePunctuation";
NSString *const UIAccessibilitySpeechAttributeLanguage = @"UIAccessibilitySpeechAttributeLanguage";
NSString *const UIAccessibilitySpeechAttributePitch = @"UIAccessibilitySpeechAttributePitch";
NSString *const UIAccessibilitySpeechAttributeQueueAnnouncement = @"UIAccessibilitySpeechAttributeQueueAnnouncement";

void UIAccessibilityPostNotification(UIAccessibilityNotifications notification, id argument)
{
	(void)notification;
	(void)argument;
}

id UIAccessibilityFocusedElement(NSString *assistiveTechnologyIdentifier)
{
	(void)assistiveTechnologyIdentifier;
	return nil;
}

CGRect UIAccessibilityConvertFrameToScreenCoordinates(CGRect rect, UIView *view)
{
	if (view == nil)
		return rect;
	return [view convertRect:rect toView:nil];
}

UIBezierPath *UIAccessibilityConvertPathToScreenCoordinates(UIBezierPath *path, UIView *view)
{
	(void)view;
	return path;
}

/* No accessibility settings are on. */
BOOL UIAccessibilityIsReduceMotionEnabled(void) { return NO; }
BOOL UIAccessibilityIsReduceTransparencyEnabled(void) { return NO; }
BOOL UIAccessibilityIsVoiceOverRunning(void) { return NO; }
BOOL UIAccessibilityIsBoldTextEnabled(void) { return NO; }
BOOL UIAccessibilityDarkerSystemColorsEnabled(void) { return NO; }

const CGFloat UIViewNoIntrinsicMetric = -1;
NSString *const UITrackingRunLoopMode = @"UITrackingRunLoopMode";

NSString *const UIApplicationWillChangeStatusBarOrientationNotification = @"UIApplicationWillChangeStatusBarOrientationNotification";
NSString *const UIApplicationDidChangeStatusBarOrientationNotification = @"UIApplicationDidChangeStatusBarOrientationNotification";
NSString *const UIApplicationUserDidTakeScreenshotNotification = @"UIApplicationUserDidTakeScreenshotNotification";

NSString *const UIScreenDidConnectNotification = @"UIScreenDidConnectNotification";
NSString *const UIScreenDidDisconnectNotification = @"UIScreenDidDisconnectNotification";
NSString *const UIScreenModeDidChangeNotification = @"UIScreenModeDidChangeNotification";

NSString *const UITextFieldTextDidBeginEditingNotification = @"UITextFieldTextDidBeginEditingNotification";
NSString *const UITextFieldTextDidChangeNotification = @"UITextFieldTextDidChangeNotification";
NSString *const UITextFieldTextDidEndEditingNotification = @"UITextFieldTextDidEndEditingNotification";
NSString *const UITextViewTextDidBeginEditingNotification = @"UITextViewTextDidBeginEditingNotification";
NSString *const UITextViewTextDidChangeNotification = @"UITextViewTextDidChangeNotification";
NSString *const UITextViewTextDidEndEditingNotification = @"UITextViewTextDidEndEditingNotification";

NSString *const UIPasteboardChangedNotification = @"UIPasteboardChangedNotification";
NSArray<NSString *> *UIPasteboardTypeListString;
NSArray<NSString *> *UIPasteboardTypeListURL;
NSArray<NSString *> *UIPasteboardTypeListImage;
NSArray<NSString *> *UIPasteboardTypeListColor;

__attribute__((constructor))
static void UIKitInitPasteboardTypeLists(void)
{
	UIPasteboardTypeListString = @[ @"public.utf8-plain-text", @"public.text" ];
	UIPasteboardTypeListURL = @[ @"public.url" ];
	UIPasteboardTypeListImage = @[ @"public.png", @"public.tiff", @"public.jpeg", @"com.compuserve.gif" ];
	UIPasteboardTypeListColor = @[ @"com.apple.uikit.color" ];
}

UIActivityType const UIActivityTypePostToFacebook = @"com.apple.UIKit.activity.PostToFacebook";
UIActivityType const UIActivityTypePostToTwitter = @"com.apple.UIKit.activity.PostToTwitter";
UIActivityType const UIActivityTypePostToWeibo = @"com.apple.UIKit.activity.PostToWeibo";
UIActivityType const UIActivityTypeMessage = @"com.apple.UIKit.activity.Message";
UIActivityType const UIActivityTypeMail = @"com.apple.UIKit.activity.Mail";
UIActivityType const UIActivityTypePrint = @"com.apple.UIKit.activity.Print";
UIActivityType const UIActivityTypeCopyToPasteboard = @"com.apple.UIKit.activity.CopyToPasteboard";
UIActivityType const UIActivityTypeAssignToContact = @"com.apple.UIKit.activity.AssignToContact";
UIActivityType const UIActivityTypeSaveToCameraRoll = @"com.apple.UIKit.activity.SaveToCameraRoll";
UIActivityType const UIActivityTypeAddToReadingList = @"com.apple.UIKit.activity.AddToReadingList";
UIActivityType const UIActivityTypePostToFlickr = @"com.apple.UIKit.activity.PostToFlickr";
UIActivityType const UIActivityTypePostToVimeo = @"com.apple.UIKit.activity.PostToVimeo";
UIActivityType const UIActivityTypePostToTencentWeibo = @"com.apple.UIKit.activity.TencentWeibo";
UIActivityType const UIActivityTypeAirDrop = @"com.apple.UIKit.activity.AirDrop";
UIActivityType const UIActivityTypeOpenInIBooks = @"com.apple.UIKit.activity.OpenInIBooks";

NSString *const UICollectionElementKindSectionHeader = @"UICollectionElementKindSectionHeader";
NSString *const UICollectionElementKindSectionFooter = @"UICollectionElementKindSectionFooter";

UIFontDescriptorAttributeName const UIFontDescriptorFaceAttribute = @"NSFontFaceAttribute";

UIFontTextStyle const UIFontTextStyleLargeTitle = @"UICTFontTextStyleTitle0";
UIFontTextStyle const UIFontTextStyleTitle1 = @"UICTFontTextStyleTitle1";
UIFontTextStyle const UIFontTextStyleTitle2 = @"UICTFontTextStyleTitle2";
UIFontTextStyle const UIFontTextStyleTitle3 = @"UICTFontTextStyleTitle3";
UIFontTextStyle const UIFontTextStyleHeadline = @"UICTFontTextStyleHeadline";
UIFontTextStyle const UIFontTextStyleSubheadline = @"UICTFontTextStyleSubhead";
UIFontTextStyle const UIFontTextStyleBody = @"UICTFontTextStyleBody";
UIFontTextStyle const UIFontTextStyleCallout = @"UICTFontTextStyleCallout";
UIFontTextStyle const UIFontTextStyleFootnote = @"UICTFontTextStyleFootnote";
UIFontTextStyle const UIFontTextStyleCaption1 = @"UICTFontTextStyleCaption1";
UIFontTextStyle const UIFontTextStyleCaption2 = @"UICTFontTextStyleCaption2";

UIImagePickerControllerInfoKey const UIImagePickerControllerMediaType = @"UIImagePickerControllerMediaType";
UIImagePickerControllerInfoKey const UIImagePickerControllerOriginalImage = @"UIImagePickerControllerOriginalImage";
UIImagePickerControllerInfoKey const UIImagePickerControllerEditedImage = @"UIImagePickerControllerEditedImage";
UIImagePickerControllerInfoKey const UIImagePickerControllerCropRect = @"UIImagePickerControllerCropRect";
UIImagePickerControllerInfoKey const UIImagePickerControllerMediaURL = @"UIImagePickerControllerMediaURL";
UIImagePickerControllerInfoKey const UIImagePickerControllerReferenceURL = @"UIImagePickerControllerReferenceURL";

NSString *const UIStateRestorationViewControllerStoryboardKey = @"UIStateRestorationViewControllerStoryboardKey";
NSString *const UITransitionContextFromViewControllerKey = @"UITransitionContextFromViewControllerKey";
NSString *const UITransitionContextToViewControllerKey = @"UITransitionContextToViewControllerKey";
NSString *const UITransitionContextFromViewKey = @"UITransitionContextFromViewKey";
NSString *const UITransitionContextToViewKey = @"UITransitionContextToViewKey";

/* Notifications and keys newer iOS apps observe or read; nothing here posts most of them. */
NSString *const UIApplicationProtectedDataDidBecomeAvailable = @"UIApplicationProtectedDataDidBecomeAvailable";
NSString *const UIApplicationProtectedDataWillBecomeUnavailable = @"UIApplicationProtectedDataWillBecomeUnavailable";
NSString *const UIApplicationSignificantTimeChangeNotification = @"UIApplicationSignificantTimeChangeNotification";
NSString *const UIApplicationBackgroundRefreshStatusDidChangeNotification = @"UIApplicationBackgroundRefreshStatusDidChangeNotification";
NSString *const UIWindowDidResignKeyNotification = @"UIWindowDidResignKeyNotification";
NSString *const UIWindowDidBecomeKeyNotification = @"UIWindowDidBecomeKeyNotification";
NSString *const UIWindowDidBecomeVisibleNotification = @"UIWindowDidBecomeVisibleNotification";
NSString *const UIWindowDidBecomeHiddenNotification = @"UIWindowDidBecomeHiddenNotification";
NSString *const UIApplicationStatusBarOrientationUserInfoKey = @"UIApplicationStatusBarOrientationUserInfoKey";
NSString *const UIApplicationStatusBarFrameUserInfoKey = @"UIApplicationStatusBarFrameUserInfoKey";
NSString *const UIDeviceBatteryLevelDidChangeNotification = @"UIDeviceBatteryLevelDidChangeNotification";
NSString *const UIDeviceBatteryStateDidChangeNotification = @"UIDeviceBatteryStateDidChangeNotification";
UIApplicationLaunchOptionsKey const UIApplicationLaunchOptionsAnnotationKey = @"UIApplicationLaunchOptionsAnnotationKey";
UIApplicationLaunchOptionsKey const UIApplicationLaunchOptionsRemoteNotificationKey = @"UIApplicationLaunchOptionsRemoteNotificationKey";
UIApplicationLaunchOptionsKey const UIApplicationLaunchOptionsLocalNotificationKey = @"UIApplicationLaunchOptionsLocalNotificationKey";
UIApplicationLaunchOptionsKey const UIApplicationLaunchOptionsLocationKey = @"UIApplicationLaunchOptionsLocationKey";
UIApplicationLaunchOptionsKey const UIApplicationLaunchOptionsShortcutItemKey = @"UIApplicationLaunchOptionsShortcutItemKey";
UIApplicationLaunchOptionsKey const UIApplicationLaunchOptionsUserActivityDictionaryKey = @"UIApplicationLaunchOptionsUserActivityDictionaryKey";
UIApplicationLaunchOptionsKey const UIApplicationLaunchOptionsUserActivityTypeKey = @"UIApplicationLaunchOptionsUserActivityTypeKey";
UIApplicationLaunchOptionsKey const UIApplicationLaunchOptionsBluetoothCentralsKey = @"UIApplicationLaunchOptionsBluetoothCentralsKey";
UIApplicationLaunchOptionsKey const UIApplicationLaunchOptionsBluetoothPeripheralsKey = @"UIApplicationLaunchOptionsBluetoothPeripheralsKey";
UIApplicationLaunchOptionsKey const UIApplicationLaunchOptionsCloudKitShareMetadataKey = @"UIApplicationLaunchOptionsCloudKitShareMetadataKey";
NSString *const UIUserNotificationActionResponseTypedTextKey = @"UIUserNotificationActionResponseTypedTextKey";
NSString *const NSTrackingAttributeName = @"NSTracking";
NSString *const UIFontFeatureTypeIdentifierKey_ForNewSwiftAPI = @"CTFeatureTypeIdentifier";
NSString *const UIFontFeatureSelectorIdentifierKey_ForNewSwiftAPI = @"CTFeatureSelectorIdentifier";

NSString *const UIMenuRoot = @"com.apple.menu.root";
NSString *const UIMenuStandardEdit = @"com.apple.menu.standard-edit";
NSString *const UIMenuFormat = @"com.apple.menu.format";
NSString *const UIMenuLookup = @"com.apple.menu.lookup";
NSString *const UIMenuLearn = @"com.apple.menu.learn";
NSString *const UIMenuShare = @"com.apple.menu.share";
NSString *const UIMenuReplace = @"com.apple.menu.replace";
NSString *const UIMenuSpeech = @"com.apple.menu.speech";
NSString *const UIMenuTextStyle = @"com.apple.menu.text-style";
UIApplicationOpenURLOptionsKey const UIApplicationOpenURLOptionsAnnotationKey = @"UIApplicationOpenURLOptionsAnnotationKey";
UIApplicationOpenURLOptionsKey const UIApplicationOpenURLOptionsSourceApplicationKey = @"UIApplicationOpenURLOptionsSourceApplicationKey";
UIApplicationOpenURLOptionsKey const UIApplicationOpenURLOptionsOpenInPlaceKey = @"UIApplicationOpenURLOptionsOpenInPlaceKey";
NSString *const UIPasteboardOptionExpirationDate = @"UIPasteboardOptionExpirationDate";
NSString *const UIPasteboardOptionLocalOnly = @"UIPasteboardOptionLocalOnly";
NSString *const UIApplicationOpenSettingsURLString = @"app-settings:";

NSString *const UITextContentTypeName = @"name";
NSString *const UITextContentTypeNamePrefix = @"honorific-prefix";
NSString *const UITextContentTypeGivenName = @"given-name";
NSString *const UITextContentTypeMiddleName = @"additional-name";
NSString *const UITextContentTypeFamilyName = @"family-name";
NSString *const UITextContentTypeNameSuffix = @"honorific-suffix";
NSString *const UITextContentTypeNickname = @"nickname";
NSString *const UITextContentTypeJobTitle = @"organization-title";
NSString *const UITextContentTypeOrganizationName = @"organization";
NSString *const UITextContentTypeLocation = @"location";
NSString *const UITextContentTypeFullStreetAddress = @"street-address";
NSString *const UITextContentTypeStreetAddressLine1 = @"address-line1";
NSString *const UITextContentTypeStreetAddressLine2 = @"address-line2";
NSString *const UITextContentTypeAddressCity = @"address-level2";
NSString *const UITextContentTypeAddressState = @"address-level1";
NSString *const UITextContentTypeAddressCityAndState = @"address-city-and-state";
NSString *const UITextContentTypeSublocality = @"sublocality";
NSString *const UITextContentTypeCountryName = @"country-name";
NSString *const UITextContentTypePostalCode = @"postal-code";
NSString *const UITextContentTypeTelephoneNumber = @"tel";
NSString *const UITextContentTypeEmailAddress = @"email";
NSString *const UITextContentTypeURL = @"url";
NSString *const UITextContentTypeCreditCardNumber = @"cc-number";
NSString *const UITextContentTypeUsername = @"username";
NSString *const UITextContentTypePassword = @"password";
NSString *const UITextContentTypeNewPassword = @"new-password";
NSString *const UITextContentTypeOneTimeCode = @"one-time-code";
NSString *const UITextContentTypeShipmentTrackingNumber = @"shipment-tracking-number";
NSString *const UITextContentTypeFlightNumber = @"flight-number";
NSString *const UITextContentTypeDateTime = @"date-time";

/* UIFontWidth is a CGFloat; these are iOS's values. */
const CGFloat UIFontWidthStandard = 0;
const CGFloat UIFontWidthCondensed = -0.2;
const CGFloat UIFontWidthExpanded = 0.2;
const CGFloat UIFontWidthCompressed = -0.3;

UIAccessibilityTraits UIAccessibilityTraitAllowsDirectInteraction = 1 << 13;

NSString *const UIAccessibilityVoiceOverStatusDidChangeNotification = @"UIAccessibilityVoiceOverStatusDidChangeNotification";
NSString *const UIAccessibilitySwitchControlStatusDidChangeNotification = @"UIAccessibilitySwitchControlStatusDidChangeNotification";
NSString *const UIAccessibilityAssistiveTouchStatusDidChangeNotification = @"UIAccessibilityAssistiveTouchStatusDidChangeNotification";
NSString *const UIAccessibilityBoldTextStatusDidChangeNotification = @"UIAccessibilityBoldTextStatusDidChangeNotification";
NSString *const UIAccessibilityButtonShapesEnabledStatusDidChangeNotification = @"UIAccessibilityButtonShapesEnabledStatusDidChangeNotification";
NSString *const UIAccessibilityClosedCaptioningStatusDidChangeNotification = @"UIAccessibilityClosedCaptioningStatusDidChangeNotification";
NSString *const UIAccessibilityDarkerSystemColorsStatusDidChangeNotification = @"UIAccessibilityDarkerSystemColorsStatusDidChangeNotification";
NSString *const UIAccessibilityGrayscaleStatusDidChangeNotification = @"UIAccessibilityGrayscaleStatusDidChangeNotification";
NSString *const UIAccessibilityHearingDevicePairedEarDidChangeNotification = @"UIAccessibilityHearingDevicePairedEarDidChangeNotification";
NSString *const UIAccessibilityInvertColorsStatusDidChangeNotification = @"UIAccessibilityInvertColorsStatusDidChangeNotification";
NSString *const UIAccessibilityMonoAudioStatusDidChangeNotification = @"UIAccessibilityMonoAudioStatusDidChangeNotification";
NSString *const UIAccessibilityOnOffSwitchLabelsDidChangeNotification = @"UIAccessibilityOnOffSwitchLabelsDidChangeNotification";
NSString *const UIAccessibilityReduceMotionStatusDidChangeNotification = @"UIAccessibilityReduceMotionStatusDidChangeNotification";
NSString *const UIAccessibilityReduceTransparencyStatusDidChangeNotification = @"UIAccessibilityReduceTransparencyStatusDidChangeNotification";
NSString *const UIAccessibilityShouldDifferentiateWithoutColorDidChangeNotification = @"UIAccessibilityShouldDifferentiateWithoutColorDidChangeNotification";

BOOL UIAccessibilityButtonShapesEnabled(void) { return NO; }
BOOL UIAccessibilityIsAssistiveTouchRunning(void) { return NO; }
BOOL UIAccessibilityIsClosedCaptioningEnabled(void) { return NO; }
BOOL UIAccessibilityIsGrayscaleEnabled(void) { return NO; }
BOOL UIAccessibilityIsGuidedAccessEnabled(void) { return NO; }
BOOL UIAccessibilityIsInvertColorsEnabled(void) { return NO; }
BOOL UIAccessibilityIsMonoAudioEnabled(void) { return NO; }
BOOL UIAccessibilityIsOnOffSwitchLabelsEnabled(void) { return NO; }
BOOL UIAccessibilityIsShakeToUndoEnabled(void) { return YES; }
BOOL UIAccessibilityIsSwitchControlRunning(void) { return NO; }
BOOL UIAccessibilityPrefersCrossFadeTransitions(void) { return NO; }
BOOL UIAccessibilityShouldDifferentiateWithoutColor(void) { return NO; }
/* UIAccessibilityHearingDeviceEar: no hearing device is paired. */
NSUInteger UIAccessibilityHearingDevicePairedEar(void) { return 0; }

const NSTimeInterval UIApplicationBackgroundFetchIntervalMinimum = 0.0;
const NSTimeInterval UIApplicationBackgroundFetchIntervalNever = 1.7976931348623157e+308;
NSString *const UIApplicationDidChangeStatusBarFrameNotification = @"UIApplicationDidChangeStatusBarFrameNotification";
NSString *const UIApplicationWillChangeStatusBarFrameNotification = @"UIApplicationWillChangeStatusBarFrameNotification";
NSString *const UIContentSizeCategoryNewValueKey = @"UIContentSizeCategoryNewValueKey";
NSString *const UIDeviceProximityStateDidChangeNotification = @"UIDeviceProximityStateDidChangeNotification";
NSString *const UIImagePickerControllerImageURL = @"UIImagePickerControllerImageURL";
NSString *const UIPasteboardDetectionPatternNumber = @"com.apple.uikit.detection-pattern.number";
NSString *const UIPasteboardDetectionPatternProbableWebSearch = @"com.apple.uikit.detection-pattern.probable-web-search";
NSString *const UIPasteboardDetectionPatternProbableWebURL = @"com.apple.uikit.detection-pattern.probable-web-url";
NSString *const UIScreenBrightnessDidChangeNotification = @"UIScreenBrightnessDidChangeNotification";
NSString *const UIScreenCapturedDidChangeNotification = @"UIScreenCapturedDidChangeNotification";
const CGFloat UISheetPresentationControllerAutomaticDimension = -1.0;
NSString *const UISheetPresentationControllerDetentIdentifierLarge = @"com.apple.UIKit.large";
NSString *const UISheetPresentationControllerDetentIdentifierMedium = @"com.apple.UIKit.medium";
NSString *const UIActivityTypeMarkupAsPDF = @"com.apple.UIKit.activity.MarkupAsPDF";
NSString *const UITextAttributeFont = @"NSFont";
NSString *const UITextAttributeTextColor = @"NSColor";
NSString *const UITextAttributeTextShadowColor = @"UITextAttributeTextShadowColor";
NSString *const UITextAttributeTextShadowOffset = @"UITextAttributeTextShadowOffset";
