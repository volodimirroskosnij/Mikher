// FineTuneTests/DDCProtocolTests.swift
#if !APP_STORE
import Testing
import Foundation
@testable import FineTune

@Suite("DDCService & DDCController — EDID, VCP packets, and display matching")
@MainActor
struct DDCProtocolTests {
    private func makeValidEDID(
        vendorBigEndian: UInt16 = 0x1E6D,   // LG ("GSM")
        productLittleEndian: UInt16 = 0x5077,
        serialLittleEndian: UInt32 = 0x01020304
    ) -> [UInt8] {
        var edid = [UInt8](repeating: 0, count: 128)
        // Standard 8-byte EDID header
        edid[0...7] = [0x00, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x00]
        edid[8] = UInt8((vendorBigEndian >> 8) & 0xFF)
        edid[9] = UInt8(vendorBigEndian & 0xFF)
        edid[10] = UInt8(productLittleEndian & 0xFF)
        edid[11] = UInt8((productLittleEndian >> 8) & 0xFF)
        edid[12] = UInt8(serialLittleEndian & 0xFF)
        edid[13] = UInt8((serialLittleEndian >> 8) & 0xFF)
        edid[14] = UInt8((serialLittleEndian >> 16) & 0xFF)
        edid[15] = UInt8((serialLittleEndian >> 24) & 0xFF)
        // Byte 127 checksum makes sum mod 256 == 0
        let sumWithoutChecksum: UInt8 = edid[0..<127].reduce(0, &+)
        edid[127] = UInt8((256 - Int(sumWithoutChecksum)) & 0xFF)
        return edid
    }

    private func makeVCPPacket(
        result: UInt8 = 0,
        code: UInt8 = 0x62,
        max: UInt16 = 100,
        current: UInt16 = 65
    ) -> [UInt8] {
        var reply: [UInt8] = [
            0x6E, 0x88, 0x02, result, code, 0x00,
            UInt8((max >> 8) & 0xFF), UInt8(max & 0xFF),
            UInt8((current >> 8) & 0xFF), UInt8(current & 0xFF)
        ]
        reply.append(DDCService.responseChecksum(reply))
        return reply
    }

    @Test("parseEDID decodes vendor, product, and serial from valid 128-byte EDID")
    func parseValidEDID() throws {
        let bytes = makeValidEDID(vendorBigEndian: 0x1E6D, productLittleEndian: 0x5077, serialLittleEndian: 0xAABBCCDD)
        let parsed = try #require(DDCService.parseEDID(bytes))
        #expect(parsed.vendorID == 0x1E6D)
        #expect(parsed.productID == 0x5077)
        #expect(parsed.serialNumber == 0xAABBCCDD)
    }

    @Test("parseEDID rejects short buffer, invalid header, and bad checksum")
    func rejectInvalidEDID() {
        #expect(DDCService.parseEDID([UInt8](repeating: 0, count: 64)) == nil)

        var badHeader = makeValidEDID()
        badHeader[0] = 0x01
        let sum: UInt8 = badHeader[0..<127].reduce(0, &+)
        badHeader[127] = UInt8((256 - Int(sum)) & 0xFF)
        #expect(DDCService.parseEDID(badHeader) == nil)

        var badChecksum = makeValidEDID()
        badChecksum[127] &+= 1
        #expect(DDCService.parseEDID(badChecksum) == nil)
    }

    @Test("DDC/CI writeChecksum and responseChecksum follow VESA XOR spec")
    func packetChecksums() {
        // Get VCP 0x62 packet: 0x3F ^ 0x82 ^ 0x01 ^ 0x62 = 0xDE
        #expect(DDCService.writeChecksum([0x82, 0x01, 0x62]) == 0xDE)
        #expect(DDCService.responseChecksum([0x6E, 0x80]) == (0x50 ^ 0x6E ^ 0x80))
    }

    @Test("parseVCPResponse parses valid VCP 0x62 reply and throws on bad checksum/result/length")
    func parseVCPReplies() throws {
        let valid = makeVCPPacket(result: 0, code: 0x62, max: 100, current: 42)
        let parsed = try DDCService.parseVCPResponse(valid, expectedCode: 0x62)
        #expect(parsed.current == 42)
        #expect(parsed.max == 100)

        var badCRC = valid
        badCRC[10] ^= 0xFF
        #expect(throws: DDCError.self) {
            _ = try DDCService.parseVCPResponse(badCRC, expectedCode: 0x62)
        }

        let unsupported = makeVCPPacket(result: 1, code: 0x62, max: 100, current: 0)
        #expect(throws: DDCError.self) {
            _ = try DDCService.parseVCPResponse(unsupported, expectedCode: 0x62)
        }

        #expect(throws: DDCError.self) {
            _ = try DDCService.parseVCPResponse([0x6E, 0x88], expectedCode: 0x62)
        }
    }

    @Test("DDCController.edidMatchesUID swaps EDID product bytes cleanly")
    func edidUIDPrefixMatch() {
        let edid = DDCController.DisplayEDID(vendorID: 0x1E6D, productID: 0x5077, serialNumber: 1)
        // Little-endian product 0x5077 has raw bytes [0x77, 0x50] -> UID prefix 1e6d7750-...
        #expect(DDCController.edidMatchesUID(edid, uid: "1E6D7750-0000-0000-071F-0104B5462778"))
        #expect(!DDCController.edidMatchesUID(edid, uid: "1E6D5077-0000-0000-071F-0104B5462778"))
    }

    @Test("DDCController.namesMatch normalizes case, whitespace, and substrings")
    func displayNameMatching() {
        #expect(DDCController.namesMatch("  LG UltraFine  ", "lg ultrafine"))
        #expect(DDCController.namesMatch("DELL U2723QE (DisplayPort)", "DELL U2723QE"))
        #expect(!DDCController.namesMatch("LG UltraFine", "Studio Display"))
    }
}
#endif
