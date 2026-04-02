
import SwiftUI

// MARK: - Conditional modifier
extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

// MARK: - Card style modifier
struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

extension View {
    func cardStyle() -> some View {
        modifier(CardStyle())
    }
}

// MARK: - Haptic feedback
extension View {
    func hapticOnTap(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) -> some View {
        self.onTapGesture {
            UIImpactFeedbackGenerator(style: style).impactOccurred()
        }
    }
}

// MARK: - Hide keyboard
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Toast/Alert modifiers for ViewModels
struct SuccessAlertModifier: ViewModifier {
    @Binding var isPresented: Bool
    let message: String?

    func body(content: Content) -> some View {
        content.alert("Success", isPresented: $isPresented) {
            Button("OK") {}
        } message: {
            Text(message ?? "Operation completed successfully.")
        }
    }
}

struct ErrorAlertModifier: ViewModifier {
    @Binding var isPresented: Bool
    let message: String?

    func body(content: Content) -> some View {
        content.alert("Error", isPresented: $isPresented) {
            Button("OK") {}
        } message: {
            Text(message ?? "An error occurred.")
        }
    }
}

extension View {
    func successAlert(isPresented: Binding<Bool>, message: String?) -> some View {
        modifier(SuccessAlertModifier(isPresented: isPresented, message: message))
    }

    func errorAlert(isPresented: Binding<Bool>, message: String?) -> some View {
        modifier(ErrorAlertModifier(isPresented: isPresented, message: message))
    }
}
