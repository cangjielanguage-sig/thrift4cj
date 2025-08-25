package thrift4cj

import std.core.Hashable
import std.core.Equatable
import std.core.ToString
import std.core.DefaultHasher

/**
 * Helper class that encapsulates field metadata.
 *
 * Two fields are considered equal if they have the same type and id.
 */
public class TField <: Hashable & Equatable<TField> & ToString {
    public let name: String
    public let fieldType: TType
    public let id: Int16

    public init() {
        this.name = String.empty
        this.fieldType = TType.STOP
        this.id = 0
    }

    public init(name: String, fieldType: TType, id: Int16) {
        this.name = name
        this.fieldType = fieldType
        this.id = id
    }

    public func toString(): String {
        "<TField name:'${this.name}' type:${this.fieldType} field-id:${this.id}>"
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(this.name)
        hasher.write(this.fieldType.toByte())
        hasher.write(this.id)
        hasher.finish()
    }

    public operator func ==(other: TField): Bool {
        if (refEq(this, other)) {
            return true
        }
        this.fieldType == other.fieldType && this.id == other.id
    }
}
