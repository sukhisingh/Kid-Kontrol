import SwiftUI

struct PINSetupStepView: View {
    @EnvironmentObject private var model: AppModel
    var onComplete: () -> Void

    @State private var pin = ""
    @State private var confirmation = ""
    @State private var errorMessage: String?

    private var pinIsValid: Bool {
        (4...6).contains(pin.count) && pin.allSatisfy(\.isNumber)
    }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
            Text("Create a Parent PIN")
                .font(.largeTitle.bold())
            Text("This PIN protects parent settings and overrides. It's intentionally separate from the iPad's passcode and Face ID — those may belong to your child.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            VStack(spacing: 12) {
                SecureField("4–6 digit PIN", text: $pin)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                SecureField("Confirm PIN", text: $confirmation)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
            }
            .frame(maxWidth: 280)

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
            Spacer()

            Button {
                savePIN()
            } label: {
                Text("Save PIN")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!pinIsValid || confirmation.isEmpty)
        }
        .padding(32)
        .frame(maxWidth: 520)
    }

    private func savePIN() {
        guard pinIsValid else {
            errorMessage = "The PIN must be 4–6 digits."
            return
        }
        guard pin == confirmation else {
            errorMessage = "The PINs don't match."
            confirmation = ""
            return
        }
        do {
            try model.pinStore.set(pin: pin)
            onComplete()
        } catch {
            errorMessage = "Couldn't save the PIN. Please try again."
        }
    }
}
