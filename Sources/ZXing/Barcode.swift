import Foundation

public struct BarcodePoint: Equatable, Hashable, Sendable, Codable {
    public var x: Int
    public var y: Int

    public init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }
}

public struct BarcodePosition: Equatable, Sendable, Codable {
    public var topLeft: BarcodePoint
    public var topRight: BarcodePoint
    public var bottomRight: BarcodePoint
    public var bottomLeft: BarcodePoint

    public init(
        topLeft: BarcodePoint,
        topRight: BarcodePoint,
        bottomRight: BarcodePoint,
        bottomLeft: BarcodePoint
    ) {
        self.topLeft = topLeft
        self.topRight = topRight
        self.bottomRight = bottomRight
        self.bottomLeft = bottomLeft
    }

    public var points: [BarcodePoint] {
        [topLeft, topRight, bottomRight, bottomLeft]
    }

    public var boundingBox: BarcodeBounds {
        let xValues = points.map(\.x)
        let yValues = points.map(\.y)
        let minimumX = xValues.min() ?? 0
        let maximumX = xValues.max() ?? minimumX
        let minimumY = yValues.min() ?? 0
        let maximumY = yValues.max() ?? minimumY
        return BarcodeBounds(
            x: minimumX,
            y: minimumY,
            width: maximumX - minimumX + 1,
            height: maximumY - minimumY + 1
        )
    }
}

public struct BarcodeBounds: Equatable, Hashable, Sendable, Codable {
    public var x: Int
    public var y: Int
    public var width: Int
    public var height: Int

    public init(x: Int, y: Int, width: Int, height: Int) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    public var maxX: Int { x + width }
    public var maxY: Int { y + height }
}

public enum BarcodeContentType: Int32, Sendable, Codable {
    case text = 0
    case binary = 1
    case mixed = 2
    case gs1 = 3
    case iso15434 = 4
    case unknownECI = 5
}

public enum BarcodeErrorKind: Int32, Sendable, Codable {
    case format = 1
    case checksum = 2
    case unsupported = 3
}

public struct BarcodeDecodingError: Equatable, Sendable, Codable {
    public var kind: BarcodeErrorKind
    public var message: String

    public init(kind: BarcodeErrorKind, message: String) {
        self.kind = kind
        self.message = message
    }
}

public struct Barcode: Equatable, Sendable {
    public var format: BarcodeFormat
    public var symbology: BarcodeFormat
    public var text: String
    public var bytes: Data
    public var position: BarcodePosition
    public var orientation: Int
    public var isMirrored: Bool
    public var isInverted: Bool
    public var contentType: BarcodeContentType
    public var symbologyIdentifier: String
    public var error: BarcodeDecodingError?

    public init(
        format: BarcodeFormat,
        symbology: BarcodeFormat,
        text: String,
        bytes: Data,
        position: BarcodePosition,
        orientation: Int,
        isMirrored: Bool,
        isInverted: Bool,
        contentType: BarcodeContentType,
        symbologyIdentifier: String,
        error: BarcodeDecodingError?
    ) {
        self.format = format
        self.symbology = symbology
        self.text = text
        self.bytes = bytes
        self.position = position
        self.orientation = orientation
        self.isMirrored = isMirrored
        self.isInverted = isInverted
        self.contentType = contentType
        self.symbologyIdentifier = symbologyIdentifier
        self.error = error
    }
}
