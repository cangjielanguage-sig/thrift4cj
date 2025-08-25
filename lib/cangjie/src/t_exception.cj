package thrift4cj

public open class TException <: Exception {
    init() {
        super()
    }

    init(message: String) {
        super(message)
    }
}
