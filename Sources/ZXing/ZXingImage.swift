import Foundation

public enum PixelFormat: UInt32, Sendable, Codable {
    case luminance = 0x01000000
    case luminanceAlpha = 0x02000000
    case rgb = 0x03000102
    case bgr = 0x03020100
    case rgba = 0x04000102
    case argb = 0x04010203
    case bgra = 0x04020100
    case abgr = 0x04030201

    public var defaultPixelStride: Int {
        Int(rawValue >> 24)
    }
}

public struct ZXingImage: Equatable, Sendable {
    public let data: Data
    public let width: Int
    public let height: Int
    public let rowStride: Int
    public let pixelStride: Int
    public let format: PixelFormat

    public init(
        data: Data,
        width: Int,
        height: Int,
        rowStride: Int? = nil,
        pixelStride: Int? = nil,
        format: PixelFormat
    ) throws {
        guard width > 0, height > 0 else {
            throw ZXingError.invalidArgument("Image width and height must be greater than zero.")
        }

        let resolvedPixelStride = pixelStride ?? format.defaultPixelStride
        guard resolvedPixelStride >= format.defaultPixelStride else {
            throw ZXingError.invalidArgument(
                "Image pixel stride is smaller than the selected pixel format."
            )
        }

        let minimumRow = width.multipliedReportingOverflow(by: resolvedPixelStride)
        guard !minimumRow.overflow else {
            throw ZXingError.invalidArgument("Image row size exceeds the platform limit.")
        }
        let resolvedRowStride = rowStride ?? minimumRow.partialValue
        guard resolvedRowStride >= minimumRow.partialValue else {
            throw ZXingError.invalidArgument("Image row stride is too small for its width.")
        }

        let minimumSize = resolvedRowStride.multipliedReportingOverflow(by: height)
        guard !minimumSize.overflow, data.count >= minimumSize.partialValue else {
            throw ZXingError.invalidArgument("Image data is smaller than its declared layout.")
        }

        self.data = data
        self.width = width
        self.height = height
        self.rowStride = resolvedRowStride
        self.pixelStride = resolvedPixelStride
        self.format = format
    }
}
