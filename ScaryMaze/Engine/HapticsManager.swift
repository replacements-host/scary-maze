import UIKit

final class HapticsManager {
    private let generator = UINotificationFeedbackGenerator()

    init() {
        generator.prepare()
    }

    func triggerScare() {
        generator.notificationOccurred(.error)
    }
}
