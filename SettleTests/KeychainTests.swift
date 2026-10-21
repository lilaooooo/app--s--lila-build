import Testing
import Foundation
@testable import Settle

@Suite("Keychain Store")
struct KeychainTests {

    @Test("Set, get, delete round-trip")
    func roundTrip() throws {
        let key = "test_kc_\(UUID().uuidString)"
        let data = Data("Settle keychain test".utf8)

        try KeychainStore.set(data, for: key)
        let retrieved = KeychainStore.get(key: key)
        #expect(retrieved == data)

        KeychainStore.delete(key: key)
        #expect(KeychainStore.get(key: key) == nil)
    }

    @Test("Overwrite existing key")
    func overwrite() throws {
        let key = "test_kc_overwrite_\(UUID().uuidString)"
        let data1 = Data("first".utf8)
        let data2 = Data("second".utf8)

        try KeychainStore.set(data1, for: key)
        try KeychainStore.set(data2, for: key)

        let retrieved = KeychainStore.get(key: key)
        #expect(retrieved == data2)

        KeychainStore.delete(key: key)
    }
}
