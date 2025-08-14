package thrift4cj

public interface TErrorCode {
    prop thriftErrorCode: Int64
}

public open class TError <: Exception {
    private var error: TErrorCode

    public init(error: TErrorCode, message!: String = String.empty) {
        super(message)
        this.error = error
    }
}
