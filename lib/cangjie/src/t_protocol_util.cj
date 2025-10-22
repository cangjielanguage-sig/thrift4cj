package thrift4cj

/**
 * @brief Utility class with static methods for interacting with protocol data streams
 * Provides utility functions for working with Thrift protocols, including
 * skipping over data elements and managing recursive depth limits to prevent
 * stack overflow during complex data structure traversal.
 */
public class TProtocolUtil {
    private init() {}

    /** The maximum recursive depth the skip() function will traverse before throwing a TException. */
    private static var maxSkipDepth: Int32 = Int32.Max

    /**
     * @brief Specify the maximum recursive depth that the skip function will traverse before throwing a TException
     * @param depth The maximum recursive depth. A value of 2 would allow the skip function to skip a
     * structure or collection with basic children, but it would not permit skipping a struct that
     * had a field containing a child struct. A value of 1 would only allow skipping of simple
     * types and empty structs/collections.
     */
    public static func setMaxSkipDepth(depth: Int32): Unit {
        maxSkipDepth = depth
    }

    /**
     * @brief Get the maximum recursive depth for skip operations
     * @return The current maximum skip depth
     */
    public static func getMaxSkipDepth(): Int32 { //cjlint-ignore !G.ITF.02 // Prefer implementing interfaces at the type definition level rather than through extension.
        maxSkipDepth
    }

    /**
     * @brief Skip over the next data element from the provided input TProtocol object
     * @param prot The protocol object to read from
     * @param dataType The next value will be interpreted as this TType value
     */
    public static func skip(prot: TProtocol, dataType: TType): Unit { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        skip(prot, dataType, maxSkipDepth)
    }

    /**
     * @brief Skip over the next data element from the provided input TProtocol object
     * @param prot The protocol object to read from
     * @param dataType The next value will be interpreted as this TType value
     * @param maxDepth This function will only skip complex objects to this recursive depth, to
     * prevent stack overflow
     * @throws TException if the maximum skip depth is exceeded
     */
    public static func skip(prot: TProtocol, dataType: TType, maxDepth: Int32): Unit { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        if (maxDepth <= 0) {
            throw TException("Maximum skip depth exceeded")
        }

        match (dataType) {
            case TType.BOOL => prot.readBool()
            case TType.BYTE => prot.readByte()
            case TType.DOUBLE => prot.readFloat64()
            case TType.I16 => prot.readInt16()
            case TType.I32 => prot.readInt32()
            case TType.I64 => prot.readInt64()
            case TType.UUID => prot.readUuid()
            case TType.STRING => prot.readBinary()
            case TType.STRUCT => readStruct(prot, maxDepth)
            case TType.MAP => readMap(prot, maxDepth)
            case TType.SET => readSet(prot, maxDepth)
            case TType.LIST => readList(prot, maxDepth)
            case TType.STOP | TType.VOID => () // STOP is a marker, nothing to read, while VOID type has no data to read
        }
    }

    private static func readStruct(prot: TProtocol, maxDepth: Int32): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        prot.readStructBegin()
        while (true) {
            let field = prot.readFieldBegin()
            if (field.fieldType == TType.STOP) {
                break
            }
            skip(prot, field.fieldType, maxDepth - 1)
            prot.readFieldEnd()
        }
        prot.readStructEnd()
    }

    private static func readMap(prot: TProtocol, maxDepth: Int32): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let (keyType, valueType, size) = prot.readMapBegin() //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
        for (i in 0..size) {
            skip(prot, keyType, maxDepth - 1)
            skip(prot, valueType, maxDepth - 1)
        }
        prot.readMapEnd()
    }

    private static func readSet(prot: TProtocol, maxDepth: Int32): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let (elemType, size) = prot.readSetBegin() //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
        for (i in 0..size) {
            skip(prot, elemType, maxDepth - 1)
        }
        prot.readSetEnd()
    }

    private static func readList(prot: TProtocol, maxDepth: Int32): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let (elemType, size) = prot.readListBegin() //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
        for (i in 0..size) {
            skip(prot, elemType, maxDepth - 1)
        }
        prot.readListEnd()
    }
}
