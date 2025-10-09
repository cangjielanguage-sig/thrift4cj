package thrift4cj

import std.core.Hashable
import std.core.Equatable
import std.core.ToString
import std.core.DefaultHasher

/**
 * @brief Helper class that encapsulates field metadata
 * Represents a Thrift struct field with name, type, and ID information.
 * Two fields are considered equal if they have the same type and id.
 * This class implements Hashable, Equatable, and ToString interfaces
 * for use in collections and debugging.
 */
public class TField <: Hashable & Equatable<TField> & ToString {
    public let name: String
    public let fieldType: TType
    public let id: Int16

    /**
     * @brief Creates a default TField with empty name, STOP type, and zero ID.
     */
    public init() {
        this.name = String.empty
        this.fieldType = TType.STOP
        this.id = 0
    }

    /**
     * @brief Creates a TField with the specified metadata.
     * @param name The field name
     * @param fieldType The Thrift type of the field
     * @param id The field ID
     */
    public init(name: String, fieldType: TType, id: Int16) {
        this.name = name
        this.fieldType = fieldType
        this.id = id
    }

    /**
     * @brief Returns a string representation of the field
     * @return A formatted string containing field name, type, and ID
     */
    public func toString(): String {
        "<TField name:'${this.name}' type:${this.fieldType} field-id:${this.id}>"
    }

    /**
     * @brief Computes a hash code for the field
     * The hash code is based on the field's name, type, and ID.
     * @return A hash code for this field
     */
    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.name)
        hasher.write(this.fieldType.toByte())
        hasher.write(this.id)
        hasher.finish()
    }

    /**
     * @brief Compares this field with another field for equality
     * Two fields are considered equal if they have the same type and ID.
     * The field name is not used in equality comparison.
     * @param other The other field to compare with
     * @return True if the fields are equal, false otherwise
     */
    public operator func ==(other: TField): Bool {
        if (refEq(this, other)) {
            return true
        }
        this.fieldType == other.fieldType && this.id == other.id
    }
}
