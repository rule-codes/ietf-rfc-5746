public import Binary
public import IETF_RFC_8446

extension IETF.RFC.`5746` {
    @frozen public struct Extension: Sendable, Hashable {
        public let renegotiatedConnection: [Byte]

        public init(renegotiatedConnection: [Byte]) throws(Error) {
            guard renegotiatedConnection.count <= 0xFF else {
                throw .renegotiatedConnectionTooLong(renegotiatedConnection.count)
            }
            self.renegotiatedConnection = renegotiatedConnection
        }

        init(__unchecked: Void, renegotiatedConnection: [Byte]) {
            self.renegotiatedConnection = renegotiatedConnection
        }
    }
}

extension IETF.RFC.`5746`.Extension {
    public static let extensionType = IETF.RFC.`8446`.ExtensionType(rawValue: 0xFF01)

    public static let initial = Self(__unchecked: (), renegotiatedConnection: [])

    public var extensionData: IETF.RFC.`8446`.Extension.Data {
        get throws(IETF.RFC.`8446`.Extension.Data.Error) {
            try IETF.RFC.`8446`.Extension.Data(type: Self.extensionType, data: bytes)
        }
    }

    public static func check(
        _ answer: Self?,
        clientVerifyData: [Byte] = [],
        serverVerifyData: [Byte] = []
    ) throws(Error) -> Bool {
        guard let answer else { return false }
        let expected = clientVerifyData + serverVerifyData
        guard answer.renegotiatedConnection == expected else {
            throw .mismatch(answer.renegotiatedConnection)
        }
        return true
    }
}

extension IETF.RFC.`5746`.Extension: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(Byte(UInt8(truncatingIfNeeded: value.renegotiatedConnection.count)))
        buffer.append(contentsOf: value.renegotiatedConnection)
    }

    public init<Bytes: Swift.Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let body = Array(bytes)
        guard let first = body.first else { throw .truncated }
        let length = Int(first.underlying)
        guard body.count > length else { throw .truncated }
        let trailing = body.count - length
        guard trailing == 1 else { throw .trailingData(trailing - 1) }
        self.init(__unchecked: (), renegotiatedConnection: Array(body.dropFirst()))
    }
}
