import Foundation
import Testing
@testable import BadBundleApps

#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

struct BadBundleAppTests {
    @Test
    func all_namesEachAppOnce() {
        let ids = BadBundleApp.all.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test
    func allExcept_leavesOutOnlyThatApp() {
        #expect(BadBundleApp.all(except: .gps) == [.trackSlash, .vault, .nearly, .splitThing])
    }

    @Test
    func url_isTheAppsPageOnBadBundleDotCom() {
        #expect(BadBundleApp.vault.url.absoluteString == "https://badbundle.com/apps/vault/")
        #expect(BadBundleApp.splitThing.url.absoluteString == "https://badbundle.com/apps/split-thing/")
    }

    @Test(arguments: BadBundleApp.all)
    func icon_isInTheAssetCatalog(app: BadBundleApp) {
        #if canImport(UIKit)
        let image = UIImage(named: app.id, in: .module, with: nil)
        #else
        let image = Bundle.module.image(forResource: app.id)
        #endif
        #expect(image != nil)
    }

    @Test
    func version_namesTheVersionAndTheBuild() throws {
        let bundle = try makeBundle(["CFBundleShortVersionString": "2.0", "CFBundleVersion": "100001"])
        #expect(bundle.badBundleVersion == "Version 2.0 (Build 100001)")
    }

    @Test
    func version_leavesOutAMissingBuild() throws {
        let bundle = try makeBundle(["CFBundleShortVersionString": "2.0"])
        #expect(bundle.badBundleVersion == "Version 2.0")
    }

    private func makeBundle(_ info: [String: String]) throws -> Bundle {
        let folder = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).bundle")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let plist = try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
        try plist.write(to: folder.appending(path: "Info.plist"))
        return try #require(Bundle(url: folder))
    }
}
