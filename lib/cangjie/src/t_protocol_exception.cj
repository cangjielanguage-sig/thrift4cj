package thrift4cj

/**
 * Protocol exceptions.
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

    init() {
        super()
    }

    init(exceptionType: Int32) {
        super()
        this.exceptionType = exceptionType
    }

    init(exceptionType: Int32, message: String) {
        super(message)
        this.exceptionType = exceptionType
    }

    public init(message: String) {
        super(message)
    }

    public func getType(): Int32 {
        this.exceptionType
    }
}
