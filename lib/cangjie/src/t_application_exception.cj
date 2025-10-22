package thrift4cj

/**
 * @brief Application level exception for Thrift RPC errors.
 * Represents various types of application-level errors that can occur
 * during Thrift service processing, with specific error codes for different scenarios.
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

    /**
     * @brief Creates a default TApplicationException with UNKNOWN type.
     */
    public init() {
        super()
    }

    /**
     * @brief Creates a TApplicationException with the specified exception type.
     * @param exceptionType The type of exception (e.g., UNKNOWN_METHOD, INTERNAL_ERROR)
     */
    public init(exceptionType: Int32) {
        super()
        this.exceptionType = exceptionType
    }

    /**
     * @brief Creates a TApplicationException with type and message.
     * @param exceptionType The type of exception
     * @param message The error message
     */
    public init(exceptionType: Int32, message: String) {
        super(message)
        this.exceptionType = exceptionType
    }

    /**
     * @brief Creates a TApplicationException with just a message (UNKNOWN type).
     * @param message The error message
     */
    public init(message: String) {
        super(message)
    }

    /**
     * @brief Gets the exception type code.
     * @return The exception type (one of the static constants)
     */
    public func getType(): Int32 {
        this.exceptionType
    }

    /**
     * @brief Returns the Thrift type identifier for this exception.
     * @return TType.STRUCT as exceptions are serialized as structs
     */
    public static func thriftType(): TType {
        TType.STRUCT
    }

    /**
     * @brief Reads a TApplicationException from the protocol.
     * @param proto The protocol to read from
     * @return A new TApplicationException instance
     * @throws TException if there is an error reading from the protocol
     */
    public static func read(proto: TProtocol): TApplicationException { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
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
     * @brief Convenience factory method for constructing a TApplicationException given a TProtocol input
     * @param iprot protocol from which an instance of TApplicationException is read.
     * @return an instance of TApplicationException read from iprot.
     * @throws TException if there is an error reading from iprot.
     */
    public static func readFrom(iprot: TProtocol): TApplicationException { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        var result = TApplicationException()
        result = TApplicationException.read(iprot)
        result
    }

    /**
     * @brief Writes this exception to the protocol.
     * @param proto The protocol to write to
     */
    public func write(proto: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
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

    /**
     * @brief Computes a hash code for this exception.
     * @return A hash code based on the exception type
     */
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.exceptionType)
        return hasher.finish()
    }
}
