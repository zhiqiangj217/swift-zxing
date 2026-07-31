public enum QRCodeErrorCorrectionLevel: Int, Sendable, Codable {
    case low = 1
    case medium = 3
    case quartile = 5
    case high = 7
}

public struct WriterOptions: Equatable, Sendable {
    public var errorCorrectionLevel: Int?
    public var scale: Int
    public var addQuietZone: Bool

    public init(
        errorCorrectionLevel: Int? = nil,
        scale: Int = 1,
        addQuietZone: Bool = true
    ) {
        self.errorCorrectionLevel = errorCorrectionLevel
        self.scale = scale
        self.addQuietZone = addQuietZone
    }

    public init(
        qrErrorCorrectionLevel: QRCodeErrorCorrectionLevel,
        scale: Int = 1,
        addQuietZone: Bool = true
    ) {
        self.init(
            errorCorrectionLevel: qrErrorCorrectionLevel.rawValue,
            scale: scale,
            addQuietZone: addQuietZone
        )
    }
}

public enum TextMode: Int32, Sendable, Codable {
    case plain = 0
    case eci = 1
    case humanReadable = 2
    case escaped = 3
    case hexadecimal = 4
    case hexadecimalECI = 5
}

public struct ReaderOptions: Equatable, Sendable {
    public var formats: [BarcodeFormat]
    public var tryHarder: Bool
    public var tryRotate: Bool
    public var tryInvert: Bool
    public var tryDownscale: Bool
    public var isPure: Bool
    public var returnErrors: Bool
    public var maximumNumberOfSymbols: Int
    public var textMode: TextMode

    public init(
        formats: [BarcodeFormat] = [],
        tryHarder: Bool = true,
        tryRotate: Bool = true,
        tryInvert: Bool = true,
        tryDownscale: Bool = true,
        isPure: Bool = false,
        returnErrors: Bool = false,
        maximumNumberOfSymbols: Int = 255,
        textMode: TextMode = .humanReadable
    ) {
        self.formats = formats
        self.tryHarder = tryHarder
        self.tryRotate = tryRotate
        self.tryInvert = tryInvert
        self.tryDownscale = tryDownscale
        self.isPure = isPure
        self.returnErrors = returnErrors
        self.maximumNumberOfSymbols = maximumNumberOfSymbols
        self.textMode = textMode
    }
}
