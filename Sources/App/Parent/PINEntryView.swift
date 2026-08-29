import SwiftUI

/// Gate for parent mode: verify the PIN, with in-memory exponential backoff
/// after repeated failures.
struct ParentGateView: View {
    @EnvironmentObject private var model: AppModel
    @State private var unlocked = false

    var body: some View {
        if unlocked {
            NavigationStack {
                ParentModeView()
            }
        } else {
            PINEntryView { unlocked = true }
        }
    }
}

struct PINEntryView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    var onSuccess: () -> Void

    @State private var pin = ""
    @State private var failedAttempts = 0
    @State private var lockedOutUntil: Date?
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "lock.fill")
                .font(.system(size: 44))
                .foregroundStyle(.tint)
            Text("Parent Settings")
                .font(.title.bold())
            Text("Enter the parent PIN")
                .foregroundStyle(.secondary)

            SecureField("PIN", text: $pin)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 200)
                .onSubmit(verify)

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            Button {
                verify()
            } label: {
                Text("Unlock")
                    .frame(maxWidth: 200)
            }
            .buttonStyle(.borderedProminent)
            .disabled(pin.isEmpty || isLockedOut)

            Spacer()
            Button("Cancel") { dismiss() }
                .padding(.bottom)
        }
        .padding(32)
    }

    private var isLockedOut: Bool {
        if let until = lockedOutUntil, Date() < until { return true }
        return false
    }

    private func verify() {
        if let until = lockedOutUntil, Date() < until {
            let seconds = max(1, Int(until.timeIntervalSinceNow.rounded()))
            errorMessage = "Too many attempts. Try again in \(seconds)s."
            return
        }
        if model.pinStore.verify(pin: pin) {
            onSuccess()
        } else {
            failedAttempts += 1
            pin = ""
            if failedAttempts >= 3 {
                // 2s, 4s, 8s, ... capped at 60s.
                let delay = min(60.0, pow(2.0, Double(failedAttempts - 2)))
                lockedOutUntil = Date().addingTimeInterval(delay)
                errorMessage = "Too many attempts. Try again in \(Int(delay))s."
            } else {
                errorMessage = "Wrong PIN."
            }
        }
    }
}
