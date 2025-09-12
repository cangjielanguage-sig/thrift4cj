package gen_test

import std.unittest.Configuration
import std.unittest.TestClass
import std.unittest.TestPackage
import std.unittest.TestSuite
import std.unittest.UnitTestCase
import std.unittest.assertEqual
import std.unittest.expectEqual
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Expect
import std.unittest.testmacro.Test
import std.unittest.testmacro.TestCase
import thrift4cj.TByteArrayTransport
import thrift4cj.TJSONProtocol
import thrift4cj.TList
import thrift4cj.TMap
import thrift4cj.TSet
import thrift4cj.UUID
import gen_test.keywords.* // cjlint-ignore !G.PKG.01 // Avoid using the wildcard '*' in the import declaration 'gen_test.consts'.

// cjlint-ignore -start !G.FUN.01 // The function is recommended to have no more than 50 lines of code.
@Test
class ExampleKeywordsTest {
    private var transport: TByteArrayTransport
    private var protocol: TJSONProtocol

    init() {
        transport = TByteArrayTransport()
        protocol = TJSONProtocol(transport)
    }

    @TestCase
    func testCJKeywordsEnum(): Unit {
        @Assert(Thrift_CJKeywords.findByValue(1), Some(Thrift_CJKeywords.`package`))
        @Assert(Thrift_CJKeywords.findByValue(5), Some(Thrift_CJKeywords.`func`))
        @Assert(Thrift_CJKeywords.findByValue(52), Some(Thrift_CJKeywords.`main`))
        @Assert(Thrift_CJKeywords.findByValue(999), None)
    }

    @TestCase
    func testBuiltinsEnum(): Unit {
        @Assert(Thrift_Builtins.findByValue(1), Some(Thrift_Builtins.`Int8`))
        @Assert(Thrift_Builtins.`UInt64`.rawValue, 9)
        @Assert(Thrift_Builtins.`This`.rawValue, 19)
    }

    @TestCase
    func testWordsRoundtripSubset(): Unit {
        // Fresh buffer
        transport.clear()
        // Given: populate a subset of fields with reserved-word names and built-ins
        let w = Thrift_Words()
        w.setPackage(10)
        w.setImport(20)
        w.setClass(30)
        w.setType(40)
        w.setThis(50)
        w.setSuper(60)
        w.setIf(70)
        w.setFor(80)
        w.setMatch(90)
        w.setMain(100)
        w.setInt8(1)
        w.setUInt64(9)
        w.setThis_78(19)

        // When
        w.write(protocol)
        let back = Thrift_Words.read(protocol)

        // Then (spot checks)
        @Assert(back.getPackage(), 10)
        @Assert(back.getClass(), 30)
        @Assert(back.getType(), 40)
        @Assert(back.getThis(), 50)
        @Assert(back.getInt8(), 1)
        @Assert(back.getUInt64(), 9)
        @Assert(back.getThis_78(), 19)
    }

    @TestCase
    func testKWCollectionsRoundtrip(): Unit {
        // Fresh buffer
        transport.clear()

        // Given
        let lstI = TList<Int32>([1, 2, 3])
        let lstS = TList<String>(["a", "b"])
        let setS = TSet<String>(["x", "y"])
        let setI = TSet<Int32>([7, 8])
        let mpSI = TMap<String, Int32>([("k1", 11), ("k2", 22)])
        let mpIS = TMap<Int32, String>([(1, "one"), (2, "two")])
        let enumList = TList<Thrift_CJKeywords>([Thrift_CJKeywords.`package`, Thrift_CJKeywords.`func`])
        let enumSet = TSet<Thrift_CJKeywords>([Thrift_CJKeywords.`main`, Thrift_CJKeywords.`class`])
        let enumMap = TMap<Thrift_CJKeywords, String>([(Thrift_CJKeywords.`return`, "ok")])

        let c = Thrift_KWCollections(lstI, lstS, setS, setI, mpSI, mpIS, Some(enumList), Some(enumSet), Some(enumMap))

        // When
        c.write(protocol)
        let back = Thrift_KWCollections.read(protocol)

        // Then
        @Assert(back.getFor().size, 3)
        @Assert(back.getReturn().size, 2)
        @Assert(back.getClass().size, 2)
        @Assert(back.getSuper().size, 2)
        @Assert(back.getElse().size, 2)
        @Assert(back.getTry().size, 2)
        @Expect(back.getMatch().isSome(), true)
        @Expect(back.getWhere().isSome(), true)
        @Expect(back.getCase().isSome(), true)
    }

    @TestCase
    func testServiceArgsRoundtrip(): Unit {
        // Fresh buffer
        transport.clear()

        // Given: Args for several Api methods, write/read and verify fields
        let mainArgs = Thrift_ApiMainArgs(1, 2, 3)
        mainArgs.write(protocol)
        let mainBack = Thrift_ApiMainArgs.read(protocol)
        @Assert(mainBack.getPublic(), 1)
        @Assert(mainBack.getPrivate(), 2)
        @Assert(mainBack.getProtected(), 3)

        let classArgs = Thrift_ApiClassArgs(7, 8, 9)
        classArgs.write(protocol)
        let classBack = Thrift_ApiClassArgs.read(protocol)
        @Assert(classBack.getInterface(), 7)
        @Assert(classBack.getFunc(), 8)
        @Assert(classBack.getMacro(), 9)

        let flowArgs = Thrift_ApiFlowArgs(4, 5, 6, 7)
        flowArgs.write(protocol)
        let flowBack = Thrift_ApiFlowArgs.read(protocol)
        @Assert(flowBack.getReturn(), 4)
        @Assert(flowBack.getBreak(), 5)
        @Assert(flowBack.getContinue(), 6)
        @Assert(flowBack.getThrow(), 7)
    }

    @TestCase
    func testMoreServiceArgsRoundtrip(): Unit {
        // Fresh buffer
        transport.clear()

        // control(if, else, while, for, do)
        let controlArgs = Thrift_ApiControlArgs(10, 11, 12, 13, 14)
        controlArgs.write(protocol)
        let controlBack = Thrift_ApiControlArgs.read(protocol)
        @Assert(controlBack.getIf(), 10)
        @Assert(controlBack.getElse(), 11)
        @Assert(controlBack.getWhile(), 12)
        @Assert(controlBack.getFor(), 13)
        @Assert(controlBack.getDo(), 14)

        // matchAll(match, case, where)
        let matchArgs = Thrift_ApiMatchAllArgs(21, 22, 23)
        matchArgs.write(protocol)
        let matchBack = Thrift_ApiMatchAllArgs.read(protocol)
        @Assert(matchBack.getMatch(), 21)
        @Assert(matchBack.getCase(), 22)
        @Assert(matchBack.getWhere(), 23)

        // modifiers(abstract, sealed, open, override, static)
        let modifiersArgs = Thrift_ApiModifiersArgs(31, 32, 33, 34, 35)
        modifiersArgs.write(protocol)
        let modifiersBack = Thrift_ApiModifiersArgs.read(protocol)
        @Assert(modifiersBack.getAbstract(), 31)
        @Assert(modifiersBack.getSealed(), 32)
        @Assert(modifiersBack.getOpen(), 33)
        @Assert(modifiersBack.getOverride(), 34)
        @Assert(modifiersBack.getStatic(), 35)

        // interop(foreign, unsafe, operator)
        let interopArgs = Thrift_ApiInteropArgs(41, 42, 43)
        interopArgs.write(protocol)
        let interopBack = Thrift_ApiInteropArgs.read(protocol)
        @Assert(interopBack.getForeign(), 41)
        @Assert(interopBack.getUnsafe(), 42)
        @Assert(interopBack.getOperator(), 43)

        // concur(spawn, synchronized)
        let concurArgs = Thrift_ApiConcurArgs(51, 52)
        concurArgs.write(protocol)
        let concurBack = Thrift_ApiConcurArgs.read(protocol)
        @Assert(concurBack.getSpawn(), 51)
        @Assert(concurBack.getSynchronized(), 52)

        // typing(is, as, in, with, extend, prop)
        let typingArgs = Thrift_ApiTypingArgs(61, 62, 63, 64, 65, 66)
        typingArgs.write(protocol)
        let typingBack = Thrift_ApiTypingArgs.read(protocol)
        @Assert(typingBack.getIs(), 61)
        @Assert(typingBack.getAs(), 62)
        @Assert(typingBack.getIn(), 63)
        @Assert(typingBack.getWith(), 64)
        @Assert(typingBack.getExtend(), 65)
        @Assert(typingBack.getProp(), 66)

        // vars(let, var, mut, inout)
        let varsArgs = Thrift_ApiVarsArgs(71, 72, 73, 74)
        varsArgs.write(protocol)
        let varsBack = Thrift_ApiVarsArgs.read(protocol)
        @Assert(varsBack.getLet(), 71)
        @Assert(varsBack.getVar(), 72)
        @Assert(varsBack.getMut(), 73)
        @Assert(varsBack.getInout(), 74)
    }

    @TestCase
    func testWordsGettersUniqueness(): Unit {
        // Fresh buffer
        transport.clear()
        // Given two fields differing only by case: this / This
        let w = Thrift_Words()
        w.setThis(123)
        w.setThis_78(456)
        w.write(protocol)
        let back = Thrift_Words.read(protocol)
        // Accessor names should be unique and map to correct fields
        @Assert(back.getThis(), 123)
        // Second accessor uses field id suffix per generator logic
        @Assert(back.getThis_78(), 456)
    }

    @TestCase
    func testExceptionRoundtrip(): Unit {
        // Fresh buffer
        transport.clear()

        let ex = Thrift_TryCatch("t", Some("c"), Some("f"))
        ex.write(protocol)
        let back = Thrift_TryCatch.read(protocol)
        @Assert(back.getTry(), "t")
        @Expect(back.getCatch().isSome(), true)
        @Expect(back.getFinally().isSome(), true)
    }
}
// cjlint-ignore -end !G.FUN.01
