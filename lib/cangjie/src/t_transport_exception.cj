package thrift4cj

public open class TTransportException <: TException {
    public static let UNKNOWN: Int = 0
    public static let NOT_OPEN: Int = 1
    public static let ALREADY_OPEN: Int = 2
    public static let TIMED_OUT: Int = 3
    public static let END_OF_FILE: Int = 4
    public static let CORRUPTED_DATA: Int = 5
    public static let MESSAGE_SIZE_LIMIT: Int = 6

    protected var exceptionType: Int = UNKNOWN

    init() {
        super()
    }

    init(exceptionType: Int) {
        super()
        this.exceptionType = exceptionType
    }

    init(exceptionType: Int, message: String) {
        super(message)
        this.exceptionType = exceptionType
    }

    init(message: String) {
        super(message)
    }

    public func getType(): Int {
        return exceptionType
    }
}

public class THTTPTransportException <: TTransportException {
    init(message: String) {
        super(TTransportException.UNKNOWN, message)
    }
}
