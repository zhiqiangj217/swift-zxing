public struct BarcodeFormat: RawRepresentable, Hashable, Sendable, Codable {
    public let rawValue: UInt32

    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }

    public static let none = BarcodeFormat(rawValue: 0x0000)
    public static let all = BarcodeFormat(rawValue: 0x2A2A)
    public static let allReadable = BarcodeFormat(rawValue: 0x722A)
    public static let allCreatable = BarcodeFormat(rawValue: 0x772A)
    public static let allLinear = BarcodeFormat(rawValue: 0x6C2A)
    public static let allMatrix = BarcodeFormat(rawValue: 0x6D2A)

    public static let codabar = BarcodeFormat(rawValue: 0x2046)
    public static let code39 = BarcodeFormat(rawValue: 0x2041)
    public static let code39Standard = BarcodeFormat(rawValue: 0x7341)
    public static let code39Extended = BarcodeFormat(rawValue: 0x6541)
    public static let code93 = BarcodeFormat(rawValue: 0x2047)
    public static let code128 = BarcodeFormat(rawValue: 0x2043)
    public static let itf = BarcodeFormat(rawValue: 0x2049)

    public static let dataBar = BarcodeFormat(rawValue: 0x2065)
    public static let dataBarOmnidirectional = BarcodeFormat(rawValue: 0x6F65)
    public static let dataBarStacked = BarcodeFormat(rawValue: 0x7365)
    public static let dataBarLimited = BarcodeFormat(rawValue: 0x6C65)
    public static let dataBarExpanded = BarcodeFormat(rawValue: 0x6565)
    public static let dataBarExpandedStacked = BarcodeFormat(rawValue: 0x4565)

    public static let eanUPC = BarcodeFormat(rawValue: 0x2045)
    public static let ean13 = BarcodeFormat(rawValue: 0x3145)
    public static let ean8 = BarcodeFormat(rawValue: 0x3845)
    public static let upca = BarcodeFormat(rawValue: 0x6145)
    public static let upce = BarcodeFormat(rawValue: 0x6545)

    public static let telepen = BarcodeFormat(rawValue: 0x2042)
    public static let telepenAlpha = BarcodeFormat(rawValue: 0x3042)
    public static let telepenNumeric = BarcodeFormat(rawValue: 0x3142)
    public static let dxFilmEdge = BarcodeFormat(rawValue: 0x7858)

    public static let pdf417 = BarcodeFormat(rawValue: 0x204C)
    public static let compactPDF417 = BarcodeFormat(rawValue: 0x634C)
    public static let microPDF417 = BarcodeFormat(rawValue: 0x6D4C)

    public static let aztec = BarcodeFormat(rawValue: 0x207A)
    public static let aztecCode = BarcodeFormat(rawValue: 0x637A)
    public static let aztecRune = BarcodeFormat(rawValue: 0x727A)

    public static let qrCode = BarcodeFormat(rawValue: 0x2051)
    public static let qrCodeModel1 = BarcodeFormat(rawValue: 0x3151)
    public static let qrCodeModel2 = BarcodeFormat(rawValue: 0x3251)
    public static let microQRCode = BarcodeFormat(rawValue: 0x6D51)
    public static let rmqrCode = BarcodeFormat(rawValue: 0x7251)

    public static let dataMatrix = BarcodeFormat(rawValue: 0x2064)
    public static let maxiCode = BarcodeFormat(rawValue: 0x2055)

    public static let creatableFormats: [BarcodeFormat] = [
        .aztec,
        .codabar,
        .code39,
        .code93,
        .code128,
        .dataMatrix,
        .ean8,
        .ean13,
        .itf,
        .pdf417,
        .qrCode,
        .upca,
        .upce
    ]

    public var name: String? {
        switch self {
        case .none: return "None"
        case .all: return "All"
        case .allReadable: return "All Readable"
        case .allCreatable: return "All Creatable"
        case .allLinear: return "All Linear"
        case .allMatrix: return "All Matrix"
        case .codabar: return "Codabar"
        case .code39: return "Code 39"
        case .code39Standard: return "Code 39 Standard"
        case .code39Extended: return "Code 39 Extended"
        case .code93: return "Code 93"
        case .code128: return "Code 128"
        case .itf: return "ITF"
        case .dataBar: return "DataBar"
        case .dataBarOmnidirectional: return "DataBar Omnidirectional"
        case .dataBarStacked: return "DataBar Stacked"
        case .dataBarLimited: return "DataBar Limited"
        case .dataBarExpanded: return "DataBar Expanded"
        case .dataBarExpandedStacked: return "DataBar Expanded Stacked"
        case .eanUPC: return "EAN/UPC"
        case .ean13: return "EAN-13"
        case .ean8: return "EAN-8"
        case .upca: return "UPC-A"
        case .upce: return "UPC-E"
        case .telepen: return "Telepen"
        case .telepenAlpha: return "Telepen Alpha"
        case .telepenNumeric: return "Telepen Numeric"
        case .dxFilmEdge: return "DX Film Edge"
        case .pdf417: return "PDF417"
        case .compactPDF417: return "Compact PDF417"
        case .microPDF417: return "Micro PDF417"
        case .aztec: return "Aztec"
        case .aztecCode: return "Aztec Code"
        case .aztecRune: return "Aztec Rune"
        case .qrCode: return "QR Code"
        case .qrCodeModel1: return "QR Code Model 1"
        case .qrCodeModel2: return "QR Code Model 2"
        case .microQRCode: return "Micro QR Code"
        case .rmqrCode: return "rMQR Code"
        case .dataMatrix: return "Data Matrix"
        case .maxiCode: return "MaxiCode"
        default: return nil
        }
    }
}

extension BarcodeFormat: CustomStringConvertible {
    public var description: String {
        name ?? "BarcodeFormat(0x\(String(rawValue, radix: 16, uppercase: true)))"
    }
}
