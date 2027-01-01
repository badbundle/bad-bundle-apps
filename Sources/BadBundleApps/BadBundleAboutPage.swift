import SwiftUI

/// The About page every Bad Bundle app shows: the app's icon and name, rows of the app's own, Bad Bundle's other apps,
/// then the copyright and the version.
///
/// The page looks the same in every app, so an app only gives it what differs. Give it sections for its own rows, with
/// `BadBundleRow` as their labels:
///
/// ```swift
/// BadBundleAboutPage("Vault", app: .vault, notes: ["Open source"]) {
///     VaultAppIconView()
/// } content: {
///     Section {
///         NavigationLink { HelpView() } label: {
///             BadBundleRow("Help", systemImage: "questionmark", color: .blue)
///         }
///     }
/// }
/// ```
///
/// It needs a `NavigationStack` around it. An app with its own background puts `.scrollContentBackground(.hidden)` and
/// `.background(…)` on the page, and passes the colour of its cards as `rowBackground`.
public struct BadBundleAboutPage<Icon: View, Content: View, Footnote: View>: View {
    private let name: String
    private let app: BadBundleApp?
    private let version: String
    private let notes: [String]
    private let rowBackground: Color?
    private let icon: Icon
    private let content: Content
    private let footnote: Footnote

    /// - Parameters:
    ///   - name: The app's name, as the Home Screen shows it.
    ///   - app: The app itself, if `BadBundleApp.all` lists it, so that it's left out of More Apps.
    ///   - version: The line that gives the version. Snapshot tests pass their own: in a test, the main bundle is the
    ///     test runner's.
    ///   - notes: Lines to add under "Made in the UK", such as "Open source".
    ///   - rowBackground: The colour behind the rows, or nil for the system's.
    ///   - icon: The app's icon, square and full bleed. The page rounds its corners.
    ///   - content: The app's own sections.
    ///   - footnote: Anything to add after the version, in the same small print.
    public init(
        _ name: String,
        app: BadBundleApp? = nil,
        version: String = Bundle.main.badBundleVersion,
        notes: [String] = [],
        rowBackground: Color? = nil,
        @ViewBuilder icon: () -> Icon,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footnote: () -> Footnote = { EmptyView() }
    ) {
        self.name = name
        self.app = app
        self.version = version
        self.notes = notes
        self.rowBackground = rowBackground
        self.icon = icon()
        self.content = content()
        self.footnote = footnote()
    }

    public var body: some View {
        Form {
            bare { header }

            Group {
                content
                Section("More Apps") {
                    ForEach(app.map(BadBundleApp.all(except:)) ?? BadBundleApp.all) { app in
                        BadBundleAppLink(app)
                    }
                }
            }
            .listRowBackground(rowBackground)

            bare { smallPrint }
        }
        // The Mac's plain form has no groups.
        .formStyle(.grouped)
        .navigationTitle("About")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    /// A section with nothing behind it. A grouped form on the Mac always draws a card behind its rows, but never
    /// behind a section's header.
    private func bare(@ViewBuilder _ content: () -> some View) -> some View {
        #if os(macOS)
        Section {} header: { content() }
        #else
        Section { content() }.listRowBackground(Color.clear)
        #endif
    }

    private var header: some View {
        VStack(spacing: 12) {
            icon
                .frame(width: 92, height: 92)
                .clipShape(.rect(cornerRadius: 21, style: .continuous))
                .accessibilityHidden(true)
            Text(name)
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(Color.primary)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity)
    }

    private var smallPrint: some View {
        VStack(spacing: 4) {
            Text("Copyright 2026 Bad Bundle Limited")
            Text("Made in the UK")
            ForEach(notes, id: \.self) { Text($0) }
            Text(version)
                .padding(.top, 12)
                .accessibilityIdentifier("about.version")
            footnote
        }
        .font(.caption2)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }
}

extension Bundle {
    /// "Version 2.0 (Build 100001)", from the bundle's Info.plist, as the About page shows it.
    public var badBundleVersion: String {
        let version = object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = object(forInfoDictionaryKey: "CFBundleVersion") as? String
        return "Version \(version)" + (build.map { " (Build \($0))" } ?? "")
    }
}

#Preview {
    NavigationStack {
        BadBundleAboutPage("Vault", app: .vault, notes: ["Open source"]) {
            Image(BadBundleApp.vault.id, bundle: .module).resizable()
        } content: {
            Section {
                NavigationLink {} label: {
                    BadBundleRow("Help", systemImage: "questionmark", color: .blue)
                }
                Link(destination: BadBundleApp.vault.url) {
                    BadBundleRow("Support", systemImage: "envelope.fill", color: .green, leavesApp: true)
                }
            }
        }
    }
}
