package thrift4cj

import std.math.*

/**
 * Utility class with static methods for interacting with protocol data streams.
 */
public class TProtocolUtil {
    // no instantiation
    private init() {}

    /** The maximum recursive depth the skip() function will traverse before throwing a TException. */
    private static var maxSkipDepth: Int32 = Int32.Max

    /**
     * Specifies the maximum recursive depth that the skip function will traverse before throwing a
     * TException.
     * @param depth the maximum recursive depth. A value of 2 would allow the skip function to skip a
     *     structure or collection with basic children, but it would not permit skipping a struct that
     *     had a field containing a child struct. A value of 1 would only allow skipping of simple
     *     types and empty structs/collections.
     */
    public static func setMaxSkipDepth(depth: Int32): Unit {
        maxSkipDepth = depth
    }

    public static func getMaxSkipDepth(): Int32 {
        maxSkipDepth
    }

    /**
     * Skips over the next data element from the provided input TProtocol object.
     *
     * @param prot the protocol object to read from
     * @param dataType the next value will be interpreted as this TType value.
     */
    public static func skip(prot: TProtocol, dataType: Byte): Unit {
        skip(prot, dataType, maxSkipDepth)
    }

    /**
     * Skips over the next data element from the provided input TProtocol object.
     *
     * @param prot the protocol object to read from
     * @param dataType the next value will be interpreted as this TType value.
     * @param maxDepth this function will only skip complex objects to this recursive depth, to
     * prevent stack overflow.
     */
    public static func skip(prot: TProtocol, dataType: Byte, maxDepth: Int32): Unit {
        if (maxDepth <= 0) {
            throw TException("Maximum skip depth exceeded")
        }

        match (dataType) {
            case 2 => prot.read<Bool>() // TType.BOOL
            case 3 => prot.read<Byte>() // TType.BYTE
            case 6 => prot.read<Int16>() // TType.I16
            case 8 => prot.read<Int32>() // TType.I32
            case 10 => prot.read<Int64>() // TType.I64
            case 16 => prot.read<UUID>() // TType.TUUID
            case 4 => prot.read<Float64>() // TType.DOUBLE
            case 11 => prot.read<String>() // TType.STRING
            case 12 => // TType.STRUCT
                prot.readStructBegin()
                while (true) {
                    let field = prot.readFieldBegin()
                    if (field.fieldType == TType.STOP) {
                        break
                    }
                    skip(prot, field.fieldType.toByte(), maxDepth - 1)
                    prot.readFieldEnd()
                }
                prot.readStructEnd()
            case 13 => // TType.MAP
                let (keyType, valueType, size) = prot.readMapBegin()
                for (i in 0..size) {
                    skip(prot, keyType.toByte(), maxDepth - 1)
                    skip(prot, valueType.toByte(), maxDepth - 1)
                }
                prot.readMapEnd()
            case 14 => // TType.SET
                let (elemType, size) = prot.readSetBegin()
                for (i in 0..size) {
                    skip(prot, elemType.toByte(), maxDepth - 1)
                }
                prot.readSetEnd()
            case 15 => // TType.LIST
                let (elemType, size) = prot.readListBegin()
                for (i in 0..size) {
                    skip(prot, elemType.toByte(), maxDepth - 1)
                }
                prot.readListEnd()
            case _ => throw TProtocolException(TProtocolException.INVALID_DATA, "Unrecognized type ${dataType}")
        }
    }
}
