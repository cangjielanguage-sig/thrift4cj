package thrift4cj_tutorial

import thrift4cj.TSerializable
import thrift4cj.TProtocol
import thrift4cj.TType
import thrift4cj.TField
import thrift4cj.TProtocolUtil

/**
 * Work class implementing TSerializable for Thrift serialization
 * Migrated from Java Thrift Work class
 */
public class Work <: TSerializable<Work> {
    public var num1: Int32 = 0
    public var num2: Int32 = 0
    public var op: ?Operation = None
    public var comment: ?String = None

    public init() {}

    public init(num1: Int32, num2: Int32, op: Operation) {
        this.num1 = num1
        this.num2 = num2
        this.op = Some(op)
    }

    public init(other: Work) {
        this.num1 = other.num1
        this.num2 = other.num2
        if (other.isSetOp()) {
            if (let Some(otherOp) <- other.op) {
                this.op = Some(otherOp)
            }
        }
        if (other.isSetComment()) {
            if (let Some(otherComment) <- other.comment) {
                this.comment = Some(otherComment)
            }
        }
    }

    public func deepCopy(): Work {
        Work(this)
    }

    public func clear(): Unit {
        this.num1 = 0
        this.num2 = 0
        this.op = None
        this.comment = None
    }

    // Getters and setters
    public func getNum1(): Int32 {
        return this.num1
    }

    public func setNum1(num1: Int32): Work {
        this.num1 = num1
        return this
    }

    public func getNum2(): Int32 {
        return this.num2
    }

    public func setNum2(num2: Int32): Work {
        this.num2 = num2
        return this
    }

    public func getOp(): ?Operation {
        return this.op
    }

    public func setOp(op: ?Operation): Work {
        this.op = op
        return this
    }

    public func unsetOp(): Unit {
        this.op = None
    }

    public func isSetOp(): Bool {
        return this.op.isSome()
    }

    public func getComment(): ?String {
        return this.comment
    }

    public func setComment(comment: ?String): Work {
        this.comment = comment
        return this
    }

    public func unsetComment(): Unit {
        this.comment = None
    }

    public func isSetComment(): Bool {
        return this.comment.isSome()
    }

    // TSerializable implementation
    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(iprot: TProtocol): Work {
        let result = Work()
        iprot.readStructBegin()

        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }

            match (field.id) {
                case 1i16 =>
                    if (field.fieldType == TType.I32) {
                        result.num1 = iprot.readInt32()
                    } else {
                        TProtocolUtil.skip(iprot, field.fieldType.toByte())
                    }
                case 2i16 =>
                    if (field.fieldType == TType.I32) {
                        result.num2 = iprot.readInt32()
                    } else {
                        TProtocolUtil.skip(iprot, field.fieldType.toByte())
                    }
                case 3i16 =>
                    if (field.fieldType == TType.I32) {
                        let opValue = iprot.readInt32()
                        result.op = Operation.findByValue(opValue)
                    } else {
                        TProtocolUtil.skip(iprot, field.fieldType.toByte())
                    }
                case 4i16 =>
                    if (field.fieldType == TType.STRING) {
                        result.comment = Some(iprot.readString())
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

        oprot.writeStructBegin("Work")
        oprot.writeFieldBegin(TField("num1", TType.I32, 1i16))
        oprot.writeInt32(this.num1)
        oprot.writeFieldEnd()
        oprot.writeFieldBegin(TField("num2", TType.I32, 2i16))
        oprot.writeInt32(this.num2)
        oprot.writeFieldEnd()
        if (this.op.isSome()) {
            if (let Some(opValue) <- this.op) {
                oprot.writeFieldBegin(TField("op", TType.I32, 3i16))
                oprot.writeInt32(opValue.getValue())
                oprot.writeFieldEnd()
            }
        }
        if (this.comment.isSome()) {
            if (let Some(commentValue) <- this.comment) {
                oprot.writeFieldBegin(TField("comment", TType.STRING, 4i16))
                oprot.writeString(commentValue)
                oprot.writeFieldEnd()
            }
        }
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }

    public func validate(): Unit {
        // No validation needed for primitive types
        // Operation and comment are optional
    }

    public func toString(): String {
        let sb = StringBuilder()
        sb.append("Work(")
        sb.append("num1:")
        sb.append(this.num1.toString())
        sb.append(", num2:")
        sb.append(this.num2.toString())
        sb.append(", op:")
        if (this.op.isSome()) {
            if (let Some(opValue) <- this.op) {
                sb.append(opValue.toString())
            }
        } else {
            sb.append("null")
        }
        if (this.comment.isSome()) {
            sb.append(", comment:")
            if (let Some(commentValue) <- this.comment) {
                sb.append(commentValue)
            } else {
                sb.append("null")
            }
        }
        sb.append(")")
        sb.toString()
    }

    public func equals(other: Work): Bool {
        if (refEq(this, other)) {
            return true
        }

        if (this.num1 != other.num1) {
            return false
        }

        if (this.num2 != other.num2) {
            return false
        }

        if (this.isSetOp() != other.isSetOp()) {
            return false
        }

        if (this.isSetOp() && other.isSetOp()) {
            if (let Some(thisOp) <- this.op) {
                if (let Some(otherOp) <- other.op) {
                    if (!thisOp.equals(otherOp)) {
                        return false
                    }
                } else {
                    return false
                }
            } else {
                if (other.op.isSome()) {
                    return false
                }
            }
        }

        if (this.isSetComment() != other.isSetComment()) {
            return false
        }

        if (this.isSetComment() && other.isSetComment()) {
            if (let Some(thisComment) <- this.comment) {
                if (let Some(otherComment) <- other.comment) {
                    if (thisComment != otherComment) {
                        return false
                    }
                } else {
                    return false
                }
            } else {
                if (other.comment.isSome()) {
                    return false
                }
            }
        }

        true
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.num1)
        hasher.write(this.num2)
        
        if (this.op.isSome()) {
            if (let Some(opValue) <- this.op) {
                hasher.write(opValue.getValue())
            }
        }
        
        if (this.comment.isSome()) {
            if (let Some(commentValue) <- this.comment) {
                hasher.write(commentValue.hashCode())
            }
        }
        
        hasher.finish()
    }
}
