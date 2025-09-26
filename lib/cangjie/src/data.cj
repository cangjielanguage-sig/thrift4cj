package thrift4cj

import std.collection.ArrayList
import std.core.Array
import std.core.Iterator

/**
 * Binary data buffer.
 */
public open class Data <: TSerializable<Data> & Hashable & Comparable<Data> {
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

    public open prop size: Int64 {
        get() {
            storage.size
        }
    }

    public func getStorage(): Array<Byte> {
        return storage
    }

    public open operator func [](index: Int64): Byte {
        storage[index]
    }

    public open operator func [](index: Int64, value!: Byte): Unit {
        storage[index] = value
    }

    public open operator func [](range: Range<Int64>): Data {
        Data(storage[range])
    }

    public open func iterator(): Iterator<Byte> {
        storage.iterator()
    }

    public open func concat(other: Data): Data {
        Data(storage.concat(other.toArray()))
    }

    public open func concat(other: Array<Byte>): Data {
        Data(storage.concat(other))
    }

    public open func slice(start: Int64, len: Int64): Data {
        Data(storage.slice(start, len))
    }

    public open func clone(): Data {
        Data(storage.clone())
    }

    public open func toArray(): Array<Byte> {
        storage
    }

    public open func copyTo(dst: Data, srcStart: Int64, dstStart: Int64, copyLen: Int64): Unit {
        storage.copyTo(dst.storage, srcStart, dstStart, copyLen)
    }

    public open operator func ==(other: Data): Bool {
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
