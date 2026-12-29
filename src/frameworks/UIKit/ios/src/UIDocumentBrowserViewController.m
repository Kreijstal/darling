/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Developers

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

#import <UIKit/UIKit.h>

NSString *const UIDocumentBrowserErrorDomain = @"UIDocumentBrowserErrorDomain";

typedef NS_OPTIONS(NSInteger, UIDocumentBrowserActionAvailability) {
	UIDocumentBrowserActionAvailabilityMenu = 1 << 0,
	UIDocumentBrowserActionAvailabilityNavigationBar = 1 << 1,
};

typedef NS_ENUM(NSUInteger, UIDocumentBrowserImportMode) {
	UIDocumentBrowserImportModeNone,
	UIDocumentBrowserImportModeCopy,
	UIDocumentBrowserImportModeMove,
};

typedef NS_ENUM(NSUInteger, UIDocumentBrowserUserInterfaceStyle) {
	UIDocumentBrowserUserInterfaceStyleWhite = 0,
	UIDocumentBrowserUserInterfaceStyleLight,
	UIDocumentBrowserUserInterfaceStyleDark,
};

@interface UIDocumentBrowserAction : NSObject
@property (nonatomic, readonly) NSString *identifier;
@property (nonatomic, readonly) NSString *localizedTitle;
@property (nonatomic, readonly) UIDocumentBrowserActionAvailability availability;
@property (nonatomic, readonly) void (^handler)(NSArray<NSURL *> *urls);
@property (nonatomic, strong, nullable) UIImage *image;
@property (nonatomic, copy) NSArray<NSString *> *supportedContentTypes;
@property (nonatomic) BOOL supportsMultipleItems;
- (instancetype)initWithIdentifier:(NSString *)identifier
					localizedTitle:(NSString *)localizedTitle
					  availability:(UIDocumentBrowserActionAvailability)availability
						   handler:(void (^)(NSArray<NSURL *> *urls))handler;
@end

@implementation UIDocumentBrowserAction

- (instancetype)initWithIdentifier:(NSString *)identifier
					localizedTitle:(NSString *)localizedTitle
					  availability:(UIDocumentBrowserActionAvailability)availability
						   handler:(void (^)(NSArray<NSURL *> *urls))handler
{
	if ((self = [super init])) {
		_identifier = [identifier copy];
		_localizedTitle = [localizedTitle copy];
		_availability = availability;
		_handler = [handler copy];
		_supportedContentTypes = @[];
	}
	return self;
}

@end

@interface UIDocumentBrowserTransitionController : NSObject
@property (nonatomic, strong, nullable) NSProgress *loadingProgress;
@property (nonatomic, weak, nullable) UIView *targetView;
@end

@implementation UIDocumentBrowserTransitionController

- (NSTimeInterval)transitionDuration:(id)transitionContext
{
	(void)transitionContext;
	return 0.25;
}

- (void)animateTransition:(id)transitionContext
{
	if ([transitionContext respondsToSelector:@selector(completeTransition:)]) {
		[transitionContext completeTransition:YES];
	}
}

@end

@interface UIDocumentBrowserViewController : UIViewController
@property (nonatomic, weak, nullable) id delegate;
@property (nonatomic) BOOL allowsDocumentCreation;
@property (nonatomic) BOOL allowsPickingMultipleItems;
@property (nonatomic, readonly, copy, nullable) NSArray<NSString *> *allowedContentTypes;
@property (nonatomic, readonly, copy, nullable) NSArray<NSString *> *recentDocumentsContentTypes;
@property (nonatomic, copy) NSArray<UIBarButtonItem *> *additionalLeadingNavigationBarButtonItems;
@property (nonatomic, copy) NSArray<UIBarButtonItem *> *additionalTrailingNavigationBarButtonItems;
@property (nonatomic, copy) NSArray<UIDocumentBrowserAction *> *customActions;
@property (nonatomic, readonly, copy) NSArray *contentTypesForRecentDocuments;
@property (nonatomic) BOOL shouldShowFileExtensions;
@property (nonatomic) UIDocumentBrowserUserInterfaceStyle browserUserInterfaceStyle;
@property (nonatomic, copy) NSString *localizedCreateDocumentActionTitle;
@property (nonatomic) CGFloat defaultDocumentAspectRatio;
- (instancetype)initForOpeningContentTypes:(nullable NSArray *)contentTypes;
- (instancetype)initForOpeningFilesWithContentTypes:(nullable NSArray<NSString *> *)allowedContentTypes;
- (void)renameDocumentAtURL:(NSURL *)documentURL proposedName:(NSString *)proposedName completionHandler:(void (^)(NSURL * _Nullable finalURL, NSError * _Nullable error))completionHandler;
- (UIDocumentBrowserTransitionController *)transitionControllerForDocumentAtURL:(NSURL *)documentURL;
- (UIDocumentBrowserTransitionController *)transitionControllerForDocumentURL:(NSURL *)documentURL;
- (void)revealDocumentAtURL:(NSURL *)url importIfNeeded:(BOOL)importIfNeeded completion:(void (^ _Nullable)(NSURL * _Nullable revealedDocumentURL, NSError * _Nullable error))completion;
- (void)importDocumentAtURL:(NSURL *)documentURL nextToDocumentAtURL:(NSURL *)neighbourURL mode:(UIDocumentBrowserImportMode)importMode completionHandler:(void (^)(NSURL * _Nullable, NSError * _Nullable))completion;
@end

@implementation UIDocumentBrowserViewController {
	NSArray *_contentTypes;
}

- (void)_commonInitWithContentTypes:(nullable NSArray *)contentTypes
{
	_allowsDocumentCreation = YES;
	_allowsPickingMultipleItems = NO;
	_additionalLeadingNavigationBarButtonItems = @[];
	_additionalTrailingNavigationBarButtonItems = @[];
	_customActions = @[];
	_contentTypes = contentTypes ? [contentTypes copy] : @[];
	_localizedCreateDocumentActionTitle = @"Create Document";
	_defaultDocumentAspectRatio = 2.0 / 3.0;
}

- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil
{
	if ((self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil])) {
		[self _commonInitWithContentTypes:nil];
	}
	return self;
}

- (instancetype)initForOpeningContentTypes:(nullable NSArray *)contentTypes
{
	if ((self = [super initWithNibName:nil bundle:nil])) {
		[self _commonInitWithContentTypes:contentTypes];
	}
	return self;
}

- (instancetype)initForOpeningFilesWithContentTypes:(nullable NSArray<NSString *> *)allowedContentTypes
{
	if ((self = [super initWithNibName:nil bundle:nil])) {
		[self _commonInitWithContentTypes:allowedContentTypes];
		_allowedContentTypes = [allowedContentTypes copy];
	}
	return self;
}

- (NSArray *)contentTypesForRecentDocuments
{
	return _contentTypes ?: @[];
}

- (NSArray<NSString *> *)recentDocumentsContentTypes
{
	return _allowedContentTypes ?: @[];
}

- (void)renameDocumentAtURL:(NSURL *)documentURL
			   proposedName:(NSString *)proposedName
		  completionHandler:(void (^)(NSURL * _Nullable finalURL, NSError * _Nullable error))completionHandler
{
	NSURL *dest = [[documentURL URLByDeletingLastPathComponent] URLByAppendingPathComponent:proposedName];
	NSError *err = nil;
	BOOL ok = [[NSFileManager defaultManager] moveItemAtURL:documentURL toURL:dest error:&err];
	if (completionHandler) {
		completionHandler(ok ? dest : nil, err);
	}
}

- (UIDocumentBrowserTransitionController *)transitionControllerForDocumentAtURL:(NSURL *)documentURL
{
	(void)documentURL;
	return [[UIDocumentBrowserTransitionController alloc] init];
}

- (UIDocumentBrowserTransitionController *)transitionControllerForDocumentURL:(NSURL *)documentURL
{
	return [self transitionControllerForDocumentAtURL:documentURL];
}

- (void)revealDocumentAtURL:(NSURL *)url
			 importIfNeeded:(BOOL)importIfNeeded
				 completion:(void (^ _Nullable)(NSURL * _Nullable revealedDocumentURL, NSError * _Nullable error))completion
{
	(void)importIfNeeded;
	if (completion) {
		dispatch_async(dispatch_get_main_queue(), ^{
			completion(url, nil);
		});
	}
}

- (void)importDocumentAtURL:(NSURL *)documentURL
		nextToDocumentAtURL:(NSURL *)neighbourURL
					   mode:(UIDocumentBrowserImportMode)importMode
		  completionHandler:(void (^)(NSURL * _Nullable, NSError * _Nullable))completion
{
	NSURL *targetDir = [neighbourURL URLByDeletingLastPathComponent];
	if (!targetDir) {
		NSArray<NSURL *> *docs = [[NSFileManager defaultManager] URLsForDirectory:NSDocumentDirectory inDomains:NSUserDomainMask];
		targetDir = docs.firstObject;
	}
	NSURL *dest = [targetDir URLByAppendingPathComponent:documentURL.lastPathComponent];
	NSError *err = nil;
	BOOL ok = YES;
	if (importMode == UIDocumentBrowserImportModeCopy && ![documentURL isEqual:dest]) {
		ok = [[NSFileManager defaultManager] copyItemAtURL:documentURL toURL:dest error:&err];
	} else if (importMode == UIDocumentBrowserImportModeMove && ![documentURL isEqual:dest]) {
		ok = [[NSFileManager defaultManager] moveItemAtURL:documentURL toURL:dest error:&err];
	} else {
		dest = documentURL;
	}
	if (completion) {
		dispatch_async(dispatch_get_main_queue(), ^{
			completion(ok ? dest : nil, err);
		});
	}
}

@end

@interface UIDocumentViewControllerLaunchOptions : NSObject
@property (nonatomic, strong, nullable) UIDocumentBrowserViewController *browserViewController;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, strong, nullable) UIAction *primaryAction;
@property (nonatomic, strong, nullable) UIAction *secondaryAction;
@property (nonatomic, strong, nullable) UIView *foregroundAccessoryView;
@property (nonatomic, strong, nullable) UIView *backgroundAccessoryView;
@property (nonatomic, strong, nullable) UIView *documentTargetView;
@end

@implementation UIDocumentViewControllerLaunchOptions

- (instancetype)init
{
	if ((self = [super init])) {
		_title = @"";
	}
	return self;
}

@end

@class UIBarButtonItemGroup;

@interface UIDocumentViewController : UIViewController
@property (nonatomic, strong, nullable) id document;
@property (nonatomic, strong) UIDocumentViewControllerLaunchOptions *launchOptions;
@property (nonatomic, readonly) UIBarButtonItemGroup *undoRedoItemGroup;
- (instancetype)initWithDocument:(nullable id)document;
- (void)openDocumentWithCompletionHandler:(void (^)(BOOL success))completionHandler;
- (void)navigationItemDidUpdate;
- (void)documentDidOpen;
@end

@implementation UIDocumentViewController

- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil
{
	if ((self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil])) {
		_launchOptions = [[UIDocumentViewControllerLaunchOptions alloc] init];
	}
	return self;
}

- (instancetype)initWithDocument:(nullable id)document
{
	if ((self = [self initWithNibName:nil bundle:nil])) {
		_document = document;
	}
	return self;
}

- (void)setDocument:(id)document
{
	if (_document != document) {
		_document = document;
		[self navigationItemDidUpdate];
	}
}

- (void)openDocumentWithCompletionHandler:(void (^)(BOOL success))completionHandler
{
	if ([_document respondsToSelector:@selector(openWithCompletionHandler:)]) {
		[_document performSelector:@selector(openWithCompletionHandler:) withObject:^(BOOL success) {
			if (success) {
				[self documentDidOpen];
			}
			if (completionHandler) {
				completionHandler(success);
			}
		}];
	} else {
		[self documentDidOpen];
		if (completionHandler) {
			completionHandler(_document != nil);
		}
	}
}

- (void)navigationItemDidUpdate
{
}

- (void)documentDidOpen
{
}

@end
