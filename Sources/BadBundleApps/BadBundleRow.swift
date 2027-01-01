import SwiftUI

/// The label of a row in a settings list: a white symbol on a coloured tile, then a title.
///
/// Use it as the label of a `NavigationLink`, `Link` or `Button`, so that the rows of every Bad Bundle app look alike.
public struct BadBundleRow: View {
    private let title: String
    private let systemImage: String
    private let color: Color
    private let leavesApp: Bool
    @ScaledMetric(relativeTo: .body) private var tileSize: Double = 28

    /// - Parameter leavesApp: Whether the row opens something outside the app, such as a web page. It then ends in the
    ///   arrow that `BadBundleAppLink` has.
    public init(_ title: String, systemImage: String, color: Color, leavesApp: Bool = false) {
        self.title = title
        self.systemImage = systemImage
        self.color = color
        self.leavesApp = leavesApp
    }

    public var body: some View {
        HStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: tileSize * 0.54, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: tileSize, height: tileSize)
                .background(color, in: .rect(cornerRadius: 8))
                .accessibilityHidden(true)
            Text(title)
            if leavesApp {
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.forward")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
        // Not the tint that a link or a button takes in a list.
        .foregroundStyle(Color.primary)
        .contentShape(.rect)
    }
}

#Preview {
    List {
        BadBundleRow("Privacy", systemImage: "hand.raised.fill", color: .red)
        BadBundleRow("Support", systemImage: "envelope.fill", color: .green, leavesApp: true)
    }
}
