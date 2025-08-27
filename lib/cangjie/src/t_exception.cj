package thrift4cj

public open class TException <: Exception {
    public init() {
        super()
    }

    public init(message: String) {
        super(message)
    }
}
