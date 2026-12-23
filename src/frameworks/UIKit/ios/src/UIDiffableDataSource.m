/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Team

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.
*/

#import <UIKit/UIDiffableDataSource.h>
#import "UIKitPrivate.h"
#import <objc/runtime.h>

static char UIKitReconfiguredItemsKey;

@implementation NSDiffableDataSourceSnapshot (UIKit)

/* Applying a snapshot reloads everything, so the marks are only reported back. */
- (NSArray *)reconfiguredItemIdentifiers
{
	return objc_getAssociatedObject(self, &UIKitReconfiguredItemsKey) ?: @[];
}

- (void)reconfigureItemsWithIdentifiers:(NSArray *)identifiers
{
	NSArray *marked = [[self reconfiguredItemIdentifiers] arrayByAddingObjectsFromArray:identifiers];
	objc_setAssociatedObject(self, &UIKitReconfiguredItemsKey, marked, OBJC_ASSOCIATION_COPY_NONATOMIC);
}

- (id)uikitItemAtSection:(NSInteger)section index:(NSInteger)index
{
	NSArray *sections = [self sectionIdentifiers];
	if (section < 0 || section >= (NSInteger)[sections count])
		return nil;
	NSArray *items = [self itemIdentifiersInSectionWithIdentifier:[sections objectAtIndex:section]];
	return index >= 0 && index < (NSInteger)[items count] ? [items objectAtIndex:index] : nil;
}

- (NSIndexPath *)uikitIndexPathOfItem:(id)item
{
	id section = item != nil ? [self sectionIdentifierForSectionContainingItemIdentifier:item] : nil;
	if (section == nil)
		return nil;
	NSUInteger row = [[self itemIdentifiersInSectionWithIdentifier:section] indexOfObject:item];
	return [NSIndexPath indexPathForRow:row inSection:[self indexOfSectionIdentifier:section]];
}

@end

/* What both data sources keep: the snapshot shown. */
#define UIKIT_DIFFABLE_COMMON(viewType, view) \
- (NSDiffableDataSourceSnapshot *)snapshot { return [_snapshot copy]; } \
\
- (void)applySnapshot:(NSDiffableDataSourceSnapshot *)snapshot animatingDifferences:(BOOL)animate \
{ \
	[self applySnapshot:snapshot animatingDifferences:animate completion:nil]; \
} \
\
- (void)applySnapshot:(NSDiffableDataSourceSnapshot *)snapshot animatingDifferences:(BOOL)animate completion:(void (^)(void))completion \
{ \
	[self applySnapshotUsingReloadData:snapshot completion:completion]; \
} \
\
- (void)applySnapshotUsingReloadData:(NSDiffableDataSourceSnapshot *)snapshot \
{ \
	[self applySnapshotUsingReloadData:snapshot completion:nil]; \
} \
\
- (void)applySnapshotUsingReloadData:(NSDiffableDataSourceSnapshot *)snapshot completion:(void (^)(void))completion \
{ \
	_snapshot = [snapshot copy] ?: [[NSDiffableDataSourceSnapshot alloc] init]; \
	[view reloadData]; \
	if (completion != nil) \
		dispatch_async(dispatch_get_main_queue(), completion); \
} \
\
- (id)itemIdentifierForIndexPath:(NSIndexPath *)indexPath \
{ \
	return [_snapshot uikitItemAtSection:[indexPath section] index:[indexPath item]]; \
} \
\
- (NSIndexPath *)indexPathForItemIdentifier:(id)identifier \
{ \
	return [_snapshot uikitIndexPathOfItem:identifier]; \
} \
\
- (id)sectionIdentifierForIndex:(NSInteger)index \
{ \
	NSArray *sections = [_snapshot sectionIdentifiers]; \
	return index >= 0 && index < (NSInteger)[sections count] ? [sections objectAtIndex:index] : nil; \
} \
\
- (NSInteger)indexForSectionIdentifier:(id)identifier \
{ \
	return [_snapshot indexOfSectionIdentifier:identifier]; \
}

@implementation UITableViewDiffableDataSource {
	__weak UITableView *_tableView;
	UITableViewDiffableDataSourceCellProvider _cellProvider;
	NSDiffableDataSourceSnapshot *_snapshot;
}

@synthesize defaultRowAnimation = _defaultRowAnimation;

- (instancetype)initWithTableView:(UITableView *)tableView cellProvider:(UITableViewDiffableDataSourceCellProvider)cellProvider
{
	if ((self = [super init])) {
		_tableView = tableView;
		_cellProvider = [cellProvider copy];
		_snapshot = [[NSDiffableDataSourceSnapshot alloc] init];
		_defaultRowAnimation = UITableViewRowAnimationAutomatic;
		[tableView setDataSource:self];
	}
	return self;
}

UIKIT_DIFFABLE_COMMON(UITableView, _tableView)

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
	return [_snapshot numberOfSections];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
	id identifier = [self sectionIdentifierForIndex:section];
	return identifier != nil ? [_snapshot numberOfItemsInSection:identifier] : 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
	UITableViewCell *cell = _cellProvider != nil ? _cellProvider(tableView, indexPath, [self itemIdentifierForIndexPath:indexPath]) : nil;
	if (cell == nil)
		[NSException raise:NSInternalInconsistencyException format:@"UITableView dataSource returned a nil cell for row at index path: %@", indexPath];
	return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section { return nil; }
- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section { return nil; }
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath { return NO; }

@end

@implementation UICollectionViewDiffableDataSource {
	__weak UICollectionView *_collectionView;
	UICollectionViewDiffableDataSourceCellProvider _cellProvider;
	NSDiffableDataSourceSnapshot *_snapshot;
}

@synthesize supplementaryViewProvider = _supplementaryViewProvider;

- (instancetype)initWithCollectionView:(UICollectionView *)collectionView cellProvider:(UICollectionViewDiffableDataSourceCellProvider)cellProvider
{
	if ((self = [super init])) {
		_collectionView = collectionView;
		_cellProvider = [cellProvider copy];
		_snapshot = [[NSDiffableDataSourceSnapshot alloc] init];
		[collectionView setDataSource:self];
	}
	return self;
}

UIKIT_DIFFABLE_COMMON(UICollectionView, _collectionView)

- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
	return [_snapshot numberOfSections];
}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
	id identifier = [self sectionIdentifierForIndex:section];
	return identifier != nil ? [_snapshot numberOfItemsInSection:identifier] : 0;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
	UICollectionViewCell *cell = _cellProvider != nil ? _cellProvider(collectionView, indexPath, [self itemIdentifierForIndexPath:indexPath]) : nil;
	if (cell == nil)
		[NSException raise:NSInternalInconsistencyException format:@"UICollectionView dataSource returned a nil cell for item at index path: %@", indexPath];
	return cell;
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath
{
	return _supplementaryViewProvider != nil ? _supplementaryViewProvider(collectionView, kind, indexPath) : nil;
}

@end
