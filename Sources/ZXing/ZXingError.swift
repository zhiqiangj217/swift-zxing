import Foundation

public enum ZXingError: Error, Equatable, Sendable {
    case invalidArgument(String)
    case operationFailed(String)
}

extension ZXingError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .invalidArgument(let message), .operationFailed(let message):
            return message
        }
    }
}

extension ZXingError: CustomStringConvertible {
    public var description: String {
        errorDescription ?? "Unknown ZXing error."
    }
}
