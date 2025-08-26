package thrift4cj_tutorial

/**
 * Simple implementation of SharedService interface
 */
public class SharedServiceImpl <: SharedService {
    public init() {}
    
    public func getStruct(key: Int32): SharedStruct {
        // Create a simple SharedStruct with the given key and a default value
        let value = "Value for key ${key}"
        SharedStruct(key, Some(value))
    }
}
