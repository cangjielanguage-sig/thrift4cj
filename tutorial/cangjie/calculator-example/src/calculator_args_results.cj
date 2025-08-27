package thrift4cj_tutorial

import thrift4cj.TSerializable
import thrift4cj.TProtocol
import thrift4cj.TType
import thrift4cj.TField
import thrift4cj.TProtocolUtil

/**
 * Arguments class for ping method
 */
public class PingArgs <: TSerializable<PingArgs> {
    public init() {}

    public init(other: PingArgs) {}

    public func deepCopy(): PingArgs {
        PingArgs(this)
    }

    public func clear(): Unit {}

    // TSerializable implementation
    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(iprot: TProtocol): PingArgs {
        let result = PingArgs()
        iprot.readStructBegin()

        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            TProtocolUtil.skip(iprot, field.fieldType.toByte())
            iprot.readFieldEnd()
        }

        iprot.readStructEnd()
        result.validate()
        result
    }

    public func write(oprot: TProtocol): Unit {
        this.validate()
        oprot.writeStructBegin("ping_args")
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }

    public func validate(): Unit {}

    public func toString(): String {
        "ping_args()"
    }

    public func equals(other: PingArgs): Bool {
        true
    }

    public func hashCode(): Int64 {
        1
    }
}

/**
 * Result class for ping method
 */
public class PingResult <: TSerializable<PingResult> {
    public init() {}

    public init(other: PingResult) {}

    public func deepCopy(): PingResult {
        PingResult(this)
    }

    public func clear(): Unit {}

    // TSerializable implementation
    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(iprot: TProtocol): PingResult {
        let result = PingResult()
        iprot.readStructBegin()

        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            TProtocolUtil.skip(iprot, field.fieldType.toByte())
            iprot.readFieldEnd()
        }

        iprot.readStructEnd()
        result.validate()
        result
    }

    public func write(oprot: TProtocol): Unit {
        this.validate()
        oprot.writeStructBegin("ping_result")
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }

    public func validate(): Unit {}

    public func toString(): String {
        "ping_result()"
    }

    public func equals(other: PingResult): Bool {
        true
    }

    public func hashCode(): Int64 {
        1
    }
}

/**
 * Arguments class for add method
 */
public class AddArgs <: TSerializable<AddArgs> {
    public var num1: Int32 = 0
    public var num2: Int32 = 0

    public init() {}

    public init(num1: Int32, num2: Int32) {
        this.num1 = num1
        this.num2 = num2
    }

    public init(other: AddArgs) {
        this.num1 = other.num1
        this.num2 = other.num2
    }

    public func deepCopy(): AddArgs {
        AddArgs(this)
    }

    public func clear(): Unit {
        this.num1 = 0
        this.num2 = 0
    }

    public func getNum1(): Int32 {
        return this.num1
    }

    public func setNum1(num1: Int32): AddArgs {
        this.num1 = num1
        return this
    }

    public func getNum2(): Int32 {
        return this.num2
    }

    public func setNum2(num2: Int32): AddArgs {
        this.num2 = num2
        return this
    }

    // TSerializable implementation
    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(iprot: TProtocol): AddArgs {
        let result = AddArgs()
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

        oprot.writeStructBegin("add_args")
        oprot.writeFieldBegin(TField("num1", TType.I32, 1i16))
        oprot.writeInt32(this.num1)
        oprot.writeFieldEnd()
        oprot.writeFieldBegin(TField("num2", TType.I32, 2i16))
        oprot.writeInt32(this.num2)
        oprot.writeFieldEnd()
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }

    public func validate(): Unit {}

    public func toString(): String {
        let sb = StringBuilder()
        sb.append("add_args(")
        sb.append("num1:")
        sb.append(this.num1.toString())
        sb.append(", num2:")
        sb.append(this.num2.toString())
        sb.append(")")
        sb.toString()
    }

    public func equals(other: AddArgs): Bool {
        if (refEq(this, other)) {
            return true
        }
        this.num1 == other.num1 && this.num2 == other.num2
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.num1)
        hasher.write(this.num2)
        hasher.finish()
    }
}

/**
 * Result class for add method
 */
public class AddResult <: TSerializable<AddResult> {
    public var success: ?Int32 = None

    public init() {}

    public init(success: ?Int32) {
        this.success = success
    }

    public init(other: AddResult) {
        if (other.isSetSuccess()) {
            if (let Some(otherSuccess) <- other.success) {
                this.success = Some(otherSuccess)
            }
        }
    }

    public func deepCopy(): AddResult {
        AddResult(this)
    }

    public func clear(): Unit {
        this.success = None
    }

    public func getSuccess(): ?Int32 {
        return this.success
    }

    public func setSuccess(success: ?Int32): AddResult {
        this.success = success
        return this
    }

    public func isSetSuccess(): Bool {
        return this.success.isSome()
    }

    public func unsetSuccess(): Unit {
        this.success = None
    }

    // TSerializable implementation
    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(iprot: TProtocol): AddResult {
        let result = AddResult()
        iprot.readStructBegin()

        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }

            match (field.id) {
                case 0i16 =>
                    if (field.fieldType == TType.I32) {
                        result.success = Some(iprot.readInt32())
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

        oprot.writeStructBegin("add_result")
        if (this.success.isSome()) {
            if (let Some(successValue) <- this.success) {
                oprot.writeFieldBegin(TField("success", TType.I32, 0i16))
                oprot.writeInt32(successValue)
                oprot.writeFieldEnd()
            }
        }
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }

    public func validate(): Unit {}

    public func toString(): String {
        let sb = StringBuilder()
        sb.append("add_result(")
        sb.append("success:")
        if (this.success.isSome()) {
            if (let Some(successValue) <- this.success) {
                sb.append(successValue.toString())
            } else {
                sb.append("null")
            }
        } else {
            sb.append("null")
        }
        sb.append(")")
        sb.toString()
    }

    public func equals(other: AddResult): Bool {
        if (refEq(this, other)) {
            return true
        }
        if (this.isSetSuccess() != other.isSetSuccess()) {
            return false
        }
        if (this.isSetSuccess() && other.isSetSuccess()) {
            if (let Some(thisSuccess) <- this.success) {
                if (let Some(otherSuccess) <- other.success) {
                    return thisSuccess == otherSuccess
                } else {
                    return false
                }
            } else {
                if (other.success.isSome()) {
                    return false
                }
            }
        }
        true
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        if (this.success.isSome()) {
            if (let Some(successValue) <- this.success) {
                hasher.write(successValue)
            }
        }
        hasher.finish()
    }
}

/**
 * Arguments class for calculate method
 */
public class CalculateArgs <: TSerializable<CalculateArgs> {
    public var logid: Int32 = 0
    public var w: ?Work = None

    public init() {}

    public init(logid: Int32, w: Work) {
        this.logid = logid
        this.w = Some(w)
    }

    public init(other: CalculateArgs) {
        this.logid = other.logid
        if (other.isSetW()) {
            if (let Some(otherW) <- other.w) {
                this.w = Some(Work(otherW))
            }
        }
    }

    public func deepCopy(): CalculateArgs {
        CalculateArgs(this)
    }

    public func clear(): Unit {
        this.logid = 0
        this.w = None
    }

    public func getLogid(): Int32 {
        return this.logid
    }

    public func setLogid(logid: Int32): CalculateArgs {
        this.logid = logid
        return this
    }

    public func getW(): ?Work {
        return this.w
    }

    public func setW(w: ?Work): CalculateArgs {
        this.w = w
        return this
    }

    public func isSetW(): Bool {
        return this.w.isSome()
    }

    public func unsetW(): Unit {
        this.w = None
    }

    // TSerializable implementation
    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(iprot: TProtocol): CalculateArgs {
        let result = CalculateArgs()
        iprot.readStructBegin()

        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }

            match (field.id) {
                case 1i16 =>
                    if (field.fieldType == TType.I32) {
                        result.logid = iprot.readInt32()
                    } else {
                        TProtocolUtil.skip(iprot, field.fieldType.toByte())
                    }
                case 2i16 =>
                    if (field.fieldType == TType.STRUCT) {
                        result.w = Some(Work.read(iprot))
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

        oprot.writeStructBegin("calculate_args")
        oprot.writeFieldBegin(TField("logid", TType.I32, 1i16))
        oprot.writeInt32(this.logid)
        oprot.writeFieldEnd()
        if (this.w.isSome()) {
            if (let Some(wValue) <- this.w) {
                oprot.writeFieldBegin(TField("w", TType.STRUCT, 2i16))
                wValue.write(oprot)
                oprot.writeFieldEnd()
            }
        }
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }

    public func validate(): Unit {
        if (let Some(wValue) <- this.w) {
            wValue.validate()
        }
    }

    public func toString(): String {
        let sb = StringBuilder()
        sb.append("calculate_args(")
        sb.append("logid:")
        sb.append(this.logid.toString())
        sb.append(", w:")
        if (this.w.isSome()) {
            if (let Some(wValue) <- this.w) {
                sb.append(wValue.toString())
            } else {
                sb.append("null")
            }
        } else {
            sb.append("null")
        }
        sb.append(")")
        sb.toString()
    }

    public func equals(other: CalculateArgs): Bool {
        if (refEq(this, other)) {
            return true
        }
        if (this.logid != other.logid) {
            return false
        }
        if (this.isSetW() != other.isSetW()) {
            return false
        }
        if (this.isSetW() && other.isSetW()) {
            if (let Some(thisW) <- this.w) {
                if (let Some(otherW) <- other.w) {
                    return thisW.equals(otherW)
                } else {
                    return false
                }
            } else {
                if (other.w.isSome()) {
                    return false
                }
            }
        }
        true
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.logid)
        if (this.w.isSome()) {
            if (let Some(wValue) <- this.w) {
                hasher.write(wValue.hashCode())
            }
        }
        hasher.finish()
    }
}

/**
 * Result class for calculate method
 */
public class CalculateResult <: TSerializable<CalculateResult> {
    public var success: ?Int32 = None
    public var ouch: ?InvalidOperation = None

    public init() {}

    public init(success: ?Int32, ouch: ?InvalidOperation) {
        this.success = success
        this.ouch = ouch
    }

    public init(other: CalculateResult) {
        if (other.isSetSuccess()) {
            if (let Some(otherSuccess) <- other.success) {
                this.success = Some(otherSuccess)
            }
        }
        if (other.isSetOuch()) {
            if (let Some(otherOuch) <- other.ouch) {
                this.ouch = Some(InvalidOperation(otherOuch))
            }
        }
    }

    public func deepCopy(): CalculateResult {
        CalculateResult(this)
    }

    public func clear(): Unit {
        this.success = None
        this.ouch = None
    }

    public func getSuccess(): ?Int32 {
        return this.success
    }

    public func setSuccess(success: ?Int32): CalculateResult {
        this.success = success
        return this
    }

    public func isSetSuccess(): Bool {
        return this.success.isSome()
    }

    public func unsetSuccess(): Unit {
        this.success = None
    }

    public func getOuch(): ?InvalidOperation {
        return this.ouch
    }

    public func setOuch(ouch: ?InvalidOperation): CalculateResult {
        this.ouch = ouch
        return this
    }

    public func isSetOuch(): Bool {
        return this.ouch.isSome()
    }

    public func unsetOuch(): Unit {
        this.ouch = None
    }

    // TSerializable implementation
    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(iprot: TProtocol): CalculateResult {
        let result = CalculateResult()
        iprot.readStructBegin()

        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }

            match (field.id) {
                case 0i16 =>
                    if (field.fieldType == TType.I32) {
                        result.success = Some(iprot.readInt32())
                    } else {
                        TProtocolUtil.skip(iprot, field.fieldType.toByte())
                    }
                case 1i16 =>
                    if (field.fieldType == TType.STRUCT) {
                        result.ouch = Some(InvalidOperation.read(iprot))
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

        oprot.writeStructBegin("calculate_result")
        if (this.success.isSome()) {
            if (let Some(successValue) <- this.success) {
                oprot.writeFieldBegin(TField("success", TType.I32, 0i16))
                oprot.writeInt32(successValue)
                oprot.writeFieldEnd()
            }
        }
        if (this.ouch.isSome()) {
            if (let Some(ouchValue) <- this.ouch) {
                oprot.writeFieldBegin(TField("ouch", TType.STRUCT, 1i16))
                ouchValue.write(oprot)
                oprot.writeFieldEnd()
            }
        }
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }

    public func validate(): Unit {
        if (let Some(ouchValue) <- this.ouch) {
            ouchValue.validate()
        }
    }

    public func toString(): String {
        let sb = StringBuilder()
        sb.append("calculate_result(")
        sb.append("success:")
        if (this.success.isSome()) {
            if (let Some(successValue) <- this.success) {
                sb.append(successValue.toString())
            } else {
                sb.append("null")
            }
        } else {
            sb.append("null")
        }
        sb.append(", ouch:")
        if (this.ouch.isSome()) {
            if (let Some(ouchValue) <- this.ouch) {
                sb.append(ouchValue.toString())
            } else {
                sb.append("null")
            }
        } else {
            sb.append("null")
        }
        sb.append(")")
        sb.toString()
    }

    public func equals(other: CalculateResult): Bool {
        if (refEq(this, other)) {
            return true
        }
        if (this.isSetSuccess() != other.isSetSuccess()) {
            return false
        }
        if (this.isSetSuccess() && other.isSetSuccess()) {
            if (let Some(thisSuccess) <- this.success) {
                if (let Some(otherSuccess) <- other.success) {
                    if (thisSuccess != otherSuccess) {
                        return false
                    }
                } else {
                    return false
                }
            } else {
                if (other.success.isSome()) {
                    return false
                }
            }
        }
        if (this.isSetOuch() != other.isSetOuch()) {
            return false
        }
        if (this.isSetOuch() && other.isSetOuch()) {
            if (let Some(thisOuch) <- this.ouch) {
                if (let Some(otherOuch) <- other.ouch) {
                    if (!thisOuch.equals(otherOuch)) {
                        return false
                    }
                } else {
                    return false
                }
            } else {
                if (other.ouch.isSome()) {
                    return false
                }
            }
        }
        true
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        if (this.success.isSome()) {
            if (let Some(successValue) <- this.success) {
                hasher.write(successValue)
            }
        }
        if (this.ouch.isSome()) {
            if (let Some(ouchValue) <- this.ouch) {
                hasher.write(ouchValue.hashCode())
            }
        }
        hasher.finish()
    }
}

/**
 * Arguments class for zip method
 */
public class ZipArgs <: TSerializable<ZipArgs> {
    public init() {}

    public init(other: ZipArgs) {}

    public func deepCopy(): ZipArgs {
        ZipArgs(this)
    }

    public func clear(): Unit {}

    // TSerializable implementation
    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(iprot: TProtocol): ZipArgs {
        let result = ZipArgs()
        iprot.readStructBegin()

        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            TProtocolUtil.skip(iprot, field.fieldType.toByte())
            iprot.readFieldEnd()
        }

        iprot.readStructEnd()
        result.validate()
        result
    }

    public func write(oprot: TProtocol): Unit {
        this.validate()
        oprot.writeStructBegin("zip_args")
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }

    public func validate(): Unit {}

    public func toString(): String {
        "zip_args()"
    }

    public func equals(other: ZipArgs): Bool {
        true
    }

    public func hashCode(): Int64 {
        1
    }
}
