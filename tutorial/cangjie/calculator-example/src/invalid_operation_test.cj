package thrift4cj_tutorial

/**
 * Simple test to demonstrate the migrated InvalidOperation exception
 */
func testInvalidOperation(): Unit {
    // Test creating InvalidOperation instances
    let exception1 = InvalidOperation(1, "Division by zero")
    let exception2 = InvalidOperation(2, "Invalid operation type")
    let exception3 = InvalidOperation("Custom error message")
    
    println("InvalidOperation instances:")
    println("Exception1: ${exception1.toString()}")
    println("Exception2: ${exception2.toString()}")
    println("Exception3: ${exception3.toString()}")
    
    // Test exception properties
    println("\nTesting exception properties:")
    println("Exception1 whatOp: ${exception1.getWhatOp()}")
    println("Exception1 why: ${exception1.getWhy()}")
    println("Exception1 message: ${exception1.message}")
    println("Exception2 whatOp: ${exception2.getWhatOp()}")
    println("Exception2 why: ${exception2.getWhy()}")
    
    // Test setters and getters
    println("\nTesting setters and getters:")
    exception1.setWhatOp(5)
    exception1.setWhy(Some("Modified reason"))
    println("Modified Exception1: ${exception1.toString()}")
    println("Exception1 isSetWhatOp: ${exception1.isSetWhatOp()}")
    println("Exception1 isSetWhy: ${exception1.isSetWhy()}")
    
    // Test deep copy
    println("\nTesting deep copy:")
    let exceptionCopy = exception1.deepCopy()
    println("Original: ${exception1.toString()}")
    println("Copy: ${exceptionCopy.toString()}")
    println("Are equal: ${exception1.equals(exceptionCopy)}")
    
    // Test equality
    println("\nTesting equality:")
    let exception1Modified = InvalidOperation(5, "Modified reason")
    println("Exception1 == Exception1Modified: ${exception1.equals(exception1Modified)}")
    println("Exception1 == Exception2: ${exception1.equals(exception2)}")
    
    // Test TSerializable interface
    println("\nTesting TSerializable interface:")
    println("Thrift type: ${InvalidOperation.thriftType()}")
    
    // Test clear functionality
    println("\nTesting clear functionality:")
    let exceptionToClear = InvalidOperation(10, "Will be cleared")
    println("Before clear: ${exceptionToClear.toString()}")
    exceptionToClear.clear()
    println("After clear: ${exceptionToClear.toString()}")
    
    // Test hashCode
    println("\nTesting hashCode:")
    println("Exception1 hashCode: ${exception1.hashCode()}")
    println("Exception2 hashCode: ${exception2.hashCode()}")
    println("ExceptionCopy hashCode: ${exceptionCopy.hashCode()}")
    println("Exception1 == ExceptionCopy hashCode: ${exception1.hashCode() == exceptionCopy.hashCode()}")
    
    // Test exception behavior
    println("\nTesting exception behavior:")
    println("Exception1 is TSerializable: ${exception1 is TSerializable<InvalidOperation>}")
}
