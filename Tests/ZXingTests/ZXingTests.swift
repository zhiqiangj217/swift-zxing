import Foundation
import XCTest
@testable import ZXing

final class ZXingTests: XCTestCase {
    func testReportsVendoredCoreVersion() {
        XCTAssertEqual(ZXingCore.version, "3.1.1")
    }

    func testRelevantFormatsRoundTripThroughCore() throws {
        let formats: [BarcodeFormat] = [
            .qrCode,
            .code128,
            .pdf417,
            .aztec,
            .dataMatrix
        ]

        for format in formats {
            let image = try BarcodeWriter.encode(
                "ABC-12345",
                format: format,
                options: WriterOptions(scale: 4, addQuietZone: true)
            )
            let results = try BarcodeReader.read(
                image,
                options: ReaderOptions(formats: [format], textMode: .plain)
            )

            XCTAssertTrue(
                results.contains { $0.symbology == format && $0.text == "ABC-12345" },
                "Failed round trip for \(format)"
            )
        }
    }

    func testTextRoundTripPreservesEmbeddedNull() throws {
        let payload = "before\0after"
        let image = try BarcodeWriter.encode(
            payload,
            format: .qrCode,
            options: WriterOptions(
                qrErrorCorrectionLevel: .medium,
                scale: 4,
                addQuietZone: true
            )
        )
        let results = try BarcodeReader.read(
            image,
            options: ReaderOptions(formats: [.qrCode], textMode: .plain)
        )

        XCTAssertEqual(results.first?.text, payload)
    }

    func testBinaryRoundTripPreservesBytes() throws {
        let payload = Data([0x00, 0x01, 0x7F, 0x80, 0xFE, 0xFF])
        let image = try BarcodeWriter.encode(
            payload,
            format: .qrCode,
            options: WriterOptions(scale: 5, addQuietZone: true)
        )
        let results = try BarcodeReader.read(
            image,
            options: ReaderOptions(formats: [.qrCode], textMode: .plain)
        )

        XCTAssertEqual(results.first?.bytes, payload)
    }

    func testReadsRGBAImageWithPaddedRows() throws {
        let luminance = try BarcodeWriter.encode(
            "padded RGBA",
            format: .qrCode,
            options: WriterOptions(scale: 4, addQuietZone: true)
        )
        let rowStride = luminance.width * 4 + 12
        var rgba = Data(repeating: 0xFF, count: rowStride * luminance.height)
        luminance.data.withUnsafeBytes { sourceRaw in
            rgba.withUnsafeMutableBytes { destinationRaw in
                let source = sourceRaw.bindMemory(to: UInt8.self)
                let destination = destinationRaw.bindMemory(to: UInt8.self)
                for y in 0..<luminance.height {
                    for x in 0..<luminance.width {
                        let value = source[y * luminance.rowStride + x]
                        let offset = y * rowStride + x * 4
                        destination[offset] = value
                        destination[offset + 1] = value
                        destination[offset + 2] = value
                        destination[offset + 3] = 0xFF
                    }
                }
            }
        }
        let image = try ZXingImage(
            data: rgba,
            width: luminance.width,
            height: luminance.height,
            rowStride: rowStride,
            format: .rgba
        )

        let result = try XCTUnwrap(
            BarcodeReader.read(
                image,
                options: ReaderOptions(formats: [.qrCode], textMode: .plain)
            ).first
        )
        XCTAssertEqual(result.text, "padded RGBA")
        XCTAssertGreaterThan(result.position.boundingBox.width, 0)
        XCTAssertGreaterThan(result.position.boundingBox.height, 0)
    }

    func testReaderHonorsFormatFilter() throws {
        let image = try BarcodeWriter.encode(
            "format filter",
            format: .qrCode,
            options: WriterOptions(scale: 4, addQuietZone: true)
        )

        let results = try BarcodeReader.read(
            image,
            options: ReaderOptions(formats: [.code128], textMode: .plain)
        )
        XCTAssertTrue(results.isEmpty)
    }

    func testRejectsInconsistentImageLayout() {
        XCTAssertThrowsError(
            try ZXingImage(
                data: Data(repeating: 0, count: 12),
                width: 4,
                height: 4,
                rowStride: 3,
                format: .luminance
            )
        )
    }

    func testRejectsInvalidWriterOptionsBeforeCrossingBridge() {
        XCTAssertThrowsError(
            try BarcodeWriter.encode(
                "payload",
                format: .qrCode,
                options: WriterOptions(errorCorrectionLevel: 9)
            )
        )
    }
}
