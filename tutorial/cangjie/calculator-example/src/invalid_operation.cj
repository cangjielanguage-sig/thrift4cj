package thrift4cj_tutorial

import thrift4cj.TSerializable
import thrift4cj.TProtocol
import thrift4cj.TType
import thrift4cj.TField
import thrift4cj.TProtocolUtil

/**
 * InvalidOperation exception implementing TSerializable for Thrift serialization
 * Migrated from Java Thrift InvalidOperation class
 */
public class InvalidOperation <: TSerializable<InvalidOperation> {
    public var whatOp: Int32 = 0
    public var why: ?String = None
    public var message: String = ""

    public init() {
        // Default constructor
    }

    public init(whatOp: Int32, why: String) {
        this.whatOp = whatOp
        this.why = Some(why)
        this.message = "Invalid operation: ${whatOp} - ${why}"
    }

    public init(message: String) {
        this.message = message
    }

    public init(other: InvalidOperation) {
        this.whatOp = other.whatOp
        this.message = other.message
        if (other.isSetWhy()) {
            if (let Some(otherWhy) <- other.why) {
                this.why = Some(otherWhy)
            }
        }
    }

    public func deepCopy(): InvalidOperation {
        InvalidOperation(this)
    }

    public func clear(): Unit {
        this.whatOp = 0
        this.why = None
        this.message = ""
    }

    // Getters and setters
    public func getWhatOp(): Int32 {
        return this.whatOp
    }

    public func setWhatOp(whatOp: Int32): InvalidOperation {
        this.whatOp = whatOp
        return this
    }

    public func unsetWhatOp(): Unit {
        this.whatOp = 0
    }

    public func isSetWhatOp(): Bool {
        return this.whatOp != 0
    }

    public func getWhy(): ?String {
        return this.why
    }

    public func setWhy(why: ?String): InvalidOperation {
        this.why = why
        return this
    }

    public func unsetWhy(): Unit {
        this.why = None
    }

    public func isSetWhy(): Bool {
        return this.why.isSome()
    }

    // TSerializable implementation
    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(iprot: TProtocol): InvalidOperation {
        let result = InvalidOperation()
        iprot.readStructBegin()

        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }

            match (field.id) {
                case 1i16 =>
                    if (field.fieldType == TType.I32) {
                        result.whatOp = iprot.readInt32()
                    } else {
                        TProtocolUtil.skip(iprot, field.fieldType.toByte())
                    }
                case 2i16 =>
                    if (field.fieldType == TType.STRING) {
                        result.why = Some(iprot.readString())
                    } else {
                        TProtocolUtil.skip(iprot, field.fieldType.toByte())
                    }
                case _ => TProtocolUtil.skip(iprot, field.fieldType.toByte())
            }

            iprot.readFieldEnd()
        }

        iprot.readStructEnd()
        result.validate()
        result
    }

    public func write(oprot: TProtocol): Unit {
        this.validate()

        oprot.writeStructBegin("InvalidOperation")
        oprot.writeFieldBegin(TField("whatOp", TType.I32, 1i16))
        oprot.writeInt32(this.whatOp)
        oprot.writeFieldEnd()
        if (this.why.isSome()) {
            if (let Some(whyValue) <- this.why) {
                oprot.writeFieldBegin(TField("why", TType.STRING, 2i16))
                oprot.writeString(whyValue)
                oprot.writeFieldEnd()
            }
        }
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }

    public func validate(): Unit {
        // No validation needed for primitive types
        // why is optional
    }

    public func toString(): String {
        let sb = StringBuilder()
        sb.append("InvalidOperation(")
        sb.append("whatOp:")
        sb.append(this.whatOp.toString())
        sb.append(", why:")
        if (this.why.isSome()) {
            if (let Some(whyValue) <- this.why) {
                sb.append(whyValue)
            } else {
                sb.append("null")
            }
        } else {
            sb.append("null")
        }
        sb.append(")")
        sb.toString()
    }

    public func equals(other: InvalidOperation): Bool {
        if (refEq(this, other)) {
            return true
        }

        if (this.whatOp != other.whatOp) {
            return false
        }

        if (this.isSetWhy() != other.isSetWhy()) {
            return false
        }

        if (this.isSetWhy() && other.isSetWhy()) {
            if (let Some(thisWhy) <- this.why) {
                if (let Some(otherWhy) <- other.why) {
                    if (thisWhy != otherWhy) {
                        return false
                    }
                } else {
                    return false
                }
            } else {
                if (other.why.isSome()) {
                    return false
                }
            }
        }

        true
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.whatOp)
        
        if (this.why.isSome()) {
            if (let Some(whyValue) <- this.why) {
                hasher.write(whyValue.hashCode())
            }
        }
        
        hasher.finish()
    }
}
