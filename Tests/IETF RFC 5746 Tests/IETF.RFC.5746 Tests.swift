import Binary
import IETF_RFC_9846
import Testing

@testable import IETF_RFC_5746

enum `IETF.RFC.5746 Tests` {}

extension `IETF.RFC.5746 Tests` {
    @Suite
    struct `Extension` {
        @Test
        func `The initial extension is type 0xFF01 with an empty connection`() throws {
            let data = try IETF.RFC.`5746`.Extension.initial.extensionData
            #expect(data.bytes == [Byte(0xFF), Byte(0x01), Byte(0x00), Byte(0x01), Byte(0x00)])
            #expect(try IETF.RFC.`5746`.Extension(binary: data.data) == .initial)
        }

        @Test
        func `The signalling cipher suite is 0x00FF`() {
            #expect(IETF.RFC.`5746`.signalingCipherSuite == .init(rawValue: 0x00FF))
        }

        @Test
        func `The body is the length in one octet and then the connection`() throws {
            let connection = [Byte(1), Byte(2), Byte(3)]
            let value = try IETF.RFC.`5746`.Extension(renegotiatedConnection: connection)
            #expect(value.bytes == [Byte(3), Byte(1), Byte(2), Byte(3)])
            #expect(try IETF.RFC.`5746`.Extension(binary: value.bytes) == value)
        }

        @Test
        func `A connection holds at most 255 octets, what its length octet can say`() throws {
            let longest = Array(repeating: Byte(1), count: 255)
            let value = try IETF.RFC.`5746`.Extension(renegotiatedConnection: longest)
            #expect(value.bytes == [Byte(255)] + longest)
            #expect(throws: IETF.RFC.`5746`.Extension.Error.renegotiatedConnectionTooLong(256)) {
                try IETF.RFC.`5746`.Extension(renegotiatedConnection: longest + [Byte(1)])
            }
        }

        @Test
        func `A body that is short or long is refused`() {
            #expect(throws: IETF.RFC.`5746`.Extension.Error.truncated) {
                try IETF.RFC.`5746`.Extension(binary: [Byte]())
            }
            #expect(throws: IETF.RFC.`5746`.Extension.Error.truncated) {
                try IETF.RFC.`5746`.Extension(binary: [Byte(2), Byte(1)])
            }
            #expect(throws: IETF.RFC.`5746`.Extension.Error.trailingData(1)) {
                try IETF.RFC.`5746`.Extension(binary: [Byte(1), Byte(1), Byte(1)])
            }
        }

        @Test(arguments: [
            IETF.RFC.`5746`.Extension.Error.renegotiatedConnectionTooLong(256),
            .truncated,
            .trailingData(1),
        ])
        func `A malformed extension is answered with decode_error`(error: IETF.RFC.`5746`.Extension.Error) {
            #expect(error.alert == .decodeError)
        }
    }

    @Suite
    struct `Check of the server's answer` {
        @Test
        func `An empty answer to an initial handshake is secure`() throws {
            #expect(try IETF.RFC.`5746`.Extension.check(.initial) == true)
        }

        @Test
        func `No answer means the server lacks secure renegotiation`() throws {
            #expect(try IETF.RFC.`5746`.Extension.check(nil) == false)
        }

        @Test
        func `An answer that is not empty in an initial handshake fails with handshake_failure`() throws {
            let answer = try IETF.RFC.`5746`.Extension(renegotiatedConnection: [Byte(1)])
            #expect(throws: IETF.RFC.`5746`.Extension.Error.mismatch([Byte(1)])) {
                try IETF.RFC.`5746`.Extension.check(answer)
            }
            #expect(IETF.RFC.`5746`.Extension.Error.mismatch([]).alert == .handshakeFailure)
        }

        @Test
        func `A renegotiation answer holds both verify data`() throws {
            let client = Array(repeating: Byte(1), count: 12)
            let server = Array(repeating: Byte(2), count: 12)
            let answer = try IETF.RFC.`5746`.Extension(renegotiatedConnection: client + server)
            #expect(try IETF.RFC.`5746`.Extension.check(answer, clientVerifyData: client, serverVerifyData: server))
        }
    }
}
