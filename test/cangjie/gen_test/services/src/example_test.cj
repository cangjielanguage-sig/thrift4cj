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
        let prof = Profile(7, "Bob", Some(Role.USER), Some(TList<Int32>([5, 7])),
            Some(TMap<String, String>([("k", "v")])))
        let res = GetProfileResult(Some(prof))
        // When
        res.write(protocol)
        let back = GetProfileResult.read(protocol)
        // Then
        @Expect(back.getSuccess().isSome(), true)
        if (let Some(p2) <- back.getSuccess()) {
            @Assert(p2.id, prof.id)
            @Assert(p2.name, prof.name)
        }
    }

    @TestCase
    func testLinkUserArgsRoundtrip(): Unit {
        let u = UUID("aaaaaaaa-bbbb-cccc-dddd-00000000aaa1")
        let args = LinkUserArgs(123, u)
        args.write(protocol)
        let back = LinkUserArgs.read(protocol)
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
        let args = LogActivityArgs(9, pts, meta)
        args.write(protocol)
        let back = LogActivityArgs.read(protocol)
        @Assert(back.getId(), 9)
        @Assert(back.getPoints().size, 3)
        @Assert(back.getMeta().size, 1)
        @Expect(args == back, true)
    }

    @TestCase
    func testUploadAvatarArgsRoundtrip(): Unit {
        let args = UploadAvatarArgs(5, Data("RAW_IMAGE_BYTES"))
        args.write(protocol)
        let back = UploadAvatarArgs.read(protocol)
        @Assert(back.getId(), 5)
        @Assert(back.getImage(), Data("RAW_IMAGE_BYTES"))
        @Expect(args == back, true)
    }

    @TestCase
    func testInvalidateSessionsArgsRoundtrip(): Unit {
        let s = TSet<UUID>([UUID("aaaaaaaa-bbbb-cccc-dddd-0000000000c1")])
        let args = InvalidateSessionsArgs(s)
        args.write(protocol)
        let back = InvalidateSessionsArgs.read(protocol)
        @Assert(back.getSessionIds().size, 1)
        @Expect(args == back, true)
    }

    @TestCase
    func testComputeScoreArgsRoundtrip(): Unit {
        let marks = TList<Float64>([0.1, 0.2, 0.3])
        let args = ComputeScoreArgs(marks)
        args.write(protocol)
        let back = ComputeScoreArgs.read(protocol)
        @Assert(back.getMarks().size, 3)
        @Expect(args == back, true)
    }

    @TestCase
    func testCreateProfileArgsRoundtrip(): Unit {
        // Given
        let prof = Profile(1, "Alice", Some(Role.ADMIN), Some(TList<Int32>([10, 20])), None)
        let args = CreateProfileArgs(prof)

        // When
        args.write(protocol)
        let back = CreateProfileArgs.read(protocol)

        // Then (basic checks)
        @Expect(args.getP().isSome(), true)
        @Expect(back.getP().isSome(), true)
        if (let Some(p1) <- args.getP()) {
            if (let Some(p2) <- back.getP()) {
                @Assert(p1.id, p2.id)
                @Assert(p1.name, p2.name)
            }
        }
    }

    @TestCase
    func testUpdateProfileResultSuccess(): Unit {
        // Given
        let res = UpdateProfileResult(Some(true), None)

        // When
        res.write(protocol)
        let back = UpdateProfileResult.read(protocol)

        // Then
        @Expect(back.getSuccess().isSome(), true)
    }

    @TestCase
    func testUpdateProfileResultException(): Unit {
        // Given
        let err = ServiceError(400, "bad request")
        let res = UpdateProfileResult(None, Some(err))

        // When
        res.write(protocol)
        let back = UpdateProfileResult.read(protocol)

        // Then
        @Expect(back.getErr().isSome(), true)
    }

    @TestCase
    func testOnewayNotifyClient(): Unit {
        // Given in-memory client
        let client = UserServiceClient(protocol)

        // When: oneway, should not wait for response
        client.notify(123)

        // Then: buffer has written a frame
        @Expect(transport.getSize() > 0, true)
    }

    @TestCase
    func testLinkUserResultUUID(): Unit {
        // Given
        let u = UUID("aaaaaaaa-bbbb-cccc-dddd-000000000123")
        let res = LinkUserResult(Some(u))
        res.write(protocol)
        let back = LinkUserResult.read(protocol)
        @Expect(back.getSuccess().isSome(), true)
    }

    @TestCase
    func testUploadAvatarVoidResult(): Unit {
        let res = UploadAvatarResult()
        res.write(protocol)
        let back = UploadAvatarResult.read(protocol)
        @Expect(true, true)
    }

    @TestCase
    func testListSessionIdsContainerResult(): Unit {
        let ids = TList<UUID>(
            [UUID("aaaaaaaa-bbbb-cccc-dddd-000000000001"), UUID("aaaaaaaa-bbbb-cccc-dddd-000000000002")])
        let res = ListSessionIdsResult(Some(ids))
        res.write(protocol)
        let back = ListSessionIdsResult.read(protocol)
        @Expect(back.getSuccess().isSome(), true)
    }

    @TestCase
    func testGetUserKeysMapResult(): Unit {
        let keys = TMap<String, UUID>([("k1", UUID("aaaaaaaa-bbbb-cccc-dddd-0000000000aa"))])
        let res = GetUserKeysResult(Some(keys))
        res.write(protocol)
        let back = GetUserKeysResult.read(protocol)
        @Expect(back.getSuccess().isSome(), true)
    }

    @TestCase
    func testInvalidateSessionsSetResult(): Unit {
        let s = TSet<UUID>([UUID("aaaaaaaa-bbbb-cccc-dddd-0000000000bb")])
        let res = InvalidateSessionsResult(Some(s))
        res.write(protocol)
        let back = InvalidateSessionsResult.read(protocol)
        @Expect(back.getSuccess().isSome(), true)
    }

    @TestCase
    func testComputeScoreDoubleResult(): Unit {
        let res = ComputeScoreResult(Some(0.75))
        res.write(protocol)
        let back = ComputeScoreResult.read(protocol)
        @Expect(back.getSuccess().isSome(), true)
    }
}
