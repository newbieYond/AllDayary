import SwiftUI

extension View {
    /// 조건부로 뷰 수정자 적용
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }

    /// 조건부로 뷰 숨김
    @ViewBuilder
    func hidden(_ hidden: Bool) -> some View {
        if hidden {
            self.hidden()
        } else {
            self
        }
    }

    /// 키보드 숨김
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    /// 키보드 숨김 제스처 추가
    func dismissKeyboardOnTap() -> some View {
        self.onTapGesture {
            hideKeyboard()
        }
    }

    /// 안전 영역 무시 (선택적 엣지)
    func ignoresSafeAreaEdges(_ edges: Edge.Set = .all) -> some View {
        self.ignoresSafeArea(edges: edges)
    }
}

// MARK: - Alert Helpers

extension View {
    /// 에러 Alert 표시
    func errorAlert(error: Binding<(any Error)?>, onDismiss: (() -> Void)? = nil) -> some View {
        let isPresented = Binding(
            get: { error.wrappedValue != nil },
            set: { if !$0 { error.wrappedValue = nil } }
        )

        return alert("오류", isPresented: isPresented, presenting: error.wrappedValue) { _ in
            Button("확인") {
                onDismiss?()
            }
        } message: { error in
            Text(error.localizedDescription)
        }
    }

    /// 확인 Alert 표시
    func confirmationAlert(
        title: String,
        message: String,
        isPresented: Binding<Bool>,
        confirmTitle: String = "확인",
        cancelTitle: String = "취소",
        onConfirm: @escaping () -> Void
    ) -> some View {
        alert(title, isPresented: isPresented) {
            Button(cancelTitle, role: .cancel) { }
            Button(confirmTitle, role: .destructive, action: onConfirm)
        } message: {
            Text(message)
        }
    }
}

// MARK: - Loading Overlay

extension View {
    /// 로딩 오버레이 표시
    func loadingOverlay(isLoading: Bool, message: String? = nil) -> some View {
        self.overlay {
            if isLoading {
                LoadingView(message: message)
            }
        }
    }
}
