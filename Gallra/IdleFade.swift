import SwiftUI

/// Sets `visible` while the mouse moves over the view, and clears it after 1 s of stillness.
private struct IdleFade: ViewModifier {
    @Binding var visible: Bool
    @State private var hideTask: Task<Void, Never>?

    func body(content: Content) -> some View {
        content
            .onAppear { show() }
            .onContinuousHover { phase in
                if case .active = phase { show() }
            }
            .onDisappear { hideTask?.cancel() }
    }

    private func show() {
        if !visible { visible = true }
        hideTask?.cancel()
        hideTask = Task {
            try? await Task.sleep(for: .seconds(1))
            if !Task.isCancelled { visible = false }
        }
    }
}

extension View {
    /// For file names and other labels that should only show while the mouse is in use.
    func visibleWhileMouseMoves(_ visible: Binding<Bool>) -> some View {
        modifier(IdleFade(visible: visible))
    }
}
