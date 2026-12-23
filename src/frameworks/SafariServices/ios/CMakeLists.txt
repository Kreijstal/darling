project(SafariServices_iOS)

set(DYLIB_COMPAT_VERSION "1.0.0")
set(DYLIB_CURRENT_VERSION "1.0.0")

# UIKit exists only for 64-bit processes, so no 32-bit slice is built.
set(DARLING_LIB_64BIT_ONLY TRUE)

# iOS's SafariServices: UIKit's view controllers, so it installs beside UIKit in iOSSupport.
# The macOS framework is the one in the parent directory.
add_framework(SafariServices
    IOSSUPPORT
    CURRENT_VERSION
    TARGET_NAME SafariServices_iOS
    VERSION A

    SOURCES
        src/SafariServices.m

    DEPENDENCIES
        system
        objc
        Foundation
        UIKit
        AppKit # UIKit re-exports it
)
target_include_directories(SafariServices_iOS BEFORE PRIVATE include
    ${CMAKE_SOURCE_DIR}/src/frameworks/UIKit/ios/include)
