# ietf-rfc-5746

Use this package when a TLS 1.2 client signals secure renegotiation and checks the server's answer. Start from `IETF.RFC.`5746`.Extension`, with `IETF.RFC.`5746`.Extension.check(_:clientVerifyData:serverVerifyData:)` for the answer and `IETF.RFC.`5746`.signalingCipherSuite` for the signalling suite. For the extension envelope and the ServerHello, use ietf-rfc-8446.

## Laws

- The renegotiation_info extension is type 0xFF01. Its body is a 1-byte length, then renegotiated_connection of at most 255 bytes.
- `IETF.RFC.`5746`.Extension.initial` has an empty renegotiated_connection, which a client sends in its first handshake. A client may send TLS_EMPTY_RENEGOTIATION_INFO_SCSV, 0x00FF, instead.
- The check of the server's answer gives false when the server sent no extension, so the server lacks secure renegotiation, and true when the answer holds the client's verify data followed by the server's. In a first handshake both are empty.
- Any other answer fails as a mismatch, whose alert is handshake_failure. A body that is cut short or has bytes left over fails with decode_error.
