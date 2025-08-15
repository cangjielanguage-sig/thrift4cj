package thrift4cj

public enum ErrorCode <: TErrorCode {
    | Unknown
    | NotOpen
    | AlreadyOpen
    | TimedOut
    | EndOfFile
    | NegativeSize
    | SizeLimit(Int64, Int64)

    public prop thriftErrorCode: Int64 {
        get() {
            match (this) {
                case Unknown => 0
                case NotOpen => 1
                case AlreadyOpen => 2
                case TimedOut => 3
                case EndOfFile => 4
                case NegativeSize => 5
                case SizeLimit(_, _) => 6
            }
        }
    }

    public prop description: String {
        get() {
            match (this) {
                case Unknown => "Unknown TTransportError"
                case NotOpen => "Not Open"
                case AlreadyOpen => "Already Open"
                case TimedOut => "Timed Out"
                case EndOfFile => "End Of File"
                case NegativeSize => "Negative Size"
                case SizeLimit(limit, got) => "Message exceeds size limit of ${limit} (received ${got})"
            }
        }
    }
}

public class TTransportError <: TError {
    init(errorCode!: ?ErrorCode, message!: ?String = None) {
        super(errorCode ?? ErrorCode.Unknown, message: message ?? String.empty)
    }
}

public enum HTTPErrorCode <: TErrorCode {
    | InvalidResponse
    | InvalidStatus(Int64)
    | Authentication

    public prop description: String {
        get() {
            match (this) {
                case InvalidResponse => "Invalid HTTP Response"
                case InvalidStatus(status) => "Invalid HTTP Status Code ${status}"
                case Authentication => "Authentication Error"
            }
        }
    }

    public prop thriftErrorCode: Int64 {
        get() {
            0
        }
    }
}

public class THTTPTransportError <: TError {
    init(errorCode!: ?HTTPErrorCode, message!: ?String = None) {
        super(errorCode ?? HTTPErrorCode.InvalidResponse, message: message ?? String.empty)
    }
}
