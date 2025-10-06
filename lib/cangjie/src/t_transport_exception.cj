package thrift4cj

/**
 * @brief Transport-level exceptions for Thrift operations.
 * Represents various types of transport errors that can occur during
 * network communication, I/O operations, and connection management.
 */
public open class TTransportException <: TException {
    public static let UNKNOWN: Int = 0
    public static let NOT_OPEN: Int = 1
    public static let ALREADY_OPEN: Int = 2
    public static let TIMED_OUT: Int = 3
    public static let END_OF_FILE: Int = 4
    public static let CORRUPTED_DATA: Int = 5
    public static let MESSAGE_SIZE_LIMIT: Int = 6

    protected var exceptionType: Int = UNKNOWN

    /**
     * @brief Creates a default TTransportException with UNKNOWN type.
     */
    init() {
        super()
    }

    /**
     * @brief Creates a TTransportException with the specified exception type.
     * @param exceptionType The type of exception (e.g., NOT_OPEN, TIMED_OUT)
     */
    init(exceptionType: Int) {
        super()
        this.exceptionType = exceptionType
    }

    /**
     * @brief Creates a TTransportException with type and message.
     * @param exceptionType The type of exception
     * @param message The error message
     */
    init(exceptionType: Int, message: String) {
        super(message)
        this.exceptionType = exceptionType
    }

    /**
     * @brief Creates a TTransportException with just a message (UNKNOWN type).
     * @param message The error message
     */
    init(message: String) {
        super(message)
    }

    /**
     * @brief Gets the exception type code.
     * @return The exception type (one of the static constants)
     */
    public func getType(): Int {
        return exceptionType
    }
}

/**
 * @brief HTTP-specific transport exception.
 * Specialized exception for HTTP transport layer errors.
 */
public class THTTPTransportException <: TTransportException {
    /**
     * @brief Creates an HTTP transport exception with the specified message.
     * @param message The error message describing the HTTP transport issue
     */
    init(message: String) {
        super(TTransportException.UNKNOWN, message)
    }
}
