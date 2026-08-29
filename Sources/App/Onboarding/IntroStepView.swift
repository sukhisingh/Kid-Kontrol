import SwiftUI

struct IntroStepView: View {
    var onContinue: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "circle.grid.3x3.fill")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
            Text("A healthier way to manage screen time")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            Text("Instead of counting hours, Screen Sessions gives your child a limited number of intentional screen sessions. They decide when to use each one — and every session has a clear, automatic ending.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Spacer()
            Button {
                onContinue()
            } label: {
                Text("Get Started")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(32)
        .frame(maxWidth: 520)
    }
}
