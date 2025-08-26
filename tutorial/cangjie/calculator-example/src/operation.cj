package thrift4cj_tutorial

import thrift4cj.TEnum
import thrift4cj.TProtocol
import thrift4cj.TType

/**
 * Operation enum implementing TEnum for Thrift serialization
 * Migrated from Java Thrift enum
 */
public class Operation <: TEnum {
    // Private constructor - enums are singleton instances
    private let value: Int32
    
    private init(value: Int32) {
        this.value = value
    }
    
    // Static factory methods for enum values
    public static func ADD(): Operation {
        Operation(1)
    }
    
    public static func SUBTRACT(): Operation {
        Operation(2)
    }
    
    public static func MULTIPLY(): Operation {
        Operation(3)
    }
    
    public static func DIVIDE(): Operation {
        Operation(4)
    }
    
    /**
     * Get the integer value of this enum value, as defined in the Thrift IDL.
     */
    public func getValue(): Int32 {
        return this.value
    }
    
    /**
     * Find the enum type by its integer value, as defined in the Thrift IDL.
     * @return None if the value is not found.
     */
    public static func findByValue(value: Int32): ?Operation {
        match (value) {
            case 1 => Some(ADD())
            case 2 => Some(SUBTRACT())
            case 3 => Some(MULTIPLY())
            case 4 => Some(DIVIDE())
            case _ => None
        }
    }
    
    // TEnum implementation
    public override prop rawValue: Int32 {
        get() {
            this.value
        }
    }
    
    // TSerializable implementation
    public static func thriftType(): TType {
        TType.I32
    }
    
    public static func read(proto: TProtocol): TEnum {
        let value = proto.readInt32()
        match (findByValue(value)) {
            case Some(operation) => operation
            case None => throw Exception("Invalid Operation value: ${value}")
        }
    }
    
    public override func write(proto: TProtocol): Unit {
        proto.writeInt32(this.value)
    }
    
    // toString method for debugging
    public func toString(): String {
        match (this.value) {
            case 1 => "ADD"
            case 2 => "SUBTRACT"
            case 3 => "MULTIPLY"
            case 4 => "DIVIDE"
            case _ => "UNKNOWN(${this.value})"
        }
    }
    
    // equals method
    public func equals(other: Operation): Bool {
        if (refEq(this, other)) {
            return true
        }
        this.value == other.value
    }
    
    // hashCode method
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.value)
        hasher.finish()
    }
}
