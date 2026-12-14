// FineTune/Audio/DDC/DDCService.swift
// Low-level DDC/CI communication via IOKit private APIs

#if !APP_STORE

import Foundation
import IOKit
#if arch(x86_64)
import IOKit.graphics
import IOKit.i2c
#endif
import os

// MARK: - Platform DDC Transport Loaders

#if arch(arm64)
/// Dynamically loads private IOAVService APIs from IOMobileFramebuffer framework.
/// Used on Apple Silicon Macs for I2C communication over DCPAVServiceProxy.
// THREAD SAFETY: ensureLoaded() must only be called from ddcQueue (serial).
// This constraint is currently enforced by all callers going through
// discoverServices() which runs on ddcQueue.
enum IOAVServiceLoader {
    typealias CreateWithServiceFn = @convention(c) (CFAllocator?, io_service_t) -> Unmanaged<CFTypeRef>?
    typealias ReadI2CFn = @convention(c) (CFTypeRef, UInt32, UInt32, UnsafeMutablePointer<UInt8>, UInt32) -> IOReturn
    typealias WriteI2CFn = @convention(c) (CFTypeRef, UInt32, UInt32, UnsafePointer<UInt8>, UInt32) -> IOReturn

    // Mutated only from ensureLoaded() on the ddcQueue serial dispatch path,
    // read by the same serialized callers; safe-by-convention single-writer.
    private nonisolated(unsafe) static var createFn: CreateWithServiceFn?
    private nonisolated(unsafe) static var readFn: ReadI2CFn?
    private nonisolated(unsafe) static var writeFn: WriteI2CFn?
    private nonisolated(unsafe) static var didLoad = false

    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Mikher", category: "DDCService")

    static func ensureLoaded() -> Bool {
        guard !didLoad else { return createFn != nil }
        didLoad = true

        let path = "/System/Library/PrivateFrameworks/IOMobileFramebuffer.framework/IOMobileFramebuffer"
        guard let handle = dlopen(path, RTLD_NOW) else {
            logger.error("Failed to dlopen IOMobileFramebuffer: \(String(cString: dlerror()))")
            return false
        }

        guard let c = dlsym(handle, "IOAVServiceCreateWithService"),
              let r = dlsym(handle, "IOAVServiceReadI2C"),
              let w = dlsym(handle, "IOAVServiceWriteI2C") else {
            logger.error("Failed to resolve IOAVService symbols")
            return false
        }

        createFn = unsafeBitCast(c, to: CreateWithServiceFn.self)
        readFn = unsafeBitCast(r, to: ReadI2CFn.self)
        writeFn = unsafeBitCast(w, to: WriteI2CFn.self)
        logger.info("IOAVService APIs loaded successfully")
        return true
    }

    static func createService(for entry: io_service_t) -> CFTypeRef? {
        guard ensureLoaded(), let fn = createFn else { return nil }
        return fn(kCFAllocatorDefault, entry)?.takeRetainedValue()
    }

    static func readI2C(service: CFTypeRef, chipAddress: UInt32, dataAddress: UInt32,
                        buffer: UnsafeMutablePointer<UInt8>, size: UInt32) -> IOReturn {
        guard let fn = readFn else { return kIOReturnNotReady }
        return fn(service, chipAddress, dataAddress, buffer, size)
    }

    static func writeI2C(service: CFTypeRef, chipAddress: UInt32, dataAddress: UInt32,
                         buffer: UnsafePointer<UInt8>, size: UInt32) -> IOReturn {
        guard let fn = writeFn else { return kIOReturnNotReady }
        return fn(service, chipAddress, dataAddress, buffer, size)
    }
}
#endif

// MARK: - DDC Error

enum DDCError: Error {
    case apiNotAvailable
    case serviceCreationFailed
    case writeFailed(IOReturn)
    case readFailed(IOReturn)
    case checksumMismatch
    case invalidResponse
    case unsupportedVCP
}

// MARK: - DDC Service

/// Handles DDC/CI I2C communication with a single display across Apple Silicon
/// (IOAVService) and Intel (IOFramebuffer + IOI2CInterface).
/// All methods are synchronous and should be called from a background queue.
final class DDCService: @unchecked Sendable {
    #if arch(arm64)
    private let service: CFTypeRef
    #elseif arch(x86_64)
    private let i2cInterface: io_service_t
    private let displayEntry: io_service_t
    #endif

    // I2C addressing (DDC/CI standard)
    private let chipAddress: UInt32 = 0x37       // 7-bit DDC slave address
    private let writeAddress: UInt32 = 0x51      // DDC/CI host source address (write sub-address)

    // Timing (matches MonitorControl defaults)
    private let writeSleepTime: UInt32 = 10_000  // 10ms before each write
    private let numWriteCycles = 2               // Write command twice per attempt
    private let readSleepTime: UInt32 = 50_000   // 50ms wait before read
    private let retryCount = 5                   // Full write+read retry cycles
    private let retrySleepTime: UInt32 = 100_000 // 100ms between retries

    #if arch(arm64)
    init(service: CFTypeRef) {
        self.service = service
    }
    #elseif arch(x86_64)
    init(i2cInterface: io_service_t, displayEntry: io_service_t) {
        IOObjectRetain(i2cInterface)
        IOObjectRetain(displayEntry)
        self.i2cInterface = i2cInterface
        self.displayEntry = displayEntry
    }

    deinit {
        IOObjectRelease(i2cInterface)
        IOObjectRelease(displayEntry)
    }
    #endif

    // MARK: - I2C Write/Read Primitives

    /// Writes a DDC packet and reads the response.
    /// Writes the command `numWriteCycles` times (with pre-write delays), waits, then reads once.
    private func i2cWriteRead(packet: [UInt8]) throws -> [UInt8] {
        #if arch(arm64)
        // Write command (potentially multiple times, matching MonitorControl)
        var writeSuccess = false
        for _ in 0..<numWriteCycles {
            usleep(writeSleepTime)
            let result = packet.withUnsafeBufferPointer { buf in
                IOAVServiceLoader.writeI2C(service: service, chipAddress: chipAddress,
                                           dataAddress: writeAddress, buffer: buf.baseAddress!, size: UInt32(buf.count))
            }
            if result == kIOReturnSuccess { writeSuccess = true }
        }
        guard writeSuccess else { throw DDCError.writeFailed(kIOReturnError) }

        // Wait for monitor to prepare response
        usleep(readSleepTime)

        // Read response (11 bytes) — read address is 0, not 0x51
        var reply = [UInt8](repeating: 0, count: 11)
        let readResult = reply.withUnsafeMutableBufferPointer { buf in
            IOAVServiceLoader.readI2C(service: service, chipAddress: chipAddress,
                                      dataAddress: 0, buffer: buf.baseAddress!, size: UInt32(buf.count))
        }
        guard readResult == kIOReturnSuccess else { throw DDCError.readFailed(readResult) }

        return reply
        #elseif arch(x86_64)
        var connect: IOI2CConnectRef?
        let openResult = IOI2CInterfaceOpen(i2cInterface, 0, &connect)
        guard openResult == kIOReturnSuccess, let connect else {
            throw DDCError.serviceCreationFailed
        }
        defer { _ = IOI2CInterfaceClose(connect, 0) }

        var frame = [UInt8(writeAddress)] + packet
        var writeSuccess = false
        var lastWriteErr: IOReturn = kIOReturnError
        for _ in 0..<numWriteCycles {
            usleep(writeSleepTime)
            var writeReq = IOI2CRequest()
            writeReq.commFlags = 0
            writeReq.sendAddress = chipAddress << 1
            writeReq.sendTransactionType = IOOptionBits(kIOI2CSimpleTransactionType)
            writeReq.replyTransactionType = IOOptionBits(kIOI2CNoTransactionType)
            let sendRes = frame.withUnsafeMutableBufferPointer { buf -> IOReturn in
                writeReq.sendBuffer = vm_address_t(bitPattern: buf.baseAddress)
                writeReq.sendBytes = UInt32(buf.count)
                return IOI2CSendRequest(connect, 0, &writeReq)
            }
            if sendRes == kIOReturnSuccess && writeReq.result == kIOReturnSuccess {
                writeSuccess = true
            } else {
                lastWriteErr = sendRes != kIOReturnSuccess ? sendRes : writeReq.result
            }
        }
        guard writeSuccess else { throw DDCError.writeFailed(lastWriteErr) }

        usleep(readSleepTime)

        var reply = [UInt8](repeating: 0, count: 11)
        for replyMode in [kIOI2CDDCciReplyTransactionType, kIOI2CSimpleTransactionType] {
            var readReq = IOI2CRequest()
            readReq.commFlags = 0
            readReq.sendTransactionType = IOOptionBits(kIOI2CNoTransactionType)
            readReq.replyAddress = (chipAddress << 1) | 1
            readReq.replyTransactionType = IOOptionBits(replyMode)
            let sendRes = reply.withUnsafeMutableBufferPointer { buf -> IOReturn in
                readReq.replyBuffer = vm_address_t(bitPattern: buf.baseAddress)
                readReq.replyBytes = UInt32(buf.count)
                return IOI2CSendRequest(connect, 0, &readReq)
            }
            if sendRes == kIOReturnSuccess && readReq.result == kIOReturnSuccess {
                return reply
            }
            if replyMode == kIOI2CDDCciReplyTransactionType && readReq.result != kIOReturnUnsupportedMode {
                let err = sendRes != kIOReturnSuccess ? sendRes : readReq.result
                throw DDCError.readFailed(err)
            }
        }
        throw DDCError.readFailed(kIOReturnUnsupportedMode)
        #else
        throw DDCError.apiNotAvailable
        #endif
    }

    /// Writes a DDC packet without reading a response.
    ///
    /// Send all write cycles; some displays only apply the second write.
    /// Any cycle succeeding counts as success (matching i2cWriteRead) — the
    /// display already applied the value even if a later cycle errors.
    private func i2cWrite(packet: [UInt8]) throws {
        #if arch(arm64)
        var lastResult: IOReturn = kIOReturnError
        var anySucceeded = false
        for _ in 0..<numWriteCycles {
            usleep(writeSleepTime)
            lastResult = packet.withUnsafeBufferPointer { buf in
                IOAVServiceLoader.writeI2C(service: service, chipAddress: chipAddress,
                                           dataAddress: writeAddress, buffer: buf.baseAddress!, size: UInt32(buf.count))
            }
            if lastResult == kIOReturnSuccess { anySucceeded = true }
        }
        guard anySucceeded else { throw DDCError.writeFailed(lastResult) }
        #elseif arch(x86_64)
        var connect: IOI2CConnectRef?
        let openResult = IOI2CInterfaceOpen(i2cInterface, 0, &connect)
        guard openResult == kIOReturnSuccess, let connect else {
            throw DDCError.serviceCreationFailed
        }
        defer { _ = IOI2CInterfaceClose(connect, 0) }

        var frame = [UInt8(writeAddress)] + packet
        var lastResult: IOReturn = kIOReturnError
        var anySucceeded = false
        for _ in 0..<numWriteCycles {
            usleep(writeSleepTime)
            var writeReq = IOI2CRequest()
            writeReq.commFlags = 0
            writeReq.sendAddress = chipAddress << 1
            writeReq.sendTransactionType = IOOptionBits(kIOI2CSimpleTransactionType)
            writeReq.replyTransactionType = IOOptionBits(kIOI2CNoTransactionType)
            let sendRes = frame.withUnsafeMutableBufferPointer { buf -> IOReturn in
                writeReq.sendBuffer = vm_address_t(bitPattern: buf.baseAddress)
                writeReq.sendBytes = UInt32(buf.count)
                return IOI2CSendRequest(connect, 0, &writeReq)
            }
            if sendRes == kIOReturnSuccess && writeReq.result == kIOReturnSuccess {
                anySucceeded = true
            } else {
                lastResult = sendRes != kIOReturnSuccess ? sendRes : writeReq.result
            }
        }
        guard anySucceeded else { throw DDCError.writeFailed(lastResult) }
        #else
        throw DDCError.apiNotAvailable
        #endif
    }

    // MARK: - VCP Commands

    /// Reads a VCP feature value from the display.
    func readVCP(_ code: UInt8) throws -> (current: UInt16, max: UInt16) {
        let logger = Self.logger
        // Build Get VCP Feature request: [length|0x80, 0x01, code, checksum]
        var packet: [UInt8] = [0x82, 0x01, code]
        packet.append(Self.writeChecksum(packet))

        var lastError: DDCError = .readFailed(kIOReturnError)

        for attempt in 0..<retryCount {
            do {
                let reply = try i2cWriteRead(packet: packet)

                // Check for all-zeros (no DDC support — e.g. built-in display)
                if reply.allSatisfy({ $0 == 0 }) {
                    logger.debug("readVCP(0x\(String(code, radix: 16))): all-zero response (no DDC)")
                    throw DDCError.invalidResponse
                }

                // Check for NULL response (0x6E, 0x80 = monitor busy)
                if reply[0] == 0x6E && reply[1] == 0x80 {
                    logger.debug("readVCP(0x\(String(code, radix: 16))): null response, attempt \(attempt + 1)/\(self.retryCount)")
                    lastError = .invalidResponse
                    if attempt < retryCount - 1 { usleep(retrySleepTime) }
                    continue
                }

                let hex = reply.map { String(format: "%02x", $0) }.joined(separator: " ")
                logger.debug("readVCP(0x\(String(code, radix: 16))): reply: \(hex)")

                return try Self.parseVCPResponse(reply, expectedCode: code)
            } catch let error as DDCError {
                lastError = error
                if attempt < retryCount - 1 { usleep(retrySleepTime) }
            }
        }

        throw lastError
    }

    /// Writes a VCP feature value to the display.
    func writeVCP(_ code: UInt8, value: UInt16) throws {
        // Build Set VCP Feature: [length|0x80, 0x03, code, value_hi, value_lo, checksum]
        var packet: [UInt8] = [0x84, 0x03, code, UInt8((value >> 8) & 0xFF), UInt8(value & 0xFF)]
        packet.append(Self.writeChecksum(packet))

        var lastError: DDCError = .writeFailed(kIOReturnError)

        for attempt in 0..<retryCount {
            do {
                try i2cWrite(packet: packet)
                return
            } catch let error as DDCError {
                lastError = error
                if attempt < retryCount - 1 { usleep(retrySleepTime) }
            }
        }

        throw lastError
    }

    // MARK: - EDID

    /// Reads EDID data for the display (via I2C on Apple Silicon; via IODisplay/I2C on Intel).
    /// Returns the EDID manufacturer/product/serial identifiers, or nil if the read fails.
    func readEDID() -> (vendorID: UInt32, productID: UInt32, serialNumber: UInt32)? {
        #if arch(arm64)
        // EDID lives at I2C slave address 0x50, starting at offset 0
        let edidAddress: UInt32 = 0x50
        var edidData = [UInt8](repeating: 0, count: 128)
        let result = edidData.withUnsafeMutableBufferPointer { buf in
            IOAVServiceLoader.readI2C(service: service, chipAddress: edidAddress,
                                      dataAddress: 0, buffer: buf.baseAddress!, size: 128)
        }
        guard result == kIOReturnSuccess else { return nil }
        return Self.parseEDID(edidData)
        #elseif arch(x86_64)
        // Prefer IORegistry IODisplayEDID (zero I2C overhead on Intel framebuffers)
        if let info = IODisplayCreateInfoDictionary(displayEntry, 0)?.takeRetainedValue() as? [String: Any],
           let rawData = info[kIODisplayEDIDKey] as? Data,
           let parsed = Self.parseEDID(Array(rawData)) {
            return parsed
        }
        // Fallback: read EDID over I2C at 7-bit address 0x50
        var connect: IOI2CConnectRef?
        guard IOI2CInterfaceOpen(i2cInterface, 0, &connect) == kIOReturnSuccess, let connect else {
            return nil
        }
        defer { _ = IOI2CInterfaceClose(connect, 0) }

        var offset: [UInt8] = [0x00]
        var edidData = [UInt8](repeating: 0, count: 128)
        var req = IOI2CRequest()
        req.commFlags = 0
        req.sendAddress = 0x50 << 1
        req.sendTransactionType = IOOptionBits(kIOI2CSimpleTransactionType)
        req.replyAddress = (0x50 << 1) | 1
        req.replyTransactionType = IOOptionBits(kIOI2CCombinedTransactionType)
        let kr = offset.withUnsafeMutableBufferPointer { sBuf in
            edidData.withUnsafeMutableBufferPointer { rBuf in
                req.sendBuffer = vm_address_t(bitPattern: sBuf.baseAddress)
                req.sendBytes = UInt32(sBuf.count)
                req.replyBuffer = vm_address_t(bitPattern: rBuf.baseAddress)
                req.replyBytes = UInt32(rBuf.count)
                return IOI2CSendRequest(connect, 0, &req)
            }
        }
        guard kr == kIOReturnSuccess, req.result == kIOReturnSuccess else { return nil }
        return Self.parseEDID(edidData)
        #else
        return nil
        #endif
    }

    static func parseEDID(_ edidData: [UInt8]) -> (vendorID: UInt32, productID: UInt32, serialNumber: UInt32)? {
        guard edidData.count >= 128 else { return nil }

        // Validate EDID header: 00 FF FF FF FF FF FF 00
        let expectedHeader: [UInt8] = [0x00, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x00]
        guard Array(edidData[0..<8]) == expectedHeader else { return nil }

        // Validate checksum (first 128 bytes should sum to 0 mod 256)
        let checksum: UInt8 = edidData[0..<128].reduce(0, &+)
        guard checksum == 0 else { return nil }

        // Manufacturer ID: bytes 8-9, big-endian (ISA PnP vendor code)
        let vendorID = UInt32(edidData[8]) << 8 | UInt32(edidData[9])

        // Product code: bytes 10-11, little-endian
        let productID = UInt32(edidData[10]) | UInt32(edidData[11]) << 8

        // Serial number: bytes 12-15, little-endian
        let serialNumber = UInt32(edidData[12]) | UInt32(edidData[13]) << 8
            | UInt32(edidData[14]) << 16 | UInt32(edidData[15]) << 24

        return (vendorID: vendorID, productID: productID, serialNumber: serialNumber)
    }

    // MARK: - Convenience

    /// Checks if this display supports audio volume control (VCP 0x62).
    func supportsAudioVolume() -> Bool {
        (try? readVCP(0x62)) != nil
    }

    /// Gets current audio volume (0-100).
    func getAudioVolume() throws -> (current: Int, max: Int) {
        let result = try readVCP(0x62)
        return (current: Int(result.current), max: Int(result.max))
    }

    /// Sets audio volume (clamped to 0-100).
    func setAudioVolume(_ volume: Int) throws {
        try writeVCP(0x62, value: UInt16(max(0, min(100, volume))))
    }

    // MARK: - Packet Helpers

    /// Checksum for outgoing packets: XOR of destination (0x6E) and source (0x51) with all data bytes.
    static func writeChecksum(_ data: [UInt8]) -> UInt8 {
        var checksum: UInt8 = 0x3F  // (0x37 << 1) ^ 0x51 = 0x6E ^ 0x51
        for byte in data { checksum ^= byte }
        return checksum
    }

    /// Checksum for validating display responses: initial value 0x50 per DDC/CI spec.
    static func responseChecksum(_ data: [UInt8]) -> UInt8 {
        var checksum: UInt8 = 0x50
        for byte in data { checksum ^= byte }
        return checksum
    }

    static func parseVCPResponse(_ reply: [UInt8], expectedCode: UInt8) throws -> (current: UInt16, max: UInt16) {
        // Response: [source, length, 0x02, result, code, type, max_h, max_l, cur_h, cur_l, checksum]
        guard reply.count >= 11 else { throw DDCError.invalidResponse }

        let expected = responseChecksum(Array(reply[0..<10]))
        guard reply[10] == expected else { throw DDCError.checksumMismatch }
        guard reply[3] == 0 else { throw DDCError.unsupportedVCP }
        guard reply[4] == expectedCode else { throw DDCError.invalidResponse }

        let maxValue = (UInt16(reply[6]) << 8) | UInt16(reply[7])
        let currentValue = (UInt16(reply[8]) << 8) | UInt16(reply[9])
        return (current: currentValue, max: maxValue)
    }
}

// MARK: - Display Discovery

extension DDCService {
    /// Finds external DDC-capable display entries in the IORegistry and creates DDCService instances.
    /// Returns pairs of (io_service_t entry, DDCService). Callers must IOObjectRelease each `entry`.
    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "Mikher", category: "DDCService")

    static func discoverServices() -> [(entry: io_service_t, service: DDCService)] {
        #if arch(arm64)
        return discoverAppleSiliconServices()
        #elseif arch(x86_64)
        return discoverIntelServices()
        #else
        return []
        #endif
    }

    #if arch(arm64)
    private static func discoverAppleSiliconServices() -> [(entry: io_service_t, service: DDCService)] {
        guard IOAVServiceLoader.ensureLoaded() else {
            logger.error("discoverServices: IOAVService APIs not available")
            return []
        }

        var iterator: io_iterator_t = 0
        let result = IOServiceGetMatchingServices(
            kIOMainPortDefault,
            IOServiceMatching("DCPAVServiceProxy"),
            &iterator
        )
        guard result == kIOReturnSuccess else {
            logger.error("discoverServices: IOServiceGetMatchingServices failed: \(result)")
            return []
        }
        defer { IOObjectRelease(iterator) }

        var services: [(entry: io_service_t, service: DDCService)] = []
        var entryCount = 0
        var entry = IOIteratorNext(iterator)
        while entry != 0 {
            entryCount += 1

            // Skip built-in displays — they don't support DDC
            let location = IORegistryEntryCreateCFProperty(entry, "Location" as CFString, kCFAllocatorDefault, 0)?
                .takeRetainedValue() as? String
            if location == "Embedded" {
                logger.debug("discoverServices: skipping embedded display (entry \(entryCount))")
                IOObjectRelease(entry)
                entry = IOIteratorNext(iterator)
                continue
            }

            if let avService = IOAVServiceLoader.createService(for: entry) {
                services.append((entry: entry, service: DDCService(service: avService)))
                logger.debug("discoverServices: created IOAVService for entry \(entryCount) (location: \(location ?? "unknown"))")
            } else {
                logger.debug("discoverServices: IOAVServiceCreateWithService failed for entry \(entryCount)")
                IOObjectRelease(entry)
            }
            entry = IOIteratorNext(iterator)
        }

        logger.info("discoverServices: \(entryCount) DCPAVServiceProxy entries, \(services.count) IOAVService(s) created")
        return services
    }
    #endif

    #if arch(x86_64)
    private static func discoverIntelServices() -> [(entry: io_service_t, service: DDCService)] {
        var iterator: io_iterator_t = 0
        let result = IOServiceGetMatchingServices(
            kIOMainPortDefault,
            IOServiceMatching("IOFramebuffer"),
            &iterator
        )
        guard result == kIOReturnSuccess else {
            logger.error("discoverServices: IOServiceGetMatchingServices(IOFramebuffer) failed: \(result)")
            return []
        }
        defer { IOObjectRelease(iterator) }

        var services: [(entry: io_service_t, service: DDCService)] = []
        var fbCount = 0
        var framebuffer = IOIteratorNext(iterator)
        while framebuffer != 0 {
            fbCount += 1
            defer { IOObjectRelease(framebuffer) }

            // Find an active non-builtin IODisplay child for this framebuffer.
            guard let displayEntry = findExternalDisplayChild(of: framebuffer) else {
                framebuffer = IOIteratorNext(iterator)
                continue
            }
            defer { IOObjectRelease(displayEntry) }

            var busCount: IOItemCount = 0
            guard IOFBGetI2CInterfaceCount(framebuffer, &busCount) == kIOReturnSuccess, busCount > 0 else {
                framebuffer = IOIteratorNext(iterator)
                continue
            }

            for bus in 0..<busCount {
                var i2cInterface: io_service_t = 0
                guard IOFBCopyI2CInterfaceForBus(framebuffer, IOOptionBits(bus), &i2cInterface) == kIOReturnSuccess,
                      i2cInterface != 0 else {
                    continue
                }
                defer { IOObjectRelease(i2cInterface) }

                IOObjectRetain(displayEntry)
                let service = DDCService(i2cInterface: i2cInterface, displayEntry: displayEntry)
                services.append((entry: displayEntry, service: service))
                logger.debug("discoverServices: created IOI2CInterface service for framebuffer \(fbCount) bus \(bus)")
            }

            framebuffer = IOIteratorNext(iterator)
        }

        logger.info("discoverServices: \(fbCount) IOFramebuffer entries, \(services.count) IOI2C bus(es) found")
        return services
    }

    private static func findExternalDisplayChild(of framebuffer: io_service_t) -> io_service_t? {
        var childIterator: io_iterator_t = 0
        guard IORegistryEntryGetChildIterator(framebuffer, kIOServicePlane, &childIterator) == kIOReturnSuccess else {
            return nil
        }
        defer { IOObjectRelease(childIterator) }

        var child = IOIteratorNext(childIterator)
        while child != 0 {
            if IOObjectConformsTo(child, "IODisplay") != 0 {
                // Built-in laptop panels conform to AppleBacklightDisplay or report Embedded location.
                let isBuiltIn = IOObjectConformsTo(child, "AppleBacklightDisplay") != 0
                let location = IORegistryEntryCreateCFProperty(child, "Location" as CFString, kCFAllocatorDefault, 0)?
                    .takeRetainedValue() as? String
                if !isBuiltIn && location != "Embedded" {
                    return child
                }
            }
            IOObjectRelease(child)
            child = IOIteratorNext(childIterator)
        }
        return nil
    }
    #endif
}

#endif
