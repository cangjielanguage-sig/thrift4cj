package thrift4cj

open class TException <: Exception {
    
    init() {
        super()
    }
    
    init(message: String) {
        super(message)
    }
}
