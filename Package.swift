// swift-tools-version: 5.7
import PackageDescription

let version = "5.2.2"
let frameworks = [
    "iZettleSDK": "1a5670be015b93ca40100ba1164bf2e97ed136171f0dc51e91187060051b62a7",
    "ZettleCore": "d0d015311b920905e8e2be4dd0a37563d976aa4ffe8b53787712204cd412bde1",
    "iZettlePayments": "f97c990071f6c9e7d00fa0fee9d78e4dffb696278105fb8690cc7cfc7cfd9b32",
    "PPRiskMagnes": "b69f84b6ad9c0a5208be76c226853ddfe44eb64e0e5f902ed31a5e83c7f65a59"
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
