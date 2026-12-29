project(UIKit_iOS)

# The UIKit iOS apps run on: UIView is an NSView here. macOS builds use the one
# in the parent directory (see DARLING_IOS in the top CMakeLists.txt), which
# also provides the macOS SDK's headers.

# UIKit exists only for 64-bit processes, so no 32-bit slice is built.
set(DARLING_LIB_64BIT_ONLY TRUE)

# Asset catalogs' bitmaps are LZFSE and LZVN compressed. The decoder is built in, as in libcompression, whose
# interface has no raw LZVN.
set(LZFSE_DIR ${CMAKE_SOURCE_DIR}/src/external/lzfse/src)

add_framework(UIKit
    IOSSUPPORT
    CURRENT_VERSION
    VERSION A
    SOURCES
        src/UIResponder.m
        src/UIKeyInput.m
        src/UIApplication.m
        src/UIScreen.m
        src/UIColor.m
        src/UIFont.m
        src/UIView.m
        src/UIViewController.m
        src/UIWindow.m
        src/UILabel.m
        src/UITouch.m
        src/UIImage.m
        src/UIImageView.m
        src/UIKitAdditions.m
        src/UIGeometry.m
        src/UIKitConstants.m
        src/UIGestureRecognizer.m
        src/UIAppearance.m
        src/UIKitStubs.m
        src/UIGraphics.m
        src/UIAutoLayout.m
        src/UIKitStringDrawing.m
        src/UITableViewController.m
        src/UIToolbar.m
        src/UISlider.m
        src/UIPickerView.m
        src/UITextView.m
        src/UIBezierPath.m
        src/UIContainerControllers.m
        src/UIActivityViewController.m
        src/UIFontDescriptor.m
        src/UICollectionView.m
        src/UIScrollView.m
        src/UITableView.m
        src/UIControls.m
        src/UINavigationController.m
        src/UITabBarController.m
        src/UIAlertView.m
        src/UIWebView.m
        src/UINib.m
        src/UITraitCollection.m
        src/UIScene.m
        src/UIAlertController.m
        src/UIStackView.m
        src/UIVisualEffectView.m
        src/UIMenu.m
        src/UIFeedbackGenerator.m
        src/UIFontMetrics.m
        src/UIStepper.m
        src/UIViewPropertyAnimator.m
        src/UISearchController.m
        src/UILocalNotification.m
        src/UIDiffableDataSource.m
        src/UIDocumentBrowserViewController.m
        src/UIAssetCatalog.c
        ${LZFSE_DIR}/lzfse_decode.c
        ${LZFSE_DIR}/lzfse_decode_base.c
        ${LZFSE_DIR}/lzfse_fse.c
        ${LZFSE_DIR}/lzvn_decode_base.c
        src/UIAssetCatalogs.m
    RESOURCES
        Info.plist Info.plist
        UIPreferencesBlueCheck.png Artwork/UIPreferencesBlueCheck.png
        UIPreferencesBlueCheck@2x.png Artwork/UIPreferencesBlueCheck@2x.png
        UIPreferencesBlueCheck@3x.png Artwork/UIPreferencesBlueCheck@3x.png
    DEPENDENCIES
        Foundation
        AppKit
        CoreGraphics
        CoreImage
        ImageIO
        QuartzCore
        DarlingBoard
        WebKitLegacy_iOS
        WebCore_iOS
        objc
        system
)
target_include_directories(UIKit PRIVATE ${LZFSE_DIR})
# before framework-include, which has the headers of the Catalyst UIKit
target_include_directories(UIKit BEFORE PRIVATE include src ${CMAKE_SOURCE_DIR}/src/private-frameworks/WebKitLegacy/include)
target_compile_options(UIKit PRIVATE -fobjc-arc)

# iOS's UIKit re-exports UIFoundation, where NSTextStorage, NSLayoutManager,
# NSParagraphStyle and the other text classes live; here they are AppKit's.
reexport(UIKit AppKit ${CMAKE_BINARY_DIR}/src/external/cocotron/AppKit/AppKit)
