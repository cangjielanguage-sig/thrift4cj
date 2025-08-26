package thrift4cj_tutorial

/**
 * Simple test to demonstrate the migrated Work class
 */
func testWork(): Unit {
    // Test creating Work instances
    let work1 = Work(10, 20, Operation.ADD())
    let work2 = Work(5, 15, Operation.MULTIPLY())
    let work3 = Work(100, 200, Operation.SUBTRACT())
    
    println("Work instances:")
    println("Work1: ${work1.toString()}")
    println("Work2: ${work2.toString()}")
    println("Work3: ${work3.toString()}")
    
    // Test setters and getters
    println("\nTesting setters and getters:")
    work1.setComment(Some("Addition operation"))
    work2.setComment(Some("Multiplication operation"))
    
    println("Work1 comment: ${work1.getComment()}")
    println("Work2 comment: ${work2.getComment()}")
    println("Work1 num1: ${work1.getNum1()}")
    println("Work1 num2: ${work1.getNum2()}")
    println("Work1 op: ${work1.getOp()}")
    
    // Test deep copy
    println("\nTesting deep copy:")
    let workCopy = work1.deepCopy()
    println("Original: ${work1.toString()}")
    println("Copy: ${workCopy.toString()}")
    println("Are equal: ${work1.equals(workCopy)}")
    
    // Test equality
    println("\nTesting equality:")
    let work1Modified = Work(10, 20, Operation.ADD())
    work1Modified.setComment(Some("Addition operation"))
    println("Work1 == Work1Modified: ${work1.equals(work1Modified)}")
    println("Work1 == Work2: ${work1.equals(work2)}")
    
    // Test TSerializable interface
    println("\nTesting TSerializable interface:")
    println("Thrift type: ${Work.thriftType()}")
    println("Work1 isSetOp: ${work1.isSetOp()}")
    println("Work1 isSetComment: ${work1.isSetComment()}")
    
    // Test clear functionality
    println("\nTesting clear functionality:")
    let workToClear = Work(1, 2, Operation.DIVIDE())
    workToClear.setComment(Some("Will be cleared"))
    println("Before clear: ${workToClear.toString()}")
    workToClear.clear()
    println("After clear: ${workToClear.toString()}")
    
    // Test hashCode
    println("\nTesting hashCode:")
    println("Work1 hashCode: ${work1.hashCode()}")
    println("Work2 hashCode: ${work2.hashCode()}")
    println("WorkCopy hashCode: ${workCopy.hashCode()}")
    println("Work1 == WorkCopy hashCode: ${work1.hashCode() == workCopy.hashCode()}")
}
