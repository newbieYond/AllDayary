import UIKit

/// Xcode Preview에서 사용하는 일기 샘플 데이터입니다.
enum PreviewDiaryData {
    static let diary = Diary(
        date: DateComponents(calendar: .current, year: 2026, month: 7, day: 13).date ?? .now,
        content: "오늘은 천천히 걸으며 마음이 가벼워졌다. 좋아하는 풍경을 오래 바라보고, 작은 순간들을 사진으로 남겼다.",
        photos: [
            Photo(
                imageData: makeImageData(topColor: .systemTeal, bottomColor: .systemIndigo),
                caption: "햇살이 머문 산책길",
                order: 0
            ),
            Photo(
                imageData: makeImageData(topColor: .systemOrange, bottomColor: .systemPink),
                caption: "여름의 색",
                order: 1
            )
        ]
    )

    static let diaries = [
        diary,
        Diary(
            date: DateComponents(calendar: .current, year: 2026, month: 7, day: 12).date ?? .now,
            content: "비가 잠시 그친 오후, 따뜻한 커피를 마셨다.",
            photos: [
                Photo(
                    imageData: makeImageData(topColor: .systemMint, bottomColor: .systemBlue),
                    caption: "창가의 오후",
                    order: 0
                )
            ]
        )
    ]

    private static func makeImageData(topColor: UIColor, bottomColor: UIColor) -> Data? {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 1_200, height: 800))
        let image = renderer.image { context in
            let colors = [topColor.cgColor, bottomColor.cgColor] as CFArray
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            guard let gradient = CGGradient(
                colorsSpace: colorSpace,
                colors: colors,
                locations: [0, 1]
            ) else {
                return
            }
            context.cgContext.drawLinearGradient(
                gradient,
                start: .zero,
                end: CGPoint(x: 1_200, y: 800),
                options: []
            )
        }
        return image.jpegData(compressionQuality: 0.8)
    }
}
