#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_5746
    import IETF_RFC_9846
    import Testing

    extension Allocations {
        @Test
        func `IETF.RFC.5746.Extension.extensionData writes the extension`() {
            Self.record("IETF.RFC.`5746`.Extension.extensionData", expected: 1) {
                do throws(IETF.RFC.`9846`.Extension.Data.Error) {
                    Benchmark.consume(try IETF.RFC.`5746`.Extension.initial.extensionData)
                } catch {}
            }
        }
    }
#endif
