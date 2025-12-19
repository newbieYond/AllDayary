import Foundation

/// 사진 저장소 프로토콜
/// 로컬 파일 시스템 또는 클라우드 스토리지에 사진을 저장/로드하는 역할
protocol PhotoStorageProtocol: Sendable {
    /// 사진 저장
    /// - Parameter data: 저장할 이미지 데이터
    /// - Returns: 저장된 파일명 (고유 식별자)
    func savePhoto(_ data: Data) async throws -> String

    /// 사진 로드 (비동기)
    /// - Parameter fileName: 로드할 파일명
    /// - Returns: 이미지 데이터
    func loadPhoto(_ fileName: String) async throws -> Data

    /// 사진 로드 (동기 - Swift 6)
    /// - Parameter fileName: 로드할 파일명
    /// - Returns: 이미지 데이터
    func loadPhotoSync(_ fileName: String) throws -> Data

    /// 사진 삭제
    /// - Parameter fileName: 삭제할 파일명
    func deletePhoto(_ fileName: String) async throws

    /// 여러 사진 삭제
    /// - Parameter fileNames: 삭제할 파일명 목록
    func deletePhotos(_ fileNames: [String]) async throws

    /// 사진 파일 존재 여부 확인
    /// - Parameter fileName: 확인할 파일명
    /// - Returns: 파일 존재 여부
    func photoExists(_ fileName: String) -> Bool

    /// 저장된 모든 사진의 총 크기 계산
    /// - Returns: 총 크기 (bytes)
    func getTotalPhotoSize() throws -> Int64
}
