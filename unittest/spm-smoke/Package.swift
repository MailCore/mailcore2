// swift-tools-version:5.3
import PackageDescription

let package = Package(
    name: "MailCoreSourceSmoke",
    platforms: [.macOS(.v10_13)],
    products: [.executable(name: "mailcore-source-smoke", targets: ["MailCoreSourceSmoke"])],
    dependencies: [.package(name: "MailCore2", path: "../..")],
    targets: [
        .target(
            name: "MailCoreSourceSmoke",
            dependencies: [.product(name: "MailCore2", package: "MailCore2")]
        ),
    ]
)
