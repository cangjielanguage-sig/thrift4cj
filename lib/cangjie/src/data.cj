package thrift4cj

import std.collection.ArrayList
import std.core.Array
import std.core.Iterator

/**
 * Binary data buffer.
 */
public class Data <: TSerializable<Data> & Hashable & Comparable<Data> {
    private var storage: Array<Byte>

    public static func thriftType(): TType {
        TType.STRING
    }

    public static func read(proto: TProtocol): Data {
        proto.readBinary()
    }

    public func write(proto: TProtocol): Unit {
        proto.writeBinary(this)
    }

    public init() {
        storage = Array<Byte>()
    }

    public init(size: Int64, repeat!: Byte) {
        storage = Array<Byte>(size, repeat: repeat)
    }

    public init(size: Int64, initElement!: (Int64) -> Byte) {
        storage = Array<Byte>(size, initElement)
    }

    public init(array: Array<Byte>) {
        storage = array
    }

    public init(list: ArrayList<Byte>) {
        storage = list.toArray()
    }

    public init(str: String) {
        storage = str.toArray()
    }

    public prop size: Int64 {
        get() {
            storage.size
        }
    }

    public operator func [](index: Int64): Byte {
        storage[index]
    }

    public operator func [](index: Int64, value!: Byte): Unit {
        storage[index] = value
    }

    public operator func [](range: Range<Int64>): Data {
        Data(storage[range])
    }

    public func iterator(): Iterator<Byte> {
        storage.iterator()
    }

    public func concat(other: Data): Data {
        Data(storage.concat(other.storage))
    }

    public func concat(other: Array<Byte>): Data {
        Data(storage.concat(other))
    }

    public func slice(start: Int64, len: Int64): Data {
        Data(storage.slice(start, len))
    }

    public func clone(): Data {
        Data(storage.clone())
    }

    public func toArray(): Array<Byte> {
        storage
    }

    public func copyTo(dst: Data): Unit {
        storage.copyTo(dst.storage)
    }

    public func copyTo(dst: Data, srcStart: Int64, dstStart: Int64, copyLen: Int64): Unit {
        storage.copyTo(dst.storage, srcStart, dstStart, copyLen)
    }

    public operator func ==(other: Data): Bool {
        this.storage == other.storage
    }

    public operator func !=(other: Data): Bool {
        !(this == other)
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher(res: 19)
        let it = storage.iterator()
        while (true) {
            match (it.next()) {
                case Some(b) => hasher.write(b)
                case _ => break
            }
        }
        hasher.finish()
    }

    public func compare(that: Data): Ordering {
        if (this.size > that.size) {
            return Ordering.GT
        }
        if (this.size < that.size) {
            return Ordering.LT
        }
        Ordering.EQ
    }
}

extend Array<Byte> {
    public func toData(): Data {
        Data(this)
    }
}

extend String {
    public func toData(): Data {
        Data(toArray())
    }
    public static func fromUtf8(data: Data): String {
        String.fromUtf8(data.toArray())
    }
}
