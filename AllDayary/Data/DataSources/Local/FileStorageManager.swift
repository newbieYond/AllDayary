import Foundation
import UIKit

/// 파일 저장소 관리자
/// 로컬 파일 시스템에 사진을 저장/로드/삭제
final class FileStorageManager: PhotoStorageProtocol, @unchecked Sendable {
    private let fileManager = FileManager.default
    private let photosDirectory: URL

    init() {
        let documentsPath = fileManager.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
        self.photosDirectory = documentsPath.appendingPathComponent("Photos")
        createPhotosDirectoryIfNeeded()
    }

    // MARK: - Directory Management

    /// 사진 디렉토리 생성 (없는 경우)
    private func createPhotosDirectoryIfNeeded() {
        if !fileManager.fileExists(atPath: photosDirectory.path) {
            try? fileManager.createDirectory(
                at: photosDirectory,
                withIntermediateDirectories: true,
                attributes: nil
            )
        }
    }

    // MARK: - PhotoStorageProtocol Implementation

    /// 사진 저장
    func savePhoto(_ data: Data) async throws -> String {
        guard !data.isEmpty else {
            throw FileStorageError.invalidData
        }

        // 이미지 압축 (메모리 최적화)
        let compressedData = try compressImage(data)

        // 고유한 파일명 생성
        let fileName = "\(UUID().uuidString).jpg"
        let fileURL = photosDirectory.appendingPathComponent(fileName)

        // 파일 저장
        try compressedData.write(to: fileURL, options: .atomic)

        return fileName
    }

    /// 사진 로드
    func loadPhoto(_ fileName: String) async throws -> Data {
        let fileURL = photosDirectory.appendingPathComponent(fileName)

        guard fileManager.fileExists(atPath: fileURL.path) else {
            throw FileStorageError.fileNotFound
        }

        return try Data(contentsOf: fileURL)
    }

    /// 사진 로드 (동기 - Swift 6)
    func loadPhotoSync(_ fileName: String) throws -> Data {
        let fileURL = photosDirectory.appendingPathComponent(fileName)

        guard fileManager.fileExists(atPath: fileURL.path) else {
            throw FileStorageError.fileNotFound
        }

        return try Data(contentsOf: fileURL)
    }

    /// 사진 삭제
    func deletePhoto(_ fileName: String) async throws {
        let fileURL = photosDirectory.appendingPathComponent(fileName)

        guard fileManager.fileExists(atPath: fileURL.path) else {
            // 파일이 없어도 오류 없이 성공 처리 (이미 삭제된 상태)
            return
        }

        try fileManager.removeItem(at: fileURL)
    }

    /// 여러 사진 삭제
    func deletePhotos(_ fileNames: [String]) async throws {
        for fileName in fileNames {
            try await deletePhoto(fileName)
        }
    }

    /// 사진 파일 존재 여부 확인
    func photoExists(_ fileName: String) -> Bool {
        let fileURL = photosDirectory.appendingPathComponent(fileName)
        return fileManager.fileExists(atPath: fileURL.path)
    }

    /// 저장된 모든 사진의 총 크기 계산
    func getTotalPhotoSize() throws -> Int64 {
        guard let enumerator = fileManager.enumerator(
            at: photosDirectory,
            includingPropertiesForKeys: [.fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else {
            return 0
        }

        var totalSize: Int64 = 0

        for case let fileURL as URL in enumerator {
            guard let resourceValues = try? fileURL.resourceValues(forKeys: [.fileSizeKey]),
                  let fileSize = resourceValues.fileSize else {
                continue
            }
            totalSize += Int64(fileSize)
        }

        return totalSize
    }

    // MARK: - Image Compression

    /// 이미지 압축
    /// - Parameter data: 원본 이미지 데이터
    /// - Returns: 압축된 이미지 데이터
    private func compressImage(_ data: Data) throws -> Data {
        guard let image = UIImage(data: data) else {
            throw FileStorageError.invalidImageData
        }

        // 최대 크기 설정 (긴 쪽 기준 2048px)
        let maxDimension: CGFloat = 2048
        let resizedImage = resizeImage(image, maxDimension: maxDimension)

        // JPEG 압축 (품질 0.8)
        guard let compressedData = resizedImage.jpegData(compressionQuality: 0.8) else {
            throw FileStorageError.compressionFailed
        }

        return compressedData
    }

    /// 이미지 리사이징
    private func resizeImage(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let aspectRatio = size.width / size.height

        var newSize: CGSize
        if size.width > size.height {
            newSize = CGSize(width: min(maxDimension, size.width), height: min(maxDimension, size.width) / aspectRatio)
        } else {
            newSize = CGSize(width: min(maxDimension, size.height) * aspectRatio, height: min(maxDimension, size.height))
        }

        // 이미 충분히 작은 경우 원본 반환
        if newSize.width >= size.width && newSize.height >= size.height {
            return image
        }

        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    // MARK: - Cleanup

    /// 고아 파일 정리 (데이터베이스에 없는 파일)
    func cleanupOrphanFiles(validFileNames: Set<String>) throws {
        guard let enumerator = fileManager.enumerator(
            at: photosDirectory,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else {
            return
        }

        for case let fileURL as URL in enumerator {
            let fileName = fileURL.lastPathComponent

            // 유효한 파일명이 아니면 삭제
            if !validFileNames.contains(fileName) {
                try? fileManager.removeItem(at: fileURL)
            }
        }
    }

    /// 모든 사진 파일 삭제 (주의: 복구 불가능)
    func deleteAllPhotos() async throws {
        guard fileManager.fileExists(atPath: photosDirectory.path) else {
            return
        }

        try fileManager.removeItem(at: photosDirectory)
        createPhotosDirectoryIfNeeded()
    }
}

// MARK: - Error

enum FileStorageError: Error, LocalizedError {
    case invalidData
    case invalidImageData
    case fileNotFound
    case saveFailed
    case deleteFailed
    case compressionFailed
    case directoryCreationFailed

    var errorDescription: String? {
        switch self {
        case .invalidData:
            return "유효하지 않은 데이터입니다."
        case .invalidImageData:
            return "유효하지 않은 이미지 데이터입니다."
        case .fileNotFound:
            return "파일을 찾을 수 없습니다."
        case .saveFailed:
            return "파일 저장에 실패했습니다."
        case .deleteFailed:
            return "파일 삭제에 실패했습니다."
        case .compressionFailed:
            return "이미지 압축에 실패했습니다."
        case .directoryCreationFailed:
            return "디렉토리 생성에 실패했습니다."
        }
    }
}
