package tutorial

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
import std.unittest.testmacro.Test
import std.unittest.testmacro.Assert
import std.unittest.testmacro.TestCase
import std.unittest.testmacro.Expect
import std.unittest.testmacro.ExpectThrows

@Test
class CalculatorHandlerTest {
    @TestCase
    func pingDoesNotThrow(): Unit {
        CalculatorHandler().ping()
    }

    @TestCase
    func zipDoesNotThrow(): Unit {
        CalculatorHandler().zip()
    }

    @TestCase
    func addReturnsSum(): Unit {
        let handler = CalculatorHandler()
        @Assert(9, handler.add(4, 5))
        @Assert(-1, handler.add(1, -2))
    }

    @TestCase
    func calculateAdd(): Unit {
        let handler = CalculatorHandler()
        let w = Thrift_Work()
        w.setOp(Thrift_Operation.ADD)
        w.setNum1(2)
        w.setNum2(3)
        @Assert(5, handler.calculate(1, w))
    }

    @TestCase
    func calculateSubtract(): Unit {
        let handler = CalculatorHandler()
        let w = Thrift_Work()
        w.setOp(Thrift_Operation.SUBTRACT)
        w.setNum1(7)
        w.setNum2(5)
        @Assert(2, handler.calculate(2, w))
    }

    @TestCase
    func calculateMultiply(): Unit {
        let handler = CalculatorHandler()
        let w = Thrift_Work()
        w.setOp(Thrift_Operation.MULTIPLY)
        w.setNum1(6)
        w.setNum2(7)
        @Assert(42, handler.calculate(3, w))
    }

    @TestCase
    func calculateDivide(): Unit {
        let handler = CalculatorHandler()
        let w = Thrift_Work()
        w.setOp(Thrift_Operation.DIVIDE)
        w.setNum1(42)
        w.setNum2(2)
        @Assert(21, handler.calculate(4, w))
    }

    @TestCase
    func calculateDivideByZeroThrowsInvalidOperation(): Unit {
        let handler = CalculatorHandler()
        let w = Thrift_Work()
        w.setOp(Thrift_Operation.DIVIDE)
        w.setNum1(1)
        w.setNum2(0)

        let exception = @ExpectThrows[Thrift_InvalidOperation]({ handler.calculate(5, w) })
        @Assert("Cannot divide by 0", exception.getOrThrow().getWhy())
    }

    // @TestCase
    // func calculateWithoutOpThrowsInvalidOperation(): Unit {
    //     let handler = CalculatorHandler()
    //     let w = Work()
    //     w.setOp(None)
    //     w.setNum1(1)
    //     w.setNum2(2)

    //     let exception = @ExpectThrows[InvalidOperation]({ handler.calculate(6, w) })
    //     @Assert("No operation specified", exception.getOrThrow().getWhy())
    // }
}
