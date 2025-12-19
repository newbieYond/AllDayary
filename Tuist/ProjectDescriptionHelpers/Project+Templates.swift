import ProjectDescription

extension Project {
    public static func app(
        name: String,
        platform: Platform,
        dependencies: [TargetDependency] = []
    ) -> Project {
        let targets = makeAppTargets(
            name: name,
            platform: platform,
            dependencies: dependencies
        )

        return Project(
            name: name,
            organizationName: "AllDayary",
            targets: targets
        )
    }

    private static func makeAppTargets(
        name: String,
        platform: Platform,
        dependencies: [TargetDependency]
    ) -> [Target] {
        let infoPlist: [String: Plist.Value] = [
            "CFBundleShortVersionString": "1.0",
            "CFBundleVersion": "1",
            "UIMainStoryboardFile": "",
            "UILaunchStoryboardName": "LaunchScreen",
            "NSPhotoLibraryUsageDescription": "일기에 첨부할 사진을 선택하기 위해 사진 라이브러리 접근 권한이 필요합니다.",
            "NSPhotoLibraryAddUsageDescription": "사진을 저장하기 위해 사진 라이브러리 접근 권한이 필요합니다."
        ]

        let mainTarget = Target.target(
            name: name,
            destinations: [.iPhone],
            product: .app,
            bundleId: "com.alldayary.\(name)",
            infoPlist: .extendingDefault(with: infoPlist),
            sources: ["\(name)/**"],
            resources: ["\(name)/Resources/**"],
            dependencies: dependencies,
            settings: .settings(
                base: [
                    "SWIFT_VERSION": "6.0",
                    "SWIFT_STRICT_CONCURRENCY": "complete",
                    "SWIFT_INFER_SENDABLE_FROM_CAPTURES": "YES"
                ]
            )
        )

        let testTarget = Target.target(
            name: "\(name)Tests",
            destinations: [.iPhone],
            product: .unitTests,
            bundleId: "com.alldayary.\(name)Tests",
            infoPlist: .default,
            sources: ["\(name)Tests/**"],
            dependencies: [
                .target(name: name)
            ]
        )

        return [mainTarget, testTarget]
    }
}
