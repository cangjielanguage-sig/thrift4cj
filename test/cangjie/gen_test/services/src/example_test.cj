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
import std.unittest.testmacro.BeforeEach
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import thrift4cj.Data
import thrift4cj.TByteArrayTransport
import thrift4cj.TJSONProtocol
import thrift4cj.TList
import thrift4cj.TMap
import thrift4cj.TSet
import thrift4cj.UUID
import gen_test.services.* // cjlint-ignore !G.PKG.01 // Avoid using the wildcard '*' in the import declaration 'gen_test.consts'.

// cjlint-ignore -start !G.FUN.01 // The function is recommended to have no more than 50 lines of code.
@Test
class ExampleServicesTest {
    private var transport: TByteArrayTransport
    private var protocol: TJSONProtocol

    public init() {
        transport = TByteArrayTransport()
        protocol = TJSONProtocol(transport)
    }

    @BeforeEach
    public func before(): Unit {
        transport.clear()
    }

    @TestCase
    func testGetProfileStructResult(): Unit {
        // Given: Profile in success
        let prof = Thrift_Profile(7, "Bob", Some(Thrift_Role.USER), Some(TList<Int32>([5, 7])),
            Some(TMap<String, String>([("k", "v")])))
        let res = Thrift_UserServiceGetProfileResult(Some(prof))
        // When
        res.write(protocol)
        let back = Thrift_UserServiceGetProfileResult.read(protocol)
        // Then
        @Expect(back.getSuccess().isSome(), true)
        if (let Some(p2) <- back.getSuccess()) {
            @Assert(p2.getId(), prof.getId())
            @Assert(p2.getName(), prof.getName())
        }
    }

    @TestCase
    func testLinkUserArgsRoundtrip(): Unit {
        let u = UUID("aaaaaaaa-bbbb-cccc-dddd-00000000aaa1")
        let args = Thrift_UserServiceLinkUserArgs(123, u)
        args.write(protocol)
        let back = Thrift_UserServiceLinkUserArgs.read(protocol)
        @Assert(back.getId(), 123)
        @Assert(u, back.getCorrelationId())
        // Equality and hash
        @Expect(args == back, true)
        @Assert(args.hashCode(), back.hashCode())
    }

    @TestCase
    func testLogActivityArgsRoundtrip(): Unit {
        let pts = TList<Int32>([1, 2, 3])
        let meta = TMap<String, String>([("a", "b")])
        let args = Thrift_UserServiceLogActivityArgs(9, pts, meta)
        args.write(protocol)
        let back = Thrift_UserServiceLogActivityArgs.read(protocol)
        @Assert(back.getId(), 9)
        @Assert(back.getPoints().size, 3)
        @Assert(back.getMeta().size, 1)
        @Expect(args == back, true)
    }

    @TestCase
    func testUploadAvatarArgsRoundtrip(): Unit {
        let args = Thrift_UserServiceUploadAvatarArgs(5, Data("RAW_IMAGE_BYTES"))
        args.write(protocol)
        let back = Thrift_UserServiceUploadAvatarArgs.read(protocol)
        @Assert(back.getId(), 5)
        @Assert(back.getImage(), Data("RAW_IMAGE_BYTES"))
        @Expect(args == back, true)
    }

    @TestCase
    func testInvalidateSessionsArgsRoundtrip(): Unit {
        let s = TSet<UUID>([UUID("aaaaaaaa-bbbb-cccc-dddd-0000000000c1")])
        let args = Thrift_UserServiceInvalidateSessionsArgs(s)
        args.write(protocol)
        let back = Thrift_UserServiceInvalidateSessionsArgs.read(protocol)
        @Assert(back.getSessionIds().size, 1)
        @Expect(args == back, true)
    }

    @TestCase
    func testComputeScoreArgsRoundtrip(): Unit {
        let marks = TList<Float64>([0.1, 0.2, 0.3])
        let args = Thrift_UserServiceComputeScoreArgs(marks)
        args.write(protocol)
        let back = Thrift_UserServiceComputeScoreArgs.read(protocol)
        @Assert(back.getMarks().size, 3)
        @Expect(args == back, true)
    }

    @TestCase
    func testCreateProfileArgsRoundtrip(): Unit {
        // Given
        let prof = Thrift_Profile(1, "Alice", Some(Thrift_Role.ADMIN), Some(TList<Int32>([10, 20])), None)
        let args = Thrift_UserServiceCreateProfileArgs(prof)

        // When
        args.write(protocol)
        let back = Thrift_UserServiceCreateProfileArgs.read(protocol)

        // Then (basic checks)
        @Expect(args.getP().isSome(), true)
        @Expect(back.getP().isSome(), true)
        if (let Some(p1) <- args.getP()) {
            if (let Some(p2) <- back.getP()) {
                @Assert(p1.getId(), p2.getId())
                @Assert(p1.getName(), p2.getName())
            }
        }
    }

    @TestCase
    func testUpdateProfileResultSuccess(): Unit {
        // Given
        let res = Thrift_UserServiceUpdateProfileResult(Some(true), None)

        // When
        res.write(protocol)
        let back = Thrift_UserServiceUpdateProfileResult.read(protocol)

        // Then
        @Expect(back.getSuccess().isSome(), true)
    }

    @TestCase
    func testUpdateProfileResultException(): Unit {
        // Given
        let err = Thrift_ServiceError(400, "bad request")
        let res = Thrift_UserServiceUpdateProfileResult(None, Some(err))

        // When
        res.write(protocol)
        let back = Thrift_UserServiceUpdateProfileResult.read(protocol)

        // Then
        @Expect(back.getErr().isSome(), true)
    }

    @TestCase
    func testOnewayNotifyClient(): Unit {
        // Given in-memory client
        let client = Thrift_UserServiceClient(protocol)

        // When: oneway, should not wait for response
        client.notify(123)

        // Then: buffer has written a frame
        @Expect(transport.getSize() > 0, true)
    }

    @TestCase
    func testLinkUserResultUUID(): Unit {
        // Given
        let u = UUID("aaaaaaaa-bbbb-cccc-dddd-000000000123")
        let res = Thrift_UserServiceLinkUserResult(Some(u))
        res.write(protocol)
        let back = Thrift_UserServiceLinkUserResult.read(protocol)
        @Expect(back.getSuccess().isSome(), true)
    }

    @TestCase
    func testUploadAvatarVoidResult(): Unit {
        let res = Thrift_UserServiceUploadAvatarResult()
        res.write(protocol)
        let back = Thrift_UserServiceUploadAvatarResult.read(protocol)
        @Expect(true, true)
    }

    @TestCase
    func testListSessionIdsContainerResult(): Unit {
        let ids = TList<UUID>(
            [UUID("aaaaaaaa-bbbb-cccc-dddd-000000000001"), UUID("aaaaaaaa-bbbb-cccc-dddd-000000000002")])
        let res = Thrift_UserServiceListSessionIdsResult(Some(ids))
        res.write(protocol)
        let back = Thrift_UserServiceListSessionIdsResult.read(protocol)
        @Expect(back.getSuccess().isSome(), true)
    }

    @TestCase
    func testGetUserKeysMapResult(): Unit {
        let keys = TMap<String, UUID>([("k1", UUID("aaaaaaaa-bbbb-cccc-dddd-0000000000aa"))])
        let res = Thrift_UserServiceGetUserKeysResult(Some(keys))
        res.write(protocol)
        let back = Thrift_UserServiceGetUserKeysResult.read(protocol)
        @Expect(back.getSuccess().isSome(), true)
    }

    @TestCase
    func testInvalidateSessionsSetResult(): Unit {
        let s = TSet<UUID>([UUID("aaaaaaaa-bbbb-cccc-dddd-0000000000bb")])
        let res = Thrift_UserServiceInvalidateSessionsResult(Some(s))
        res.write(protocol)
        let back = Thrift_UserServiceInvalidateSessionsResult.read(protocol)
        @Expect(back.getSuccess().isSome(), true)
    }

    @TestCase
    func testComputeScoreDoubleResult(): Unit {
        let res = Thrift_UserServiceComputeScoreResult(Some(0.75))
        res.write(protocol)
        let back = Thrift_UserServiceComputeScoreResult.read(protocol)
        @Expect(back.getSuccess().isSome(), true)
    }
}
