package thrift4cj_tutorial

import thrift4cj.TSerializable
import thrift4cj.TProtocol
import thrift4cj.TException
import thrift4cj.TType
import thrift4cj.TField
import thrift4cj.TProtocolUtil

/**
 * SharedStruct class implementing TSerializable for Thrift serialization
 */
public class SharedStruct <: TSerializable<SharedStruct> {
    private static let STRUCT_DESC = "SharedStruct"
    private static let KEY_FIELD_DESC = TField("key", TType.I32, 1i16)
    private static let VALUE_FIELD_DESC = TField("value", TType.STRING, 2i16)
    
    public var key: Int32 = 0
    public var value: ?String = None
    
    // Default constructor
    public init() {}
    
    // Constructor with parameters
    public init(key: Int32, value: ?String) {
        this.key = key
        this.value = value
    }
    
    // Copy constructor
    public init(other: SharedStruct) {
        this.key = other.key
        this.value = other.value
    }
    
    // Deep copy method
    public func deepCopy(): SharedStruct {
        return SharedStruct(this)
    }
    
    // Clear method
    public func clear() {
        this.key = 0
        this.value = None
    }
    
    // Getter for key
    public func getKey(): Int32 {
        return this.key
    }
    
    // Setter for key
    public func setKey(key: Int32): SharedStruct {
        this.key = key
        return this
    }
    
    // Getter for value
    public func getValue(): ?String {
        return this.value
    }
    
    // Setter for value
    public func setValue(value: ?String): SharedStruct {
        this.value = value
        return this
    }
    
    // Check if key is set
    public func isSetKey(): Bool {
        return true // key is always set as it's a primitive type
    }
    
    // Check if value is set
    public func isSetValue(): Bool {
        return this.value.isSome()
    }
    
    // TSerializable implementation - static thriftType method
    public static func thriftType(): TType {
        TType.STRUCT
    }
    
    // TSerializable implementation - static read method
    public static func read(iprot: TProtocol): SharedStruct {
        let result = SharedStruct()
        iprot.readStructBegin()
        
        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            
            match (field.id) {
                case 1i16 =>  // KEY
                    if (field.fieldType == TType.I32) {
                        result.key = iprot.readInt32()
                    } else {
                        TProtocolUtil.skip(iprot, field.fieldType.toByte())
                    }
                case 2i16 =>  // VALUE
                    if (field.fieldType == TType.STRING) {
                        result.value = Some(iprot.readString())
                    } else {
                        TProtocolUtil.skip(iprot, field.fieldType.toByte())
                    }
                case _ => 
                    TProtocolUtil.skip(iprot, field.fieldType.toByte())
            }
            
            iprot.readFieldEnd()
        }
        
        iprot.readStructEnd()
        result.validate()
        result
    }
    
    // TSerializable implementation - write method
    public func write(oprot: TProtocol): Unit {
        this.validate()
        
        oprot.writeStructBegin(STRUCT_DESC)
        oprot.writeFieldBegin(KEY_FIELD_DESC)
        oprot.writeInt32(this.key)
        oprot.writeFieldEnd()
        
        if (let Some(value) <- this.value) {
            oprot.writeFieldBegin(VALUE_FIELD_DESC)
            oprot.writeString(value)
            oprot.writeFieldEnd()
        }
        
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }
    
    // Validation method
    public func validate() {
        // Check for required fields
        // In this case, key is always present (primitive type)
        // value can be None, so no validation needed
    }
    
    // toString method
    public func toString(): String {
        let sb = StringBuilder()
        sb.append("SharedStruct(")
        sb.append("key:")
        sb.append(this.key.toString())
        
        if (this.value.isSome()) {
            sb.append(", value:")
            if (let Some(strValue) <- this.value) {
                sb.append(strValue)
            }
        } else {
            sb.append(", value:None")
        }
        
        sb.append(")")
        sb.toString()
    }
    
    // // equals method
    // public func equals(other: ?SharedStruct): Bool {
    //     if (other == None) {
    //         return false
    //     }
        
    //     if (this === other) {
    //         return true
    //     }
        
    //     if (let Some(otherStruct) <- other) {
    //         if (this.key != otherStruct.key) {
    //             return false
    //         }
            
    //         if (this.isSetValue() != otherStruct.isSetValue()) {
    //             return false
    //         }
            
    //         if (this.isSetValue() && otherStruct.isSetValue()) {
    //             if (this.value != otherStruct.value) {
    //                 return false
    //             }
    //         }
            
    //         return true
    //     }
        
    //     return false
    // }
    
    // hashCode method
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.key)
        if (let Some(value) <- this.value) {
            hasher.write(value)
        }
        return hasher.finish()
    }
}
