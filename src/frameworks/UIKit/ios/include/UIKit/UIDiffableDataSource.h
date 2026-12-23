/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Team

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.
*/

#ifndef UIKIT_UIDIFFABLEDATASOURCE_H
#define UIKIT_UIDIFFABLEDATASOURCE_H

#import <UIKit/UITableView.h>
#import <UIKit/UICollectionView.h>

/* The snapshot class is AppKit's; these are the parts only iOS has. */
#import <AppKit/NSDiffableDataSourceSnapshot.h>

@interface NSDiffableDataSourceSnapshot (UIKit)
@property (nonatomic, readonly) NSArray *reconfiguredItemIdentifiers;
- (void)reconfigureItemsWithIdentifiers:(NSArray *)identifiers;
@end

typedef UITableViewCell *(^UITableViewDiffableDataSourceCellProvider)(UITableView *tableView, NSIndexPath *indexPath, id itemIdentifier);

/*
 * A table's data source made from snapshots. Applying one reloads the
 * table: nothing is animated.
 */
@interface UITableViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType> : NSObject <UITableViewDataSource>
- (instancetype)initWithTableView:(UITableView *)tableView cellProvider:(UITableViewDiffableDataSourceCellProvider)cellProvider;
- (NSDiffableDataSourceSnapshot *)snapshot;
- (void)applySnapshot:(NSDiffableDataSourceSnapshot *)snapshot animatingDifferences:(BOOL)animatingDifferences;
- (void)applySnapshot:(NSDiffableDataSourceSnapshot *)snapshot animatingDifferences:(BOOL)animatingDifferences completion:(void (^)(void))completion;
- (void)applySnapshotUsingReloadData:(NSDiffableDataSourceSnapshot *)snapshot;
- (void)applySnapshotUsingReloadData:(NSDiffableDataSourceSnapshot *)snapshot completion:(void (^)(void))completion;
- (ItemIdentifierType)itemIdentifierForIndexPath:(NSIndexPath *)indexPath;
- (NSIndexPath *)indexPathForItemIdentifier:(ItemIdentifierType)identifier;
- (SectionIdentifierType)sectionIdentifierForIndex:(NSInteger)index;
- (NSInteger)indexForSectionIdentifier:(SectionIdentifierType)identifier;
@property (nonatomic) UITableViewRowAnimation defaultRowAnimation;
@end

typedef UICollectionViewCell *(^UICollectionViewDiffableDataSourceCellProvider)(UICollectionView *collectionView, NSIndexPath *indexPath, id itemIdentifier);
typedef UICollectionReusableView *(^UICollectionViewDiffableDataSourceSupplementaryViewProvider)(UICollectionView *collectionView, NSString *elementKind, NSIndexPath *indexPath);

@interface UICollectionViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType> : NSObject <UICollectionViewDataSource>
- (instancetype)initWithCollectionView:(UICollectionView *)collectionView cellProvider:(UICollectionViewDiffableDataSourceCellProvider)cellProvider;
@property (nonatomic, copy) UICollectionViewDiffableDataSourceSupplementaryViewProvider supplementaryViewProvider;
- (NSDiffableDataSourceSnapshot *)snapshot;
- (void)applySnapshot:(NSDiffableDataSourceSnapshot *)snapshot animatingDifferences:(BOOL)animatingDifferences;
- (void)applySnapshot:(NSDiffableDataSourceSnapshot *)snapshot animatingDifferences:(BOOL)animatingDifferences completion:(void (^)(void))completion;
- (void)applySnapshotUsingReloadData:(NSDiffableDataSourceSnapshot *)snapshot;
- (void)applySnapshotUsingReloadData:(NSDiffableDataSourceSnapshot *)snapshot completion:(void (^)(void))completion;
- (ItemIdentifierType)itemIdentifierForIndexPath:(NSIndexPath *)indexPath;
- (NSIndexPath *)indexPathForItemIdentifier:(ItemIdentifierType)identifier;
- (SectionIdentifierType)sectionIdentifierForIndex:(NSInteger)index;
- (NSInteger)indexForSectionIdentifier:(SectionIdentifierType)identifier;
@end

#endif /* UIKIT_UIDIFFABLEDATASOURCE_H */
