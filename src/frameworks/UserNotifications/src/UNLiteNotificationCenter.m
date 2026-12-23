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

/* The notification center of an iOS build: it hands requests to
   usernotificationsd, whose notifications SpringBoard shows (the protocol is
   in UNLite.h). The macOS build's, on usernoted, is UNUserNotificationCenter.m. */

#import <UserNotifications/UserNotifications.h>
#import "UNLite.h"
#include <pthread.h>
#include <unistd.h>

/* Darling asks no one: every app may notify, in every way. */
@interface UNLiteNotificationSettings : UNNotificationSettings
@end

@implementation UNLiteNotificationSettings
- (UNAuthorizationStatus) authorizationStatus { return UNAuthorizationStatusAuthorized; }
- (UNNotificationSetting) soundSetting { return UNNotificationSettingEnabled; }
- (UNNotificationSetting) badgeSetting { return UNNotificationSettingEnabled; }
- (UNNotificationSetting) alertSetting { return UNNotificationSettingEnabled; }
- (UNNotificationSetting) notificationCenterSetting { return UNNotificationSettingEnabled; }
- (UNNotificationSetting) lockScreenSetting { return UNNotificationSettingEnabled; }
- (UNNotificationSetting) carPlaySetting { return UNNotificationSettingNotSupported; }
- (UNNotificationSetting) criticalAlertSetting { return UNNotificationSettingEnabled; }
- (UNNotificationSetting) announcementSetting { return UNNotificationSettingNotSupported; }
- (UNNotificationSetting) timeSensitiveSetting { return UNNotificationSettingEnabled; }
- (UNNotificationSetting) scheduledDeliverySetting { return UNNotificationSettingDisabled; }
- (UNNotificationSetting) directMessagesSetting { return UNNotificationSettingNotSupported; }
- (UNAlertStyle) alertStyle { return UNAlertStyleBanner; }
- (UNShowPreviewsSetting) showPreviewsSetting { return UNShowPreviewsSettingAlways; }
- (BOOL) providesAppNotificationSettings { return NO; }
@end

static void *UNThreadMain(void *block)
{
	void (^work)(void) = (__bridge_transfer void (^)(void))block;
	work();
	return NULL;
}

static void UNDetach(void (^work)(void))
{
	pthread_t thread;
	pthread_attr_t attributes;
	pthread_attr_init(&attributes);
	pthread_attr_setdetachstate(&attributes, PTHREAD_CREATE_DETACHED);
	pthread_create(&thread, &attributes, UNThreadMain, (__bridge_retained void *)[work copy]);
	pthread_attr_destroy(&attributes);
}

@implementation UNUserNotificationCenter {
	NSString *_bundleIdentifier;
	dispatch_queue_t _queue;
	__weak id<UNUserNotificationCenterDelegate> _currentDelegate;
	BOOL _checkingIn;
	NSSet *_categories;
}

+ (UNUserNotificationCenter *) currentNotificationCenter
{
	static UNUserNotificationCenter *center;
	static dispatch_once_t once;
	dispatch_once(&once, ^{
		center = [[self alloc] init];
	});
	return center;
}

- (instancetype) init
{
	if ((self = [super init])) {
		_bundleIdentifier = [[NSBundle mainBundle] bundleIdentifier] ?: [[NSProcessInfo processInfo] processName];
		_queue = dispatch_queue_create("com.apple.usernotifications.UNUserNotificationCenter", DISPATCH_QUEUE_SERIAL);
	}
	return self;
}

- (BOOL) supportsContentExtensions { return NO; }

- (id<UNUserNotificationCenterDelegate>) delegate
{
	@synchronized (self) {
		return _currentDelegate;
	}
}

/* With a delegate the app hears about its notifications, so it checks in
   with the daemon then: from that connection come the notifications that
   arrive while it is in front, and what the user did with others. */
- (void) setDelegate: (id<UNUserNotificationCenterDelegate>) delegate
{
	@synchronized (self) {
		_currentDelegate = delegate;
		if (delegate == nil || _checkingIn)
			return;
		_checkingIn = YES;
	}
	UNDetach(^{
		[self un_serveEvents];
	});
}

- (NSDictionary *) un_request: (NSString *) op with: (NSDictionary *) arguments
{
	NSMutableDictionary *message = [NSMutableDictionary dictionaryWithDictionary:arguments ?: @{}];
	message[@"op"] = op;
	message[@"bundleIdentifier"] = _bundleIdentifier;
	return UNLiteRequest(message);
}

static NSError *UNDaemonError(NSDictionary *reply)
{
	if (reply == nil)
		return [NSError errorWithDomain:UNErrorDomain code:UNErrorCodeNotificationsNotAllowed
		                       userInfo:@{ NSLocalizedDescriptionKey: @"Notifications are not available: usernotificationsd is not running." }];
	if (reply[@"error"] != nil)
		return [NSError errorWithDomain:UNErrorDomain code:[reply[@"code"] integerValue] ?: UNErrorCodeNotificationInvalidNoContent
		                       userInfo:@{ NSLocalizedDescriptionKey: reply[@"error"] }];
	return nil;
}

- (void) requestAuthorizationWithOptions: (UNAuthorizationOptions) options completionHandler: (void (^)(BOOL granted, NSError *error)) completionHandler
{
	if (completionHandler != nil)
		dispatch_async(_queue, ^{
			completionHandler(YES, nil);
		});
}

- (void) getNotificationSettingsWithCompletionHandler: (void (^)(UNNotificationSettings *settings)) completionHandler
{
	if (completionHandler != nil)
		dispatch_async(_queue, ^{
			completionHandler([[UNLiteNotificationSettings alloc] init]);
		});
}

- (void) addNotificationRequest: (UNNotificationRequest *) request withCompletionHandler: (void (^)(NSError *error)) completionHandler
{
	NSDictionary *wire = UNLiteWireRequest(request);
	dispatch_async(_queue, ^{
		NSError *error = UNDaemonError([self un_request:@"add" with:@{ @"request": wire }]);
		if (error != nil)
			NSLog(@"UserNotifications: cannot add %@: %@", request.identifier, [error localizedDescription]);
		if (completionHandler != nil)
			completionHandler(error);
	});
}

- (void) getPendingNotificationRequestsWithCompletionHandler: (void (^)(NSArray<UNNotificationRequest *> *requests)) completionHandler
{
	dispatch_async(_queue, ^{
		NSMutableArray *requests = [NSMutableArray array];
		for (NSDictionary *wire in [self un_request:@"pending" with:nil][@"requests"]) {
			UNNotificationRequest *request = UNLiteRequestFromWire(wire);
			if (request != nil)
				[requests addObject:request];
		}
		completionHandler(requests);
	});
}

- (void) un_send: (NSString *) op identifiers: (NSArray<NSString *> *) identifiers
{
	NSDictionary *arguments = identifiers != nil ? @{ @"identifiers": [identifiers copy] } : nil;
	dispatch_async(_queue, ^{
		[self un_request:op with:arguments];
	});
}

- (void) removePendingNotificationRequestsWithIdentifiers: (NSArray<NSString *> *) identifiers
{
	[self un_send:@"removePending" identifiers:identifiers ?: @[]];
}

- (void) removeAllPendingNotificationRequests
{
	[self un_send:@"removePending" identifiers:nil];
}

- (void) getDeliveredNotificationsWithCompletionHandler: (void (^)(NSArray<UNNotification *> *notifications)) completionHandler
{
	dispatch_async(_queue, ^{
		NSMutableArray *notifications = [NSMutableArray array];
		for (NSDictionary *wire in [self un_request:@"delivered" with:nil][@"notifications"]) {
			UNNotification *notification = UNLiteNotificationFromWire(wire);
			if (notification != nil)
				[notifications addObject:notification];
		}
		completionHandler(notifications);
	});
}

- (void) removeDeliveredNotificationsWithIdentifiers: (NSArray<NSString *> *) identifiers
{
	[self un_send:@"removeDelivered" identifiers:identifiers ?: @[]];
}

- (void) removeAllDeliveredNotifications
{
	[self un_send:@"removeDelivered" identifiers:nil];
}

- (void) setNotificationCategories: (NSSet<UNNotificationCategory *> *) categories
{
	NSMutableArray *wire = [NSMutableArray array];
	for (UNNotificationCategory *category in categories)
		[wire addObject:UNLiteWireCategory(category)];
	@synchronized (self) {
		_categories = [categories copy];
	}
	dispatch_async(_queue, ^{
		[self un_request:@"setCategories" with:@{ @"categories": wire }];
	});
}

- (void) getNotificationCategoriesWithCompletionHandler: (void (^)(NSSet<UNNotificationCategory *> *categories)) completionHandler
{
	dispatch_async(_queue, ^{
		NSMutableSet *categories = [NSMutableSet set];
		NSDictionary *reply = [self un_request:@"categories" with:nil];
		if (reply == nil) {
			@synchronized (self) {
				[categories unionSet:self->_categories ?: [NSSet set]];
			}
		}
		for (NSDictionary *wire in reply[@"categories"]) {
			UNNotificationCategory *category = UNLiteCategoryFromWire(wire);
			if (category != nil)
				[categories addObject:category];
		}
		completionHandler(categories);
	});
}

- (void) setBadgeCount: (NSInteger) count withCompletionHandler: (void (^)(NSError *error)) completionHandler
{
	if (completionHandler != nil)
		dispatch_async(_queue, ^{
			completionHandler(nil);
		});
}

#pragma mark Events

/* The check-in connection, on a thread of its own: it waits for the
   daemon's events for as long as the app runs, reconnecting if the daemon
   restarts. */
- (void) un_serveEvents
{
	unsigned int wait = 1;
	for (;;) {
		@autoreleasepool {
			int fd = UNLiteConnect();
			if (fd >= 0 && UNLiteSend(fd, @{ @"op": @"checkin", @"bundleIdentifier": _bundleIdentifier, @"pid": @(getpid()) })) {
				wait = 1;
				NSDictionary *event;
				while ((event = UNLiteReceive(fd)) != nil) {
					@autoreleasepool {
						[self un_handleEvent:event fd:fd];
					}
				}
			}
			if (fd >= 0)
				close(fd);
		}
		sleep(wait);
		wait = MIN(wait * 2, 30u);
	}
}

- (void) un_handleEvent: (NSDictionary *) event fd: (int) fd
{
	NSString *op = event[@"op"];
	UNNotification *notification = UNLiteNotificationFromWire(event[@"notification"]);
	if (notification == nil)
		return;

	if ([op isEqualToString:@"present"]) {
		id token = event[@"token"] ?: @0;
		dispatch_async(dispatch_get_main_queue(), ^{
			id<UNUserNotificationCenterDelegate> delegate = self.delegate;
			__block BOOL answered = NO;
			void (^answer)(UNNotificationPresentationOptions) = ^(UNNotificationPresentationOptions options) {
				if (answered)
					return;
				answered = YES;
				UNLiteSend(fd, @{ @"op": @"presentOptions", @"token": token, @"options": @(options) });
			};
			if ([delegate respondsToSelector:@selector(userNotificationCenter:willPresentNotification:withCompletionHandler:)])
				[delegate userNotificationCenter:self willPresentNotification:notification withCompletionHandler:answer];
			else
				answer(UNNotificationPresentationOptionNone);
		});
	} else if ([op isEqualToString:@"response"]) {
		UNNotificationResponse *response = [UNNotificationResponse responseWithNotification:notification actionIdentifier:event[@"action"] ?: UNNotificationDefaultActionIdentifier];
		dispatch_async(dispatch_get_main_queue(), ^{
			id<UNUserNotificationCenterDelegate> delegate = self.delegate;
			if ([delegate respondsToSelector:@selector(userNotificationCenter:didReceiveNotificationResponse:withCompletionHandler:)])
				[delegate userNotificationCenter:self didReceiveNotificationResponse:response withCompletionHandler:^{}];
		});
	}
}

@end
