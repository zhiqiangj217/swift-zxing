import CZXing
import Foundation

public enum BarcodeWriter {
    public static func encode(
        _ text: String,
        format: BarcodeFormat,
        options: WriterOptions = WriterOptions()
    ) throws -> ZXingImage {
        try encodePayload(Data(text.utf8), format: format, options: options, isText: true)
    }

    public static func encode(
        _ bytes: Data,
        format: BarcodeFormat,
        options: WriterOptions = WriterOptions()
    ) throws -> ZXingImage {
        try encodePayload(bytes, format: format, options: options, isText: false)
    }

    private static func encodePayload(
        _ payload: Data,
        format: BarcodeFormat,
        options: WriterOptions,
        isText: Bool
    ) throws -> ZXingImage {
        guard !payload.isEmpty else {
            throw ZXingError.invalidArgument("Barcode payload must not be empty.")
        }
        guard format != .none else {
            throw ZXingError.invalidArgument("A concrete barcode format is required.")
        }
        guard options.scale > 0 else {
            throw ZXingError.invalidArgument("Barcode scale must be greater than zero.")
        }
        if let level = options.errorCorrectionLevel, !(0...8).contains(level) {
            throw ZXingError.invalidArgument(
                "Error-correction level must be between 0 and 8."
            )
        }
        guard let length = Int32(exactly: payload.count),
              let scale = Int32(exactly: options.scale),
              let level = Int32(exactly: options.errorCorrectionLevel ?? -1) else {
            throw ZXingError.invalidArgument("Barcode input exceeds the ZXing size limit.")
        }

        let handle = payload.withUnsafeBytes { rawBytes -> OpaquePointer? in
            let bytes = rawBytes.bindMemory(to: UInt8.self).baseAddress
            if isText {
                return swift_zxing_encode_text(
                    bytes,
                    length,
                    format.rawValue,
                    level,
                    scale,
                    options.addQuietZone
                )
            }
            return swift_zxing_encode_bytes(
                bytes,
                length,
                format.rawValue,
                level,
                scale,
                options.addQuietZone
            )
        }
        guard let handle else {
            throw bridgeFailure(fallback: "ZXing could not encode the barcode payload.")
        }
        defer { swift_zxing_image_delete(handle) }

        let width = Int(swift_zxing_image_width(handle))
        let height = Int(swift_zxing_image_height(handle))
        guard let format = PixelFormat(rawValue: swift_zxing_image_format(handle)),
              width > 0,
              height > 0,
              let data = swift_zxing_image_data(handle) else {
            throw ZXingError.operationFailed("ZXing returned an invalid barcode image.")
        }

        let rowSize = width.multipliedReportingOverflow(by: format.defaultPixelStride)
        let byteCount = rowSize.partialValue.multipliedReportingOverflow(by: height)
        guard !rowSize.overflow, !byteCount.overflow else {
            throw ZXingError.operationFailed("Encoded barcode image exceeds the platform limit.")
        }
        return try ZXingImage(
            data: Data(bytes: data, count: byteCount.partialValue),
            width: width,
            height: height,
            rowStride: rowSize.partialValue,
            pixelStride: format.defaultPixelStride,
            format: format
        )
    }
}

public enum ZXingCore {
    public static var version: String {
        guard let value = swift_zxing_version() else { return "unknown" }
        return String(cString: value)
    }
}

func bridgeFailure(fallback: String) -> ZXingError {
    guard let message = swift_zxing_last_error() else {
        return .operationFailed(fallback)
    }
    return .operationFailed(String(cString: message))
}
