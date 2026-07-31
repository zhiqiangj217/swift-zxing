import CZXing
import Foundation

public enum BarcodeReader {
    public static func read(
        _ image: ZXingImage,
        options: ReaderOptions = ReaderOptions()
    ) throws -> [Barcode] {
        guard (1...255).contains(options.maximumNumberOfSymbols) else {
            throw ZXingError.invalidArgument(
                "Maximum symbol count must be between 1 and 255."
            )
        }
        guard let length = Int32(exactly: image.data.count),
              let width = Int32(exactly: image.width),
              let height = Int32(exactly: image.height),
              let rowStride = Int32(exactly: image.rowStride),
              let pixelStride = Int32(exactly: image.pixelStride),
              let formatCount = Int32(exactly: options.formats.count),
              let maximumSymbols = Int32(exactly: options.maximumNumberOfSymbols) else {
            throw ZXingError.invalidArgument("Barcode image exceeds the ZXing size limit.")
        }

        let formats = options.formats.map(\.rawValue)
        let handle = image.data.withUnsafeBytes { rawBytes -> OpaquePointer? in
            formats.withUnsafeBufferPointer { formatBuffer in
                swift_zxing_read(
                    rawBytes.bindMemory(to: UInt8.self).baseAddress,
                    length,
                    width,
                    height,
                    rowStride,
                    pixelStride,
                    image.format.rawValue,
                    formatBuffer.baseAddress,
                    formatCount,
                    options.tryHarder,
                    options.tryRotate,
                    options.tryInvert,
                    options.tryDownscale,
                    options.isPure,
                    options.returnErrors,
                    maximumSymbols,
                    options.textMode.rawValue
                )
            }
        }
        guard let handle else {
            throw bridgeFailure(fallback: "ZXing could not read the barcode image.")
        }
        defer { swift_zxing_results_delete(handle) }

        let count = max(0, Int(swift_zxing_results_count(handle)))
        return (0..<count).map { decodeResult(handle, index: Int32($0)) }
    }

    private static func decodeResult(_ results: OpaquePointer, index: Int32) -> Barcode {
        let position = BarcodePosition(
            topLeft: point(results, index: index, corner: 0),
            topRight: point(results, index: index, corner: 1),
            bottomRight: point(results, index: index, corner: 2),
            bottomLeft: point(results, index: index, corner: 3)
        )
        let rawErrorType = swift_zxing_result_error_type(results, index)
        let decodingError: BarcodeDecodingError?
        if rawErrorType == 0 {
            decodingError = nil
        } else {
            decodingError = BarcodeDecodingError(
                kind: BarcodeErrorKind(rawValue: rawErrorType) ?? .unsupported,
                message: bridgeString(
                    swift_zxing_result_error_message(results, index),
                    length: swift_zxing_result_error_message_length(results, index)
                )
            )
        }

        return Barcode(
            format: BarcodeFormat(rawValue: swift_zxing_result_format(results, index)),
            symbology: BarcodeFormat(rawValue: swift_zxing_result_symbology(results, index)),
            text: bridgeString(
                swift_zxing_result_text(results, index),
                length: swift_zxing_result_text_length(results, index)
            ),
            bytes: bridgeData(
                swift_zxing_result_bytes(results, index),
                length: swift_zxing_result_bytes_length(results, index)
            ),
            position: position,
            orientation: Int(swift_zxing_result_orientation(results, index)),
            isMirrored: swift_zxing_result_is_mirrored(results, index),
            isInverted: swift_zxing_result_is_inverted(results, index),
            contentType: BarcodeContentType(
                rawValue: swift_zxing_result_content_type(results, index)
            ) ?? .unknownECI,
            symbologyIdentifier: bridgeString(
                swift_zxing_result_symbology_identifier(results, index),
                length: swift_zxing_result_symbology_identifier_length(results, index)
            ),
            error: decodingError
        )
    }

    private static func point(
        _ results: OpaquePointer,
        index: Int32,
        corner: Int32
    ) -> BarcodePoint {
        BarcodePoint(
            x: Int(swift_zxing_result_point_x(results, index, corner)),
            y: Int(swift_zxing_result_point_y(results, index, corner))
        )
    }
}

private func bridgeData(_ bytes: UnsafePointer<UInt8>?, length: Int32) -> Data {
    guard let bytes, length > 0 else { return Data() }
    return Data(bytes: bytes, count: Int(length))
}

private func bridgeString(_ bytes: UnsafePointer<UInt8>?, length: Int32) -> String {
    guard let bytes, length > 0 else { return "" }
    return String(
        decoding: UnsafeBufferPointer(start: bytes, count: Int(length)),
        as: UTF8.self
    )
}
