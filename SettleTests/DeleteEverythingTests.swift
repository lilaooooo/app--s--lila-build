import Testing
import Foundation
import SwiftData
@testable import Settle

// P8: "Delete everything" removes the store, all files, Keychain items
// and pending notifications, then returns to A1.

@Suite("Delete Everything (P8)")
struct DeleteEverythingTests {

    @Test("Keychain deleteAll clears items")
    func keychainDeleteAll() throws {
        let key = "test_p8_\(UUID().uuidString)"
        try KeychainStore.set(Data("secret".utf8), for: key)
        #expect(KeychainStore.get(key: key) != nil)

        KeychainStore.deleteAll()

        #expect(KeychainStore.get(key: key) == nil)
    }

    @Test("FileStore deleteAll clears files")
    func fileStoreDeleteAll() throws {
        let store = FileStore.shared
        let name = "test_p8_file_\(UUID().uuidString).dat"
        try store.save(Data("x".utf8), name: name)

        store.deleteAll()

        #expect(!store.exists(name: name))
    }

    // Full DeleteEverything.execute() requires a ModelContainer and @MainActor,
    // tested in the UI test suite (SettleUITests).
}
