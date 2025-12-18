import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.app(
    name: "AllDayary",
    platform: .iOS,
    dependencies: [
        .external(name: "ComposableArchitecture")
    ]
)
