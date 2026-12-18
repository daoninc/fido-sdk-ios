
// swift-tools-version:5.4
import PackageDescription

let package = Package(
    name: "DaonFIDO",
    products: [
        .library(
            name: "DaonFIDOSDK",
            targets: [
                "DaonFIDOSDK",
                "DaonDeviceSignals",
            ]
        ),
        .library(
            name: "DaonService",
            targets: [
                "DaonService"
            ]
        ),
        .library(
            name: "DaonAuthenticatorFace",
            targets: [
                "DaonAuthenticatorFace",
                "DaonFaceSDK",
                "DaonFaceQuality"
            ]
        ),
        .library(
            name: "DaonAuthenticatorFaceIFP",
            targets: [
                "DaonAuthenticatorFaceIFP",
                "DaonFaceCapture",
                "DaonFaceSDK",
                "DaonFaceQuality",
                "IDLiveFaceCamera",
                "IDLiveFaceIAD"
            ]
        ),
        .library(
            name: "DaonAuthenticatorVoice",
            targets: [
                "DaonAuthenticatorVoice"
            ]
        ),
        .library(
            name: "DaonAuthenticatorPasscode",
            targets: [
                "DaonAuthenticatorPasscode"
            ]
        ),
        .library(
            name: "DaonFaceLivenessBlink",
            targets: [
                "DaonFaceLivenessBlink",
                "DaonFaceSDK"
            ]
        ),
        .library(
            name: "DaonFaceMaskDetector",
            targets: [
                "DaonFaceMaskDetector",
                "DaonFaceSDK"
            ]
        ),
        .library(
            name: "DaonFaceMatcher",
            targets: [
                "DaonFaceMatcher",
                "DaonFaceDetector",
                "DaonFaceSDK"
            ]
        ),
        .library(
            name: "DaonFacePassiveLiveness",
            targets: [
                "DaonFacePassiveLiveness",
                "DaonFaceMatcher",
                "DaonFaceDetector",
                "DaonFaceQuality",
                "DaonFaceSDK"
            ]
        ),
    ],
    targets: [
         .binaryTarget(
            name: "DaonAuthenticatorFace",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonAuthenticatorFace.xcframework.zip",
            checksum: "f9c31d5531ecb3dd20d6e686f018be20526083a8a7c398efe87dc3b9f77ba411"
         ),
         .binaryTarget(
            name: "DaonAuthenticatorFaceIFP",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonAuthenticatorFaceIFP.xcframework.zip",
            checksum: "b787f63035dfe972107bcc94cd572186e75985fcf22be6024f365ec4eba8a8ac"
         ),
         .binaryTarget(
            name: "DaonAuthenticatorFaceV3Support",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonAuthenticatorFaceV3Support.xcframework.zip",
            checksum: "20334ed87feffa9f556455f8d549c099061c12cd13593a64021fefc0e6fa56c3"
         ),
         .binaryTarget(
            name: "DaonAuthenticatorPasscode",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonAuthenticatorPasscode.xcframework.zip",
            checksum: "5135bcb17356fe34a7fece84b5579013f617df6b26cec2f227d3217d1af2d44f"
         ),
         .binaryTarget(
            name: "DaonAuthenticatorVoice",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonAuthenticatorVoice.xcframework.zip",
            checksum: "7ee8809fcad900494caf28e2cb3084a9463f6a9ece40b217bf168e385ee49dbf"
         ),
         .binaryTarget(
            name: "DaonDeviceSignals",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonDeviceSignals.xcframework.zip",
            checksum: "74706fdc55ebc68af706dec18f0aee6fc271f6429e322e9d1291473d0cbe446d"
         ),
         .binaryTarget(
            name: "DaonFaceCapture",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonFaceCapture.xcframework.zip",
            checksum: "b17eb39c523c56e69dcd7dd6090a8a253764096f3816f5e0e45ea1a49cab0edb"
         ),
         .binaryTarget(
            name: "DaonFaceDetector",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonFaceDetector.xcframework.zip",
            checksum: "5d874688b79ee1bbf6f6d4cd3ba14251073070b571f273e5f38c87a7c8776cbd"
         ),
         .binaryTarget(
            name: "DaonFaceLivenessBlink",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonFaceLivenessBlink.xcframework.zip",
            checksum: "4063d702869d642279d9f4c2faab3af19db4d34441ed08c7a8a6a92f5930eb41"
         ),
         .binaryTarget(
            name: "DaonFaceMaskDetector",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonFaceMaskDetector.xcframework.zip",
            checksum: "1540980de8f9ad1311b671a60c48c8dfb13f34c22958dca458aa870f5d176b35"
         ),
         .binaryTarget(
            name: "DaonFaceMatcher",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonFaceMatcher.xcframework.zip",
            checksum: "53349e33c4cb21482923943137953d6487153a1397cdf9a69bab81ba19753985"
         ),
         .binaryTarget(
            name: "DaonFacePassiveLiveness",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonFacePassiveLiveness.xcframework.zip",
            checksum: "6786da6a72c702233e46a744e9e0d1f3fc27cf86c39f60352f9b1f12a65d7daf"
         ),
         .binaryTarget(
            name: "DaonFaceQuality",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonFaceQuality.xcframework.zip",
            checksum: "fc876f66ea3b4048c2358527b3343666cf2dde60f44ef45cbeeb39d6e801eb2d"
         ),
         .binaryTarget(
            name: "DaonFaceSDK",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonFaceSDK.xcframework.zip",
            checksum: "80fe39f863f0de37065792fdf8df2f8e4986ac258b6c97ae1e3790dc38bf92e1"
         ),
         .binaryTarget(
            name: "DaonFIDOSDK",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonFIDOSDK.xcframework.zip",
            checksum: "5b02d795e633b3907e82d2066dadbc0bb84362166d005977434417aaf63929b8"
         ),
         .binaryTarget(
            name: "DaonService",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/DaonService.xcframework.zip",
            checksum: "d0b3e61be100d68e162f081ce8db18a9b42cf9e6b27de06cc01b3a0f0e54d365"
         ),
         .binaryTarget(
            name: "IDLiveFaceCamera",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/IDLiveFaceCamera.xcframework.zip",
            checksum: "4638b23e8722e771b1b1e20b202672a23ee1788b9627338824df2c47448990b9"
         ),
         .binaryTarget(
            name: "IDLiveFaceIAD",
            url: "https://github.com/daoninc/fido-sdk-ios/releases/download/4.11.37/IDLiveFaceIAD.xcframework.zip",
            checksum: "849f7037ef8d0f0b5733f98c1f6fd4958ed6e4e970c38d03e47f608fa6e2e5a1"
         ),
    ]
)
