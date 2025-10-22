package thrift4cj

import std.collection.HashMap

/**
 * @brief Abstract base class for Thrift union types
 * Represents a Thrift union, which can hold a value of only one field at a time.
 * Provides common functionality for managing the active field and its value,
 * as well as serialization, hashing, and comparison capabilities.
 * @tparam T The concrete union type that implements this abstract class
 */
public abstract class TUnion<T> <: TSerializable<T> & Hashable & Comparable<T> where T <: TUnion<T> {
    protected var value: Any
    protected var currentField: TField
    protected var structName: String

    /**
     * @brief Create a TUnion with the specified struct name
     * @param name The name of the union struct
     */
    public init(name: String) {
        value = String.empty
        currentField = TField(String.empty, TType.STRING, 0)
        structName = name
    }

    protected func getFieldMap(): HashMap<Int16, TField>

    /**
     * @brief Read a TUnion from a protocol (abstract method)
     * @param protocol The protocol to read from
     * @return The deserialized union instance
     * @throws TException Should be implemented by subclasses
     */
    public static func read(_ /* protocol */ : TProtocol): T { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        throw TException("Not implemented. Use read from subclass instead.")
    }

    /**
     * @brief Get the struct name of this union
     * @return The name of the union struct
     */
    public func getStructName(): String {
        structName
    }

    /**
     * @brief Get the current active field of this union
     * @return The TField representing the currently set field
     */
    public func getCurrentField(): TField {
        currentField
    }

    /**
     * @brief Get the Thrift type for this union
     * @return TType.STRUCT since unions are serialized as structs
     */
    public static func thriftType(): TType {
        TType.STRUCT
    }

    /**
     * @brief Check if this union is not equal to another
     * @param other The other union to compare with
     * @return True if the unions are not equal, false otherwise
     */
    public operator func !=(other: T): Bool { //cjlint-ignore !G.OPR.01 // Avoid overloading the operator '!=' that violates usage habits.
        !(this == other)
    }

    /**
     * @brief Write this union to a protocol
     * @param protocol The protocol to write to
     */
    public func write(protocol: TProtocol): Unit { //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        protocol.writeStructBegin(structName)
        protocol.writeFieldBegin(currentField)
        writeAny(protocol, value)
        protocol.writeFieldEnd()
        protocol.writeFieldStop()
        protocol.writeStructEnd()
    }

    protected func writeAny(protocol: TProtocol, value: Any): Unit //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.

    /**
     * @brief Validate this union (empty implementation by default)
     * Subclasses can override this to add validation logic
     */
    public func validate(): Unit {}
}
