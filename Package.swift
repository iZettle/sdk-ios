// swift-tools-version: 5.7
import PackageDescription

let version = "5.2.1"
let frameworks = [
    "iZettleSDK": "0eb3c9fc75822035f8f486fa0f4a5a8226d6baf5bf7fcee8565f414dded5cf91",
    "ZettleCore": "5ec50dd3870fa20f447eaaf2a020f2619e918fb55950c486a205d98b065667b7",
    "iZettlePayments": "40b89d0c510afe5cc454416432a6b10deab92f62dca729bda2183cd4e0dcb8bc",
    "PPRiskMagnes": "670f1f2e4f90cbe15d77d87de68124be239483c85d4e3ed6d3535b233a96b433"
]

let package = Package(
    name: "sdk-ios",
    platforms: [
        .iOS(.v12)
    ],
    products: [
        .library(
            name: "sdk-ios",
            targets: frameworks.map({ (name: String, checksum: String) in name }))
    ],
    dependencies: [],
    targets: frameworks.map({ (name: String, checksum: String) in Target.binaryTarget(
        name: name,
        url: "https://github.com/iZettle/sdk-ios/releases/download/\(version)/\(name).xcframework.zip",
        checksum: checksum) })
)
