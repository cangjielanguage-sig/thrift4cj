package thrift4cj_tutorial

import thrift4cj.TEnum
import thrift4cj.TProtocol
import thrift4cj.TType

/**
 * Operation enum implementing TEnum for Thrift serialization
 */
public enum Operation <: TEnum<Operation> & Equatable<Operation> & Hashable & Comparable<Operation> {
    ADD | SUBTRACT | MULTIPLY | DIVIDE

    /**
     * Find the enum type by its integer value, as defined in the Thrift IDL.
     * @return None if the value is not found.
     */
    public static func findByValue(value: Int32): ?Operation {
        match (value) {
            case 1 => Some(ADD)
            case 2 => Some(SUBTRACT)
            case 3 => Some(MULTIPLY)
            case 4 => Some(DIVIDE)
            case _ => None
        }
    }

    // TEnum implementation
    public override prop rawValue: Int32 {
        get() {
            match (this) {
                case ADD => 1
                case SUBTRACT => 2
                case MULTIPLY => 3
                case DIVIDE => 4
            }
        }
    }

    // TSerializable implementation
    public static func thriftType(): TType {
        TType.I32
    }

    public static func read(proto: TProtocol): Operation {
        let value = proto.readInt32()
        match (findByValue(value)) {
            case Some(operation) => operation
            case None => throw Exception("Invalid Operation value: ${value}")
        }
    }

    public override func write(proto: TProtocol): Unit {
        proto.writeInt32(this.rawValue)
    }

    // toString method for debugging
    public func toString(): String {
        match (this.rawValue) {
            case 1 => "ADD"
            case 2 => "SUBTRACT"
            case 3 => "MULTIPLY"
            case 4 => "DIVIDE"
            case _ => "UNKNOWN(${this.rawValue})"
        }
    }

    public operator func ==(other: Operation): Bool {
        this.rawValue == other.rawValue
    }

    public operator func !=(other: Operation): Bool {
        this.rawValue != other.rawValue
    }

    // hashCode method
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.rawValue)
        hasher.finish()
    }

    public func compare(other: Operation): Ordering {
        this.rawValue.compare(other.rawValue)
    }
}
