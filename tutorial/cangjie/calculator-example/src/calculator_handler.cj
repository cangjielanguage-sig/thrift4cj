package thrift4cj_tutorial

/**
 * CalculatorHandler implements the Calculator interface
 */
public class CalculatorHandler <: Calculator {
    public init() {}

    // SharedService implementation
    public func getStruct(key: Int32): SharedStruct {
        println("getStruct(${key}) called")
        SharedStruct(key, "Value for key ${key}")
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

    public func calculate(logid: Int32, w: Work): Int32 {
        println("calculate(${logid}, ${w.toString()})")

        // Get the operation from the Work object
        if (let Some(op) <- w.getOp()) {
            let num1 = w.getNum1()
            let num2 = w.getNum2()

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
                        let io = InvalidOperation(op.rawValue, "Cannot divide by 0")
                        throw io
                    }
                    let result = w.getNum1() / w.getNum2()
                    println("${num1} / ${num2} = ${result}")
                    result
                case _ =>
                    let io = InvalidOperation(op.rawValue, "Unknown operation")
                    throw io
            }
        } else {
            let io = InvalidOperation(0, "No operation specified")
            throw io
        }
    }

    public func zip(): Unit {
        // Simple zip implementation - just log that it was called
        println("zip() called")
    }
}
