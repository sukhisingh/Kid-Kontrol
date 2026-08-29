import ManagedSettings
import ManagedSettingsUI
import UIKit

/// What the child sees when opening a shielded app. Calm, not punitive.
/// Keep this tiny: shield extensions run under tight memory limits.
class ShieldConfigurationExtension: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        makeConfiguration()
    }

    override func configuration(shielding application: Application,
                                in category: ActivityCategory) -> ShieldConfiguration {
        makeConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        makeConfiguration()
    }

    override func configuration(shielding webDomain: WebDomain,
                                in category: ActivityCategory) -> ShieldConfiguration {
        makeConfiguration()
    }

    private func makeConfiguration() -> ShieldConfiguration {
        let store = SharedStore.shared
        let usage = store.usage
        let allowed = (store.policy?.sessionsPerDay ?? 0) + usage.bonusSessions
        let remaining = max(0, allowed - usage.sessionsConsumed)

        let subtitleText: String
        switch remaining {
        case 0:
            subtitleText = "All done for today. See you tomorrow!"
        case 1:
            subtitleText = "You have 1 session left today.\nOpen Screen Sessions to start it."
        default:
            subtitleText = "You have \(remaining) sessions left today.\nOpen Screen Sessions to start one."
        }

        return ShieldConfiguration(
            backgroundBlurStyle: .systemMaterialDark,
            backgroundColor: nil,
            icon: UIImage(systemName: "moon.stars.fill"),
            title: ShieldConfiguration.Label(text: "Screen Time Finished", color: .white),
            subtitle: ShieldConfiguration.Label(text: subtitleText, color: .white),
            primaryButtonLabel: ShieldConfiguration.Label(text: "OK", color: .white),
            primaryButtonBackgroundColor: UIColor(white: 1.0, alpha: 0.25),
            secondaryButtonLabel: nil
        )
    }
}
