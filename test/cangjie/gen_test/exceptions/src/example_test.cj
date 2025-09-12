package gen_test

import std.unittest.AssertException
import std.unittest.AssertIntermediateException
import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectCaughtUnexpectedE
import std.unittest.expectEqual
import std.unittest.failExpect
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import thrift4cj.Data
import thrift4cj.TBinaryProtocol
import thrift4cj.TByteArrayTransport
import thrift4cj.TList
import thrift4cj.TMap
import thrift4cj.TSet
import thrift4cj.UUID
import thrift4cj.TProtocolException
import gen_test.exceptions.* // cjlint-ignore !G.PKG.01 // Avoid using the wildcard '*' in the import declaration 'gen_test.consts'.

// cjlint-ignore -start !G.FUN.01 // The function is recommended to have no more than 50 lines of code.
@Test
class ExampleExceptionsTest {
    private var byteArrayTransport: TByteArrayTransport
    private var binaryProtocol: TBinaryProtocol

    init() {
        byteArrayTransport = TByteArrayTransport()
        binaryProtocol = TBinaryProtocol(byteArrayTransport)
    }

    @TestCase
    func testExceptionsRoundtrip(): Unit {
        // Given
        let maintenance = Thrift_MaintenanceModeError()
        let ctx = Thrift_RequestContext("ping-service", "GET /health", None, None)
        let minimal = Thrift_ServiceError(
            true,
            None,
            Int8(1),
            None,
            Int16(0),
            None,
            Int32(200),
            None,
            Int64(1700000000000),
            None,
            0.0,
            None,
            "OK",
            None,
            Data("b"),
            None,
            UUID("00000000-0000-0000-0000-000000000000"),
            None,
            Thrift_ErrorCategory.INTERNAL,
            None,
            ctx,
            None,
            TList<Int32>([200]),
            None,
            TSet<String>(["healthcheck"]),
            None,
            TMap<String, Int32>([("attempt", 1)]),
            None,
            TList<Thrift_RequestContext>([ctx]),
            None,
            TSet<Thrift_ErrorCategory>([Thrift_ErrorCategory.INTERNAL]),
            None,
            TMap<String, Thrift_RequestContext>([("/health", ctx)]),
            None,
            TMap<Thrift_ErrorCategory, Int32>([(Thrift_ErrorCategory.INTERNAL, 1)]),
            None
        )

        // When
        maintenance.write(binaryProtocol)
        minimal.write(binaryProtocol)

        // Then
        let emptyReadBack = Thrift_MaintenanceModeError.read(binaryProtocol)
        let minimalReadBack = Thrift_ServiceError.read(binaryProtocol)

        @Expect(true, emptyReadBack == maintenance)
        @Expect(true, minimalReadBack == minimal)
    }

    @TestCase
    func testServiceErrorRoundtripAllFields(): Unit {
        // reset buffer
        byteArrayTransport.clear()

        // Given
        let ctx = Thrift_RequestContext(
            "user-service",
            "GET /v1/users/42",
            Some("/v1/users/42"),
            Some(TMap<String, String>([("X-Trace", "abc"), ("User-Agent", "test")]))
        )
        let lastCtx = Thrift_RequestContext(
            "user-service",
            "POST /v1/users",
            Some("/v1/users"),
            Some(TMap<String, String>([("Content-Type", "application/json")]))
        )

        let callChain = TList<Thrift_RequestContext>([ctx, lastCtx])
        let plannedChain = TList<Thrift_RequestContext>([ctx])
        let relatedIds = TList<Int32>([101, 202, 303])
        let hintedIds = TList<Int32>([404])
        let tags = TSet<String>(["hot-path", "beta-user"])
        let labels = TSet<String>(["notify-oncall"])
        let metrics = TMap<String, Int32>([("retries", 2), ("attempt", 1)])
        let extraMetrics = TMap<String, Int32>([("cache_hits", 5)])
        let observed = TSet<Thrift_ErrorCategory>([Thrift_ErrorCategory.INTERNAL, Thrift_ErrorCategory.DEPENDENCY])
        let expected = TSet<Thrift_ErrorCategory>([Thrift_ErrorCategory.RATE_LIMIT])
        let endpointContext = TMap<String, Thrift_RequestContext>([("/v1/users/42", ctx)])
        let altEndpointContext = TMap<String, Thrift_RequestContext>([("/v1/users", lastCtx)])
        let categoryToCount = TMap<Thrift_ErrorCategory, Int32>(
            [(Thrift_ErrorCategory.INTERNAL, 10), (Thrift_ErrorCategory.DEPENDENCY, 3)])
        let historicalCategoryCount = TMap<Thrift_ErrorCategory, Int32>([(Thrift_ErrorCategory.RATE_LIMIT, 7)])

        let corr = UUID("aaaaaaaa-bbbb-cccc-dddd-000000000001")
        let req = UUID("aaaaaaaa-bbbb-cccc-dddd-000000000002")

        let err = Thrift_ServiceError(
            true,
            Some(true),
            Int8(5),
            Some(Int8(7)),
            Int16(1),
            Some(Int16(2)),
            Int32(1234),
            Some(Int32(503)),
            Int64(1700000000000),
            Some(Int64(1500)),
            0.9,
            Some(0.5),
            "Failed to fetch user",
            Some("Downstream dependency timed out"),
            Data("diag"),
            Some(Data("debug")),
            corr,
            Some(req),
            Thrift_ErrorCategory.DEPENDENCY,
            Some(Thrift_ErrorCategory.RATE_LIMIT),
            ctx,
            Some(lastCtx),
            relatedIds,
            Some(hintedIds),
            tags,
            Some(labels),
            metrics,
            Some(extraMetrics),
            callChain,
            Some(plannedChain),
            observed,
            Some(expected),
            endpointContext,
            Some(altEndpointContext),
            categoryToCount,
            Some(historicalCategoryCount)
        )

        // When
        err.write(binaryProtocol)
        let back = Thrift_ServiceError.read(binaryProtocol)

        // Then
        @Expect(true, err == back)
    }

    @TestCase
    func testServiceErrorRoundtripRequiredOnly(): Unit {
        // reset buffer
        byteArrayTransport.clear()

        // Given required-only fields
        let ctx = Thrift_RequestContext("auth-service", "POST /v1/login", None, None)
        let err = Thrift_ServiceError(
            false,
            None,
            Int8(1),
            None,
            Int16(0),
            None,
            Int32(401),
            None,
            Int64(1700000000100),
            None,
            0.1,
            None,
            "Authentication failed",
            None,
            Data("d"),
            None,
            UUID("00000000-0000-0000-0000-000000000101"),
            None,
            Thrift_ErrorCategory.AUTHENTICATION,
            None,
            ctx,
            None,
            TList<Int32>([401]),
            None,
            TSet<String>(["user-facing"]),
            None,
            TMap<String, Int32>([("attempt", 1)]),
            None,
            TList<Thrift_RequestContext>([ctx]),
            None,
            TSet<Thrift_ErrorCategory>([Thrift_ErrorCategory.AUTHENTICATION]),
            None,
            TMap<String, Thrift_RequestContext>([("/v1/login", ctx)]),
            None,
            TMap<Thrift_ErrorCategory, Int32>([(Thrift_ErrorCategory.AUTHENTICATION, 1)]),
            None
        )

        // When
        err.write(binaryProtocol)
        let back = Thrift_ServiceError.read(binaryProtocol)

        // Then
        @Expect(true, err == back)
    }

    @TestCase
    func testServiceErrorInequalityOnChange(): Unit {
        // reset buffer
        byteArrayTransport.clear()

        let ctx = Thrift_RequestContext("search-service", "GET /v1/search", None, None)
        let base = Thrift_ServiceError(
            true,
            None,
            Int8(2),
            None,
            Int16(0),
            None,
            Int32(404),
            None,
            Int64(1700000000200),
            None,
            0.2,
            None,
            "Not found",
            None,
            Data("d"),
            None,
            UUID("00000000-0000-0000-0000-000000000201"),
            None,
            Thrift_ErrorCategory.NOT_FOUND,
            None,
            ctx,
            None,
            TList<Int32>([404]),
            None,
            TSet<String>(["client-visible"]),
            None,
            TMap<String, Int32>([("attempt", 1)]),
            None,
            TList<Thrift_RequestContext>([ctx]),
            None,
            TSet<Thrift_ErrorCategory>([Thrift_ErrorCategory.NOT_FOUND]),
            None,
            TMap<String, Thrift_RequestContext>([("/v1/search", ctx)]),
            None,
            TMap<Thrift_ErrorCategory, Int32>([(Thrift_ErrorCategory.NOT_FOUND, 1)]),
            None
        )

        var changed = Thrift_ServiceError(base)
        changed.setSeverity(Int8(3))
        @Expect(false, base == changed)
    }

    @TestCase
    func testServiceErrorThrowsOnMissingRequired(): Unit {
        // reset buffer
        byteArrayTransport.clear()

        // Write an empty ServiceError struct (no required fields)
        binaryProtocol.writeStructBegin("ServiceError")
        binaryProtocol.writeFieldStop()
        binaryProtocol.writeStructEnd()

        // Reading must throw due to missing 'retryable'
        let e = @ExpectThrows[TProtocolException]({ Thrift_ServiceError.read(binaryProtocol) })
        @Assert("Required field 'f_retryable' is missing", e.getOrThrow().message)
    }

    @TestCase
    func testServiceErrorBinaryContent(): Unit {
        // reset buffer
        byteArrayTransport.clear()

        let ctx = Thrift_RequestContext("blob-service", "GET /v1/blob/42", None, None)
        let err = Thrift_ServiceError(
            true,
            None,
            Int8(1),
            None,
            Int16(0),
            None,
            Int32(500),
            None,
            Int64(1700001234567),
            None,
            0.7,
            None,
            "Binary roundtrip",
            None,
            Data("Διαγνωστικά-данные-数据-データ-💾"),
            Some(Data("Отладка-🔧-line1\nline2")),
            UUID("aaaaaaaa-bbbb-cccc-dddd-00000000babe"),
            None,
            Thrift_ErrorCategory.INTERNAL,
            None,
            ctx,
            None,
            TList<Int32>([1]),
            None,
            TSet<String>(["bin"]),
            None,
            TMap<String, Int32>([("k", 1)]),
            None,
            TList<Thrift_RequestContext>([ctx]),
            None,
            TSet<Thrift_ErrorCategory>([Thrift_ErrorCategory.INTERNAL]),
            None,
            TMap<String, Thrift_RequestContext>([("/v1/blob/42", ctx)]),
            None,
            TMap<Thrift_ErrorCategory, Int32>([(Thrift_ErrorCategory.INTERNAL, 1)]),
            None
        )

        err.write(binaryProtocol)
        let back = Thrift_ServiceError.read(binaryProtocol)
        @Expect(true, err == back)
    }

    @TestCase
    func testServiceErrorDeepCopyAndHash(): Unit {
        // reset buffer
        byteArrayTransport.clear()

        let ctx = Thrift_RequestContext("auth-service", "POST /v1/login", None, None)
        var err = Thrift_ServiceError(
            false,
            None,
            Int8(2),
            None,
            Int16(0),
            None,
            Int32(401),
            None,
            Int64(1700000000100),
            None,
            0.1,
            None,
            "Authentication failed",
            None,
            Data("diag"),
            None,
            UUID("00000000-0000-0000-0000-000000000101"),
            None,
            Thrift_ErrorCategory.AUTHENTICATION,
            None,
            ctx,
            None,
            TList<Int32>([401]),
            None,
            TSet<String>(["user-facing"]),
            None,
            TMap<String, Int32>([("attempt", 1)]),
            None,
            TList<Thrift_RequestContext>([ctx]),
            None,
            TSet<Thrift_ErrorCategory>([Thrift_ErrorCategory.AUTHENTICATION]),
            None,
            TMap<String, Thrift_RequestContext>([("/v1/login", ctx)]),
            None,
            TMap<Thrift_ErrorCategory, Int32>([(Thrift_ErrorCategory.AUTHENTICATION, 1)]),
            None
        )

        let copy = err.deepCopy()
        @Expect(true, copy == err)
        let hCopy = copy.hashCode()
        let hOrig = err.hashCode()
        @Assert(hCopy, hOrig)

        // Mutate original and check inequality and hash change
        err.setSeverity(Int8(42))
        @Expect(false, copy == err)
        @Expect(false, hCopy == err.hashCode())
    }
}
// cjlint-ignore -end !G.FUN.01
