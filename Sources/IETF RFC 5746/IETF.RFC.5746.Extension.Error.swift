public import Binary
public import IETF_RFC_9846

extension IETF.RFC.`5746`.Extension {
    @frozen public enum Error: Swift.Error, Equatable {
        case renegotiatedConnectionTooLong(_ count: Int)

        case mismatch(_ renegotiatedConnection: [Byte])

        case truncated

        case trailingData(_ remaining: Int)
    }
}

extension IETF.RFC.`5746`.Extension.Error {
    public var alert: IETF.RFC.`9846`.Alert.Description {
        switch self {
        case .mismatch: .handshakeFailure
        case .renegotiatedConnectionTooLong, .truncated, .trailingData: .decodeError
        }
    }
}

extension IETF.RFC.`5746`.Extension.Error: Swift.Hashable {}
