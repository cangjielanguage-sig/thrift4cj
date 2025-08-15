package thrift4cj

public interface TErrorCode {
    prop thriftErrorCode: Int64
}

public open class TError <: Exception {
    private var _errorCode: TErrorCode = ErrorCode.Unknown

    public mut prop errorCode: TErrorCode {
        get() {
            _errorCode
        }
        set(value) {
            _errorCode = value
        }
    }

    public init(errorCode: TErrorCode, message!: String = String.empty) {
        super(message)
        _errorCode = errorCode
    }
}
