package thrift4cj

/**
 * @brief Protocol-level exceptions for Thrift operations.
 * Represents various types of protocol errors that can occur during
 * message parsing, validation, and data processing.
 */
public class TProtocolException <: TException {
    public static let UNKNOWN: Int32 = 0
    public static let INVALID_DATA: Int32 = 1
    public static let NEGATIVE_SIZE: Int32 = 2
    public static let SIZE_LIMIT: Int32 = 3
    public static let BAD_VERSION: Int32 = 4
    public static let NOT_IMPLEMENTED: Int32 = 5
    public static let DEPTH_LIMIT: Int32 = 6

    protected var exceptionType: Int32 = UNKNOWN

    /**
     * @brief Creates a default TProtocolException with UNKNOWN type.
     */
    init() {
        super()
    }

    /**
     * @brief Creates a TProtocolException with the specified exception type.
     * @param exceptionType The type of exception (e.g., INVALID_DATA, BAD_VERSION)
     */
    init(exceptionType: Int32) {
        super()
        this.exceptionType = exceptionType
    }

    /**
     * @brief Creates a TProtocolException with type and message.
     * @param exceptionType The type of exception
     * @param message The error message
     */
    init(exceptionType: Int32, message: String) {
        super(message)
        this.exceptionType = exceptionType
    }

    /**
     * @brief Creates a TProtocolException with just a message (UNKNOWN type).
     * @param message The error message
     */
    public init(message: String) {
        super(message)
    }

    /**
     * @brief Gets the exception type code.
     * @return The exception type (one of the static constants)
     */
    public func getType(): Int32 {
        this.exceptionType
    }
}
