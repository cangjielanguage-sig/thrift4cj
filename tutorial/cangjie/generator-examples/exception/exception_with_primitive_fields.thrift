namespace * exception_example

/**
 * An example of the exception with primitive fields
 */
exception ExceptionWithPrimitiveFields {
  /**
   * The error code indicating the type of failure
   * Range: 1-1000 for user errors, 1001+ for system errors
   */
  1: i32    ErrorCode = 42

  /**
   * Unique identifier for tracking the error across systems
   */
  2: uuid CorrelationId = '00000000-4444-CCCC-ffff-0123456789ab'
}
