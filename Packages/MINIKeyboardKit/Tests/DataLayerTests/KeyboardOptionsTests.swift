import Foundation
import Testing
@testable import DataLayer
import Domain

/// Each keyboard's options in the user defaults.
struct KeyboardOptionsStoreTests {
    static let k8890 = USBIdentity(vendorID: 0x1189, productID: 0x8890)

    static func defaults() -> UserDefaults {
        let name = "KeyboardOptionsStoreTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @Test func theWorkaroundBefore130IsWhereEach8890Starts() {
        let defaults = Self.defaults()
        defaults.set(false, forKey: "PreventLightingKeyRepeat")
        let store = UserDefaultsKeyboardOptions(defaults: defaults)
        #expect(!store.options(for: .k8890(usb: Self.k8890, reportID: 3)).preventsLightingKeyRepeat)
        #expect(!store.options(for: .k8890(usb: Self.k8890, reportID: 0)).preventsLightingKeyRepeat)
        var options = store.options(for: .k8890(usb: Self.k8890, reportID: 0))
        options.preventsLightingKeyRepeat = true
        store.save(options, for: .k8890(usb: Self.k8890, reportID: 0))
        #expect(store.options(for: .k8890(usb: Self.k8890, reportID: 0)).preventsLightingKeyRepeat)
        #expect(!store.options(for: .k8890(usb: Self.k8890, reportID: 3)).preventsLightingKeyRepeat)
    }

    /// Only what differs from where a keyboard starts is kept, so a later default reaches those who never set it.
    @Test func onlyWhatWasSetIsKept() throws {
        let defaults = Self.defaults()
        let store = UserDefaultsKeyboardOptions(defaults: defaults)
        let model = KeyboardModel.k8890(usb: Self.k8890, reportID: 3)
        var options = store.options(for: model)
        options.mediaKeys = false
        store.save(options, for: model)
        let data = try #require(defaults.data(forKey: "KeyboardOptions.1189:8890/r3"))
        let kept = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(kept.keys.sorted() == ["mediaKeys"])
        #expect(store.options(for: model) == options)
    }

    @Test func knownKeyboardsAreKeptOnce() {
        let store = UserDefaultsKeyboardOptions(defaults: Self.defaults())
        let model = KeyboardModel.identified(
            usb: USBIdentity(vendorID: 0x1189, productID: 0x8840), identity: KeyboardIdentity(keyCount: 3, knobCount: 1, type: 77))
        store.remember(model)
        store.remember(model)
        store.remember(.k8890(usb: Self.k8890, reportID: 3))
        #expect(store.knownModels() == [model, .k8890(usb: Self.k8890, reportID: 3)])
    }
}
