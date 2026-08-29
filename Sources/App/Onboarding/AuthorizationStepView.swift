import FamilyControls
import SwiftUI

/// Requests Family Controls authorization. The recommended path is `.child`
/// on the child's device (approved by a parent in the same Family Sharing
/// group) — it carries Apple's anti-circumvention protections. A DEBUG-only
/// `.individual` fallback lets a developer test on their own device.
struct AuthorizationStepView: View {
    var onAuthorized: () -> Void

    @State private var isRequesting = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "person.2.badge.key.fill")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
            Text("Connect Parent Controls")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            Text("Screen Sessions uses Apple's built-in Screen Time controls. Set this up on your child's iPad: their Apple ID should be part of your Family Sharing group, and a parent or guardian approves the request.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Spacer()

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }

            Button {
                authorize(.child)
            } label: {
                Text("Authorize")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(isRequesting)

            #if DEBUG
            Button("Developer: authorize this device only (.individual)") {
                authorize(.individual)
            }
            .font(.footnote)
            .disabled(isRequesting)
            #endif
        }
        .padding(32)
        .frame(maxWidth: 520)
    }

    private func authorize(_ member: FamilyControlsMember) {
        isRequesting = true
        errorMessage = nil
        Task {
            do {
                try await AuthorizationCenter.shared.requestAuthorization(for: member)
                onAuthorized()
            } catch {
                errorMessage = "Authorization didn't complete: \(error.localizedDescription)"
            }
            isRequesting = false
        }
    }
}
