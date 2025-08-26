package thrift4cj_tutorial

import thrift4cj.TSerializable
import thrift4cj.TProtocol
import thrift4cj.TType
import thrift4cj.TField
import thrift4cj.TProtocolUtil
import thrift4cj.TBaseProcessor
import thrift4cj.ProcessFunction
import thrift4cj.TApplicationException
import thrift4cj.TException
import thrift4cj.TMessageType
import std.collection.HashMap

/**
 * SharedService interface
 */
public interface SharedService {
    func getStruct(key: Int32): SharedStruct
}

/**
 * SharedService client implementation
 */
public class SharedServiceClient <: SharedService {
    private let iprot: TProtocol
    private let oprot: TProtocol
    private var seqid: Int32 = 0
    
    public init(prot: TProtocol) {
        this.iprot = prot
        this.oprot = prot
    }
    
    public init(iprot: TProtocol, oprot: TProtocol) {
        this.iprot = iprot
        this.oprot = oprot
    }
    
    public func getStruct(key: Int32): SharedStruct {
        send_getStruct(key)
        recv_getStruct()
    }
    
    private func send_getStruct(key: Int32): Unit {
        let args = GetStructArgs(key)
        this.seqid++
        this.oprot.writeMessageBegin("getStruct", TMessageType.CALL, this.seqid)
        args.write(this.oprot)
        this.oprot.writeMessageEnd()
        this.oprot.getTransport().flush()
    }
    
    private func recv_getStruct(): SharedStruct {
        let (name, messageType, sequenceID) = this.iprot.readMessageBegin()
        if (messageType == TMessageType.EXCEPTION) {
            let ex = TApplicationException.read(this.iprot)
            this.iprot.readMessageEnd()
            throw ex
        }
        if (sequenceID != this.seqid) {
            throw Exception("getStruct failed: out of sequence response: expected ${this.seqid} but got ${sequenceID}")
        }
        
        let result = GetStructResult.read(this.iprot)
        this.iprot.readMessageEnd()
        
        if (result.isSetSuccess()) {
            if (let Some(successValue) <- result.getSuccess()) {
                return successValue
            }
        }
        throw Exception("getStruct failed: unknown result")
    }
}

/**
 * SharedService processor implementation
 */
public class SharedServiceProcessor <: TBaseProcessor<SharedService> {
    public init(service: SharedService) {
        super(service, HashMap<String, (Int32, TProtocol, TProtocol, SharedService) -> Unit>())
        let processMap = this.getProcessMapView()
        processMap.add("getStruct", GetStructProcessFunction().process)
    }
}

/**
 * Process function for getStruct method
 */
public class GetStructProcessFunction <: ProcessFunction<SharedService, GetStructArgs, GetStructResult> {
    public init() {
        super("getStruct")
    }
    
    protected override func processEndpoint(iface: SharedService, args: GetStructArgs): GetStructResult {
        let result = iface.getStruct(args.getKey())
        GetStructResult(Some(result))
    }
    
    protected override func readArgsInstance(iprot: TProtocol): GetStructArgs {
        GetStructArgs.read(iprot)
    }
    
    protected override func isOneway(): Bool {
        false
    }
}

/**
 * Arguments class for getStruct method
 */
public class GetStructArgs <: TSerializable<GetStructArgs> {
    public var key: Int32 = 0
    
    public init() {}
    
    public init(key: Int32) {
        this.key = key
    }
    
    public init(other: GetStructArgs) {
        this.key = other.key
    }
    
    public func getKey(): Int32 {
        return this.key
    }
    
    public func setKey(key: Int32): GetStructArgs {
        this.key = key
        return this
    }
    
    public func isSetKey(): Bool {
        return true // key is always set as it's a primitive type
    }
    
    // TSerializable implementation
    public static func thriftType(): TType {
        TType.STRUCT
    }
    
    public static func read(iprot: TProtocol): GetStructArgs {
        let result = GetStructArgs()
        iprot.readStructBegin()
        
        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            
            match (field.id) {
                case 1i16 =>
                    if (field.fieldType == TType.I32) {
                        result.key = iprot.readInt32()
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
        
        oprot.writeStructBegin("getStruct_args")
        oprot.writeFieldBegin(TField("key", TType.I32, 1i16))
        oprot.writeInt32(this.key)
        oprot.writeFieldEnd()
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }
    
    public func validate(): Unit {
        // No validation needed for primitive types
    }
    
    public func toString(): String {
        let sb = StringBuilder()
        sb.append("getStruct_args(")
        sb.append("key:")
        sb.append(this.key.toString())
        sb.append(")")
        sb.toString()
    }
    
    public func equals(other: GetStructArgs): Bool {
        if (refEq(this, other)) {
            return true
        }
        
        this.key == other.key
    }
    
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.key)
        hasher.finish()
    }
}

/**
 * Result class for getStruct method
 */
public class GetStructResult <: TSerializable<GetStructResult> {
    public var success: ?SharedStruct = None
    
    public init() {}
    
    public init(success: ?SharedStruct) {
        this.success = success
    }
    
    public init(other: GetStructResult) {
        if (other.isSetSuccess()) {
            if (let Some(otherSuccess) <- other.success) {
                this.success = Some(SharedStruct(otherSuccess))
            }
        }
    }
    
    public func getSuccess(): ?SharedStruct {
        return this.success
    }
    
    public func setSuccess(success: ?SharedStruct): GetStructResult {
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
    
    public static func read(iprot: TProtocol): GetStructResult {
        let result = GetStructResult()
        iprot.readStructBegin()
        
        while (true) {
            let field = iprot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            
            match (field.id) {
                case 0i16 =>
                    if (field.fieldType == TType.STRUCT) {
                        result.success = Some(SharedStruct.read(iprot))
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
        
        oprot.writeStructBegin("getStruct_result")
        if (this.success.isSome()) {
            if (let Some(successValue) <- this.success) {
                oprot.writeFieldBegin(TField("success", TType.STRUCT, 0i16))
                successValue.write(oprot)
                oprot.writeFieldEnd()
            }
        }
        oprot.writeFieldStop()
        oprot.writeStructEnd()
    }
    
    public func validate(): Unit {
        if (let Some(successValue) <- this.success) {
            successValue.validate()
        }
    }
    
    public func toString(): String {
        let sb = StringBuilder()
        sb.append("getStruct_result(")
        sb.append("success:")
        if (this.success.isSome()) {
            if (let Some(successValue) <- this.success) {
                sb.append(successValue.toString())
            }
        } else {
            sb.append("null")
        }
        sb.append(")")
        sb.toString()
    }
    
    public func equals(other: GetStructResult): Bool {
        if (refEq(this, other)) {
            return true
        }
        
        if (this.isSetSuccess() != other.isSetSuccess()) {
            return false
        }
        
        if (this.isSetSuccess() && other.isSetSuccess()) {
            if (let Some(thisSuccess) <- this.success) {
                if (let Some(otherSuccess) <- other.success) {
                    return thisSuccess.key == otherSuccess.key && thisSuccess.value == otherSuccess.value
                }
            }
        }
        
        true
    }
    
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        if (let Some(successValue) <- this.success) {
            hasher.write(successValue.hashCode())
        }
        hasher.finish()
    }
}
