package thrift4cj

/**
 * Application level exception
 */
public class TApplicationException <: TException & TSerializable<TApplicationException> {
    private static let MESSAGE_FIELD = TField("message", TType.STRING, 1)
    private static let TYPE_FIELD = TField("type", TType.I32, 2)

    public static let UNKNOWN: Int32 = 0
    public static let UNKNOWN_METHOD: Int32 = 1
    public static let INVALID_MESSAGE_TYPE: Int32 = 2
    public static let WRONG_METHOD_NAME: Int32 = 3
    public static let BAD_SEQUENCE_ID: Int32 = 4
    public static let MISSING_RESULT: Int32 = 5
    public static let INTERNAL_ERROR: Int32 = 6
    public static let PROTOCOL_ERROR: Int32 = 7
    public static let INVALID_TRANSFORM: Int32 = 8
    public static let INVALID_PROTOCOL: Int32 = 9
    public static let UNSUPPORTED_CLIENT_TYPE: Int32 = 10

    protected var exceptionType: Int32 = UNKNOWN

    public init() {
        super()
    }

    public init(exceptionType: Int32) {
        super()
        this.exceptionType = exceptionType
    }

    public init(exceptionType: Int32, message: String) {
        super(message)
        this.exceptionType = exceptionType
    }

    public init(message: String) {
        super(message)
    }

    public func getType(): Int32 {
        this.exceptionType
    }

    public static func thriftType(): TType {
        TType.STRUCT
    }

    public static func read(proto: TProtocol): TApplicationException {
        proto.readStructBegin()

        var message: String = String.empty
        var fieldType: Int32 = UNKNOWN

        while (true) {
            let field = proto.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            if (field.id == 1) {
                message = proto.readString()
            } else if (field.id == 2) {
                fieldType = proto.readInt32()
            }
            proto.readFieldEnd()
        }
        proto.readStructEnd()
        return TApplicationException(fieldType, message)
    }

    /**
     * Convenience factory method for constructing a TApplicationException given a TProtocol input
     *
     * @param iprot protocol from which an instance of TApplicationException is read.
     * @return an instance of TApplicationException read from iprot.
     * @throws TException if there is an error reading from iprot.
     */
    public static func readFrom(iprot: TProtocol): TApplicationException {
        var result = TApplicationException()
        result = TApplicationException.read(iprot)
        result
    }

    public func write(proto: TProtocol): Unit {
        proto.writeStructBegin("TApplicationException")
        let message = super.message
        if (!message.isEmpty()) {
            proto.writeFieldBegin(MESSAGE_FIELD)
            proto.writeString(message)
            proto.writeFieldEnd()
        }
        proto.writeFieldBegin(TYPE_FIELD)
        proto.writeInt32(this.exceptionType)
        proto.writeFieldEnd()
        proto.writeFieldStop()
        proto.writeStructEnd()
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.exceptionType)
        return hasher.finish()
    }
}
