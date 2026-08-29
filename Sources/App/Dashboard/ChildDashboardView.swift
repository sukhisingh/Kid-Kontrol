import SwiftUI

/// The child's primary screen — extremely simple by design (spec §3).
struct ChildDashboardView: View {
    @EnvironmentObject private var model: AppModel
    @State private var showParentGate = false

    var body: some View {
        NavigationStack {
            Group {
                switch model.state {
                case .notConfigured:
                    notConfiguredView
                case .locked(let remaining):
                    lockedView(remaining: remaining)
                case .sessionActive(let session):
                    ActiveSessionView(session: session)
                case .dailyLimitReached:
                    AllDoneView()
                case .parentUnlocked(let until):
                    parentUnlockedView(until: until)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showParentGate = true
                    } label: {
                        Label("Parent Settings", systemImage: "person.badge.key")
                    }
                }
            }
            .sheet(isPresented: $showParentGate, onDismiss: { model.refresh() }) {
                ParentGateView()
                    .environmentObject(model)
            }
            .alert("Screen Sessions",
                   isPresented: Binding(
                       get: { model.lastError != nil },
                       set: { if !$0 { model.lastError = nil } }
                   )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(model.lastError ?? "")
            }
        }
        .onAppear { model.refresh() }
    }

    // MARK: - States

    private var notConfiguredView: some View {
        VStack(spacing: 16) {
            Text("Screen Sessions is off")
                .font(.title.bold())
            Text("A parent can turn it on in Parent Settings.")
                .foregroundStyle(.secondary)
        }
    }

    private func lockedView(remaining: Int) -> some View {
        let policy = model.store.policy
        let total = policy?.sessionsPerDay ?? remaining
        let minutes = (policy?.sessionDurationSeconds ?? 0) / 60

        return VStack(spacing: 24) {
            Spacer()
            Text(remaining == 1 ? "1 Session Remaining" : "\(remaining) Sessions Remaining")
                .font(.system(size: 40, weight: .bold, design: .rounded))
            if minutes > 0 {
                Text("\(minutes) minutes each")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            SessionDotsView(total: max(total, remaining), remaining: remaining)
            Spacer()
            Button {
                model.startSession()
            } label: {
                Text(remaining < total ? "Start Next Session" : "Start Session")
                    .font(.title2.bold())
                    .frame(maxWidth: 360)
                    .padding(.vertical, 8)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            Text("Once started, this session cannot be paused.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(32)
    }

    private func parentUnlockedView(until: Date) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.open.fill")
                .font(.system(size: 48))
                .foregroundStyle(.tint)
            Text("Unlocked by a parent")
                .font(.title.bold())
            Text("Everything is available until \(until.formatted(date: .abbreviated, time: .shortened)).")
                .foregroundStyle(.secondary)
        }
    }
}
