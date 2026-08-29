import SwiftUI

/// Countdown derived every tick from the session's absolute end date —
/// deliberately not a decrementing stored value (spec §11): it survives
/// backgrounding, suspension, and relaunch with zero drift.
struct ActiveSessionView: View {
    @EnvironmentObject private var model: AppModel
    let session: ActiveSession

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = session.endDate.timeIntervalSince(context.date)
            if remaining <= 0 {
                // Expired while on screen: hand control back to the engine.
                sessionCompleteView
                    .onAppear { model.refresh() }
            } else {
                countdownView(remaining: remaining)
            }
        }
    }

    private func countdownView(remaining: TimeInterval) -> some View {
        let policy = model.store.policy
        let total = policy?.sessionsPerDay ?? 0
        let usage = model.store.usage
        let allowed = total + usage.bonusSessions
        let remainingAfterThis = max(0, allowed - usage.sessionsConsumed)

        return VStack(spacing: 24) {
            Spacer()
            Text("Session Active")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text(formatted(remaining))
                .font(.system(size: 88, weight: .bold, design: .rounded))
                .monospacedDigit()
            Text("remaining")
                .font(.title3)
                .foregroundStyle(.secondary)
            SessionDotsView(total: max(allowed, 1), remaining: remainingAfterThis)
            Text(remainingAfterThis == 1
                 ? "1 session remaining after this one"
                 : "\(remainingAfterThis) sessions remaining after this one")
                .font(.callout)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(32)
    }

    private var sessionCompleteView: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
            Text("Session Complete")
                .font(.largeTitle.bold())
        }
    }

    private func formatted(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval.rounded()))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
