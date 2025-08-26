package thrift4cj_tutorial

/**
 * Simple test to demonstrate the migrated Operation enum
 */
func testOperation(): Unit {
    // Test enum values
    let add = Operation.ADD()
    let subtract = Operation.SUBTRACT()
    let multiply = Operation.MULTIPLY()
    let divide = Operation.DIVIDE()
    
    println("Operation values:")
    println("ADD: ${add.getValue()} - ${add.toString()}")
    println("SUBTRACT: ${subtract.getValue()} - ${subtract.toString()}")
    println("MULTIPLY: ${multiply.getValue()} - ${multiply.toString()}")
    println("DIVIDE: ${divide.getValue()} - ${divide.toString()}")
    
    // Test findByValue
    println("\nTesting findByValue:")
    let foundAdd = Operation.findByValue(1)
    let foundSubtract = Operation.findByValue(2)
    let foundInvalid = Operation.findByValue(99)
    
    if (let Some(op) <- foundAdd) {
        println("Found ADD: ${op.toString()}")
    }
    
    if (let Some(op) <- foundSubtract) {
        println("Found SUBTRACT: ${op.toString()}")
    }
    
    if (foundInvalid == None) {
        println("Invalid value 99 returns None as expected")
    }
    
    // Test equality
    println("\nTesting equality:")
    let add2 = Operation.ADD()
    println("ADD == ADD: ${add.equals(add2)}")
    println("ADD == SUBTRACT: ${add.equals(subtract)}")
    
    // Test TEnum interface
    println("\nTesting TEnum interface:")
    println("Thrift type: ${Operation.thriftType()}")
    println("ADD rawValue: ${add.rawValue}")
    println("SUBTRACT rawValue: ${subtract.rawValue}")
    
    // Test that it can be assigned to TEnum variable
    let enumVar: TEnum = add
    println("Can assign to TEnum: ${enumVar.rawValue}")
}
