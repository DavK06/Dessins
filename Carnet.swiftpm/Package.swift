// swift-tools-version: 5.9

import PackageDescription
import AppleProductTypes

let package = Package(
    name: "Carnet",
    platforms: [
        .iOS("17.5")
    ],
    products: [
        .iOSApplication(
            name: "Carnet",
            targets: ["AppModule"],
            bundleIdentifier: "fr.famille.carnet",
            displayVersion: "0.7.1",
            bundleVersion: "12",
            supportedDeviceFamilies: [
                .pad
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeRight,
                .landscapeLeft,
                .portraitUpsideDown(.when(deviceFamilies: [.pad]))
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "AppModule",
            path: "."
        )
    ]
)
