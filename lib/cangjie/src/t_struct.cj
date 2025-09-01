package thrift4cj

public interface TStruct<T> <: TSerializable<T> & Equatable<T> & Comparable<T> & Hashable where T <: TStruct<T> {
    static func thriftType(): TType {
        TType.STRUCT
    }

    /**
     * @brief Compares this instance with another for inequality
     * @param other The instance to compare with
     * @return true if instances are not equal, false if they are equal
     */
    operator func !=(other: T): Bool {
        !(this == other)
    }

    func validate(): Unit
}
