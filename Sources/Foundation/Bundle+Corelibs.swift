// This source file is part of the Swift.org open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//

// Bundle is implemented in swift-foundation (FoundationInternationalization). This file has only the members whose types are defined in this module.

@_spi(SwiftCorelibsFoundation) import FoundationInternationalization
@_implementationOnly import CoreFoundation

extension Bundle {
    /// The CPU types that the executable is built for, as `NSBundleExecutableArchitecture` values. `nil` if there is no executable, or its format is not recognized.
    public var executableArchitectures: [NSNumber]? {
        _executableArchitectures?.map { NSNumber(value: $0) }
    }
}

/// Called by CoreFoundation (CFPreferences names the current application's file with it). Returns the identifier retained, or nil if the main bundle has none.
internal func _CFSwiftBundleCopyMainBundleIdentifier() -> Unmanaged<CFString>? {
    guard let identifier = Bundle.main.bundleIdentifier, !identifier.isEmpty else {
        return nil
    }
    return Unmanaged.passRetained(identifier._cfObject)
}
