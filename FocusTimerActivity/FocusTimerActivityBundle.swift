import WidgetKit
import SwiftUI

@main
struct FocusTimerActivityBundle: WidgetBundle {
    var body: some Widget {
        // Home screen widget (small + medium)
        FocusTimerActivity()
        // Control Center toggle
        FocusTimerActivityControl()
        // Live Activity (Lock Screen + Dynamic Island)
        FocusTimerActivityLiveActivity()
    }
}
