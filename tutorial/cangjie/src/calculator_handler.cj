package tutorial

/**
 * CalculatorHandler implements the Calculator interface
 */
public class CalculatorHandler <: Thrift_Calculator {
    public init() {}

    // SharedService implementation
    public func getStruct(key: Int32): Thrift_SharedStruct {
        println("getStruct(${key}) called")
        Thrift_SharedStruct(key, "Value for key ${key}")
    }

    // Calculator methods
    public func ping(): Unit {
        // Simple ping implementation - just log that it was called
        println("ping() called")
    }

    public func add(num1: Int32, num2: Int32): Int32 {
        let result = num1 + num2
        println("add(${num1}, ${num2}) = ${result}")
        result
    }

    public func calculate(logid: Int32, w: Thrift_Work): Int32 {
        println("calculate(${logid}, ${w.toString()})")

        // Get the operation from the Work object
        let num1 = w.getNum1()
        let num2 = w.getNum2()
        let op = w.getOp()

        match (op.rawValue) {
            case 1 => // ADD
                let result = num1 + num2
                println("${num1} + ${num2} = ${result}")
                result
            case 2 => // SUBTRACT
                let result = num1 - num2
                println("${num1} - ${num2} = ${result}")
                result
            case 3 => // MULTIPLY
                let result = num1 * num2
                println("${num1} * ${num2} = ${result}")
                result
            case 4 => // DIVIDE
                if (w.getNum2() == 0) {
                    let io = Thrift_InvalidOperation(op.rawValue, "Cannot divide by 0")
                    throw io
                }
                let result = w.getNum1() / w.getNum2()
                println("${num1} / ${num2} = ${result}")
                result
            case _ =>
                let io = Thrift_InvalidOperation(op.rawValue, "Unknown operation")
                throw io
        }
    }

    public func zip(): Unit {
        // Simple zip implementation - just log that it was called
        println("zip() called")
    }
}
