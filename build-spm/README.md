# Swift Package Manager source build

The `MailCore2` product compiles the C++, Objective-C++, and C sources in this
repository. Its native dependencies are separate source targets in the same
package: libetpan, ctemplate, tidy, and json-c. No MailCore XCFramework is
downloaded. libxml2, zlib, iconv, libresolv, and Apple frameworks come from the SDK.

The package supports iOS 12 and macOS 10.13 or newer and requires Xcode with
Swift tools 5.3 or newer. Build Apple targets on macOS; the existing CMake build
remains the build path for Linux.

## Building a manual checkout

Initialize the pinned dependency sources:

```sh
git submodule update --init deps/ctemplate deps/tidy-html5 deps/libetpan
git -C deps/libetpan submodule update --init dependencies/submodules/json-c
swift build
```

Run the deterministic Swift consumer check on macOS to verify module imports,
linking, protocol construction, and local MIME parsing/rendering:

```sh
swift run --package-path unittest/spm-smoke mailcore-source-smoke
```

Add the package's `MailCore2` library product to an Xcode app and use
`import MailCore2` in Swift. Xcode/SwiftPM fetch dependency submodules when
resolving a Git package; consumers do not run the header preparation scripts.

MailCore's Objective-C sources use manual reference counting. SwiftPM requires
the `-fno-objc-arc` compiler flag for this, which its manifest API classifies as
an unsafe build setting. Use a local package or a Git branch/revision dependency;
SwiftPM restricts unsafe build settings in version-based package dependencies.

libetpan uses its Apple source configuration: CFNetwork for mail TLS,
NSURLSession for HTTP, CoreFoundation for character conversion, and Apple
S/MIME on macOS. Optional Cyrus SASL, OpenSSL/GnuTLS, LMDB, and RNP backends are
not enabled in this package. Gmail, JMAP, ActiveSync, and feed sources are included.

## Updating public headers

`src/cmake/public-headers.cmake` is the canonical MailCore public-header list.
After adding or removing a public header there, run from the repository root:

```sh
python3 build-spm/update-public-headers.py
```

Commit the generated `build-spm/include/MailCore/*.h` forwarding headers with
the source changes. The script works from any working directory, validates all
source paths and filename collisions before writing, and removes stale generated
headers. It preserves original source locations and `<MailCore/...>` imports.

The static `build-spm/include/module.modulemap` exposes `MCObjC.h` to Swift as
the `MailCore2` module. The C++ headers remain available to native code without
being imported as Swift API. The module map does not need regeneration when an
individual public header changes.

After updating dependency revisions, regenerate their exported/configured
headers as needed:

```sh
python3 build-spm/prepare-dependencies.py
```

ctemplate's configured Apple headers come from its checked-in
`build-mac/configure-result.tar.gz`; json-c uses the Apple configuration in
`build-spm/json-c/config/config.h`. libetpan uses its own checked-in
`build-spm` configuration and public headers. Review the source lists in
`Package.swift` and configurations whenever updating a dependency.

Both exporters support a read-only CI check:

```sh
python3 build-spm/update-public-headers.py --check
python3 build-spm/prepare-dependencies.py --check
```
