//import WidgetKit
//import SwiftUI
//
//// MARK: - Small Widget
//struct NeonFlipSmallWidget: Widget {
//    let kind = "NeonFlipSmallWidget"
//
//    var body: some WidgetConfiguration {
//        StaticConfiguration(kind: kind, provider: NeonFlipTimelineProvider()) { entry in
//            SmallWidgetView(entry: entry)
//        }
//        .configurationDisplayName("Neon Flip")
//        .description("A classic neon flip clock.")
//        .supportedFamilies([.systemSmall])
//    }
//}
//
//// MARK: - Medium Widget
//struct NeonFlipMediumWidget: Widget {
//    let kind = "NeonFlipMediumWidget"
//
//    var body: some WidgetConfiguration {
//        StaticConfiguration(kind: kind, provider: NeonFlipTimelineProvider()) { entry in
//            MediumWidgetView(entry: entry)
//        }
//        .configurationDisplayName("Neon Flip")
//        .description("Full time with seconds and date.")
//        .supportedFamilies([.systemMedium])
//    }
//}
//
//// MARK: - Large Widget
//struct NeonFlipLargeWidget: Widget {
//    let kind = "NeonFlipLargeWidget"
//
//    var body: some WidgetConfiguration {
//        StaticConfiguration(kind: kind, provider: NeonFlipTimelineProvider()) { entry in
//            LargeWidgetView(entry: entry)
//        }
//        .configurationDisplayName("Neon Flip")
//        .description("Full time, date, day, and more.")
//        .supportedFamilies([.systemLarge])
//    }
//}
//
//// MARK: - Extra Large Widget (iPad only)
//struct NeonFlipExtraLargeWidget: Widget {
//    let kind = "NeonFlipExtraLargeWidget"
//
//    var body: some WidgetConfiguration {
//        StaticConfiguration(kind: kind, provider: NeonFlipTimelineProvider()) { entry in
//            ExtraLargeWidgetView(entry: entry)
//        }
//        .configurationDisplayName("Neon Flip XL")
//        .description("Massive neon digits for iPad.")
//        .supportedFamilies([.systemExtraLarge])
//    }
//}
//
//// MARK: - Lock Screen Widget
//struct NeonFlipLockScreenWidget: Widget {
//    let kind = "NeonFlipLockScreenWidget"
//
//    var body: some WidgetConfiguration {
//        StaticConfiguration(kind: kind, provider: NeonFlipTimelineProvider()) { entry in
//            LockScreenWidgetView(entry: entry)
//        }
//        .configurationDisplayName("Neon Flip")
//        .description("Compact neon clock for your lock screen.")
//        .supportedFamilies([.accessoryRectangular, .accessoryInline])
//    }
//}
//
//// MARK: - Widget Bundle (registers all widgets)
//@main
//struct NeonFlipWidgetBundle: WidgetBundle {
//    var body: some Widget {
//        NeonFlipSmallWidget()
//        NeonFlipMediumWidget()
//        NeonFlipLargeWidget()
//        NeonFlipExtraLargeWidget()
//        NeonFlipLockScreenWidget()
//    }
//}
