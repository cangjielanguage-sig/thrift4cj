package thrift4cj

/**
 * @brief Base interface for Thrift struct types
 * Defines the common contract for all Thrift struct implementations.
 * Provides serialization, comparison, and hashing capabilities along with
 * validation requirements for struct data integrity.
 * @tparam T The concrete struct type that implements this interface
 */
public interface TStruct<T> <: TSerializable<T> & Comparable<T> & Hashable where T <: TStruct<T> {
    /**
     * @brief Get the Thrift type for struct instances
     * @return TType.STRUCT
     */
    static func thriftType(): TType {
        TType.STRUCT
    }

    /**
     * @brief Compares this instance with another for inequality
     * @param other The instance to compare with
     * @return true if instances are not equal, false if they are equal
     */
    operator func !=(other: T): Bool { //cjlint-ignore !G.OPR.01 // Avoid overloading the operator '!=' that violates usage habits.
        !(this == other)
    }

    /**
     * @brief Validate the struct instance
     * Performs validation checks on the struct instance to ensure
     * data integrity and correctness according to the struct's schema.
     * Should throw an exception if validation fails.
     */
    func validate(): Unit
}
