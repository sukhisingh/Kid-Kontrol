import SwiftUI

struct AllDoneView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        let total = (model.store.policy?.sessionsPerDay ?? 0) + model.store.usage.bonusSessions

        VStack(spacing: 24) {
            Spacer()
            Text("All Done for Today")
                .font(.system(size: 40, weight: .bold, design: .rounded))
            Text("Your sessions reset tomorrow.")
                .font(.title3)
                .foregroundStyle(.secondary)
            SessionDotsView(total: max(total, 1), remaining: 0)
            Spacer()
        }
        .padding(32)
    }
}
