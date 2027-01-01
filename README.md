# bad-bundle-apps

A Swift package with the About page every Bad Bundle app shows, and the list of Bad Bundle's apps on it: the ones [badbundle.com](https://badbundle.com/apps/) has, with their icons and a row that opens each app's page.

<img src="docs/about.png" width="360" alt="Nearly's About page: its icon and name, a Privacy Policy row, a More Apps section, then the copyright and the version">

## Use

```swift
.package(url: "https://github.com/badbundle/bad-bundle-apps", exact: "0.2.0")
```

```swift
import BadBundleApps

BadBundleAboutPage("Vault", app: .vault, notes: ["Open source"]) {
    VaultAppIconView()
} content: {
    Section {
        NavigationLink { HelpView() } label: {
            BadBundleRow("Help", systemImage: "questionmark", color: .blue)
        }
    }
}
```

- `BadBundleAboutPage`: the page. The app gives it its name, its icon and sections for its own rows, and the page adds the rest: More Apps, the copyright and the version. A change to how the page looks is made here, so it reaches every app.
- `BadBundleRow`: the label of a row, with a white symbol on a coloured tile. `leavesApp` adds the arrow for a row that opens something outside the app.
- `BadBundleApp`: an app's name, its tagline from the site, and the URL of its page on badbundle.com. `BadBundleApp.all` lists every app in the site's order, and `all(except:)` leaves one out, so an app can list the others.
- `BadBundleAppIcon`: the app's icon, cut to the Home Screen's rounded square. It fills the frame it's given.
- `BadBundleAppLink`: a `List` or `Form` row with the icon, name and tagline, which opens the app's page. The section around it is left to the app.

iOS 17 and macOS 14 or later. There are no dependencies.

## Using it in an app

- Settings has one row, About, that opens the page. The version and the other apps are on the page, not in Settings.
- Pass `app` once the app is in `BadBundleApp.all`, so that it isn't in its own list.
- An app with its own background puts `.scrollContentBackground(.hidden)` and `.background(…)` on the page, and passes the colour of its cards as `rowBackground`.

## Adding an app

Once an app has a page on badbundle.com (`content/apps/<slug>/_index.md` in bad-bundle-web):

1. Add its icon to `Sources/BadBundleApps/Icons.xcassets` as `<slug>.imageset`: a 512 px square PNG, full bleed, without rounded corners. `BadBundleAppIcon` draws the corners, so every icon gets the same shape.
2. Add a `static let` to `BadBundleApp.swift` with the slug, the page's title and its `tagline`, copied word for word, and put it in `all` in the order of the pages' `weight`.
3. Run `swift test`, tag a new version and move the apps on to it.

The icons came from: Track Slash and Split Thing, their repos' `icon.svg` with the corner radius taken out; Vault, its app icon (`AppIcon-Light.png`); GPS, badbundle.com's `GPSLogo-512.jpeg`; Nearly, its app icon (`AppIcon-Light.png`).

## Licence

The code is under the MIT licence (see [LICENSE](LICENSE)). The app names and icons identify Bad Bundle Limited's apps and aren't licensed for any other use.
