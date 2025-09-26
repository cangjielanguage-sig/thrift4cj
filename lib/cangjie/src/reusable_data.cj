package thrift4cj

import std.collection.ArrayList
import std.core.Array
import std.core.Iterator

/**
 * Binary data buffer which could be extended in size and reused.
 */
public class ReusableData <: Data {
    private var arrayListStorage: ArrayList<Byte>

    public init(initialCapacity: Int64) {
        arrayListStorage = ArrayList<Byte>(initialCapacity, {_ => 0})
    }

    protected init(arrayData: Array<Byte>) {
        arrayListStorage = ArrayList<Byte>(arrayData)
    }

    public init(size: Int64, repeat!: Byte) {
        arrayListStorage = ArrayList<Byte>(size, {_ => repeat})
    }

    public init(size: Int64, initElement!: (Int64) -> Byte) {
        arrayListStorage = ArrayList<Byte>(size, initElement)
    }

    public prop buffer: ArrayList<Byte> {
        get() {
            arrayListStorage
        }
    }

    public override prop size: Int64 {
        get() {
            arrayListStorage.size
        }
    }

    public operator override func [](index: Int64): Byte {
        arrayListStorage[index]
    }

    public operator override func [](index: Int64, value!: Byte): Unit {
        arrayListStorage[index] = value
    }

    public operator override func [](range: Range<Int64>): Data {
        ReusableData(toArray()[range])
    }

    public override func iterator(): Iterator<Byte> {
        arrayListStorage.iterator()
    }

    public override func concat(other: Data): Data {
        ReusableData(arrayListStorage.toArray().concat(other.toArray()))
    }

    public override func concat(other: Array<Byte>): Data {
        ReusableData(arrayListStorage.toArray().concat(other))
    }

    public override func slice(start: Int64, len: Int64): Data {
        ReusableData(arrayListStorage.toArray().slice(start, len))
    }

    public override func clone(): Data {
        ReusableData(arrayListStorage.toArray())
    }

    public override func toArray(): Array<Byte> {
        arrayListStorage.toArray()
    }

    public override func copyTo(dst: Data, srcStart: Int64, dstStart: Int64, copyLen: Int64): Unit {
        if (let Some(reusableData) <- (dst as ReusableData)) {
            reusableData
                .arrayListStorage
                .add(all: reusableData.arrayListStorage[srcStart..srcStart + copyLen], at: dstStart)
        } else {
            unsafe {
                arrayListStorage.getRawArray().copyTo(dst.getStorage(), srcStart, dstStart, copyLen)
            }
        }
    }

    public operator override func ==(other: Data): Bool {
        return if (let Some(otherData) <- (other as ReusableData)) {
            this.arrayListStorage == otherData.arrayListStorage
        } else {
            false
        }
    }
}
