import FamilyControls
import SwiftUI

/// Apple's privacy-preserving picker: the selection is opaque tokens — the
/// app never learns raw app identities (spec §6, §24).
struct AppSelectionStepView: View {
    @Binding var selection: FamilyActivitySelection
    var onContinue: () -> Void

    private var hasSelection: Bool {
        !selection.applicationTokens.isEmpty
            || !selection.categoryTokens.isEmpty
            || !selection.webDomainTokens.isEmpty
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Choose Controlled Apps")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            Text("Pick the apps, categories, and websites that only work during a session. Everything else stays available all the time.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            FamilyActivityPicker(selection: $selection)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            Button {
                onContinue()
            } label: {
                Text("Continue")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!hasSelection)
        }
        .padding(24)
    }
}
