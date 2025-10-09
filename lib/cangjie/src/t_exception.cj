package thrift4cj

/**
 * @brief Base exception class for Thrift operations
 * This class serves as the base exception for all Thrift-related errors.
 * It extends the standard Exception class and provides constructors
 * for both parameterless and message-based exception creation.
 */
public open class TException <: Exception {
    /**
     * @brief Creates a new TException without a message
     */
    public init() {
        super()
    }

    /**
     * @brief Creates a new TException with a message
     * @param message The error message describing the exception
     */
    public init(message: String) {
        super(message)
    }
}
