package thrift4cj

import std.collection.ArrayList
import std.collection.ArrayDeque
import std.collection.HashSet

/**
 * @brief TPagedByteArrayTransport implements TTransport using Data as storage.
 * This is a simple in-memory transport for testing and small data operations.
 * Provides efficient random access to buffered data with automatic growth.
 */
public class TPagedByteArrayTransport <: TEndpointTransport {
    private var pageSize: Int = 1024 * 1024
    private let pageNumbersQueue = ArrayDeque<Int>()
    private let pages = ArrayList<PageData>()
    private let freePageNumbers = HashSet<Int>()

    /**
     * Default constructor - creates an empty transport
     */
    public init() {
    }

    // /**
    //  * Constructor with initial data
    //  */
    // public init(data: Data) {
    //     this.pageSize = data.size
    //     this.pages.add(PageData(data.size, data.toArray()))
    // }

    /**
     * Constructor with preallocated capacity.
     */
    public init(capacity: Int64) {
        this.pageSize = capacity
    }

    /**
     * Constructor with configuration
     */
    public init(config: TConfiguration) {
        super(config: config)
    }

    /**
     * Constructor with initial data and configuration
     */
    public init(config: TConfiguration, capacity: Int64) {
        super(config: config)
        this.pageSize = capacity
    }

    // /**
    //  * Constructor with capacity and configuration
    //  */
    // public init(config: TConfiguration, data: Data) {
    //     super(config: config)
    //     this.pageSize = data.size
    //     this.pages.add(PageData(data.size, data.toArray()))
    // }

    /**
     * Read data from the transport
     * @throws TTransportException if there is not enough data available
     */
    public func read(size: Int32): Data {
        ensureReadBytesAvailable(Int64(size))
        if (pageNumbersQueue.isEmpty()) {
            return Data(0, repeat: 0_u8)
        }
        let availableBytes = unreadBytesCount()
        let bytesToRead = min(Int64(size), availableBytes)
        if (bytesToRead == 0) {
            return Data(0, repeat: 0_u8)
        }
        let arr = readInternal(bytesToRead)
        countConsumedMessageBytes(bytesToRead)
        return Data(arr)
    }

    private func readInternal(size: Int): Array<Byte> {
        let result = Array<Byte>(size, repeat: 0_u8)
        var bytesRead = 0i64
        while (bytesRead < size) {
            let pageNumber = pageNumbersQueue.first ?? 0
            let page = pages[pageNumber]
            let bytesToReadFromPage = min(size - bytesRead, page.writePosition - page.readPosition)
            page.storage.copyTo(result, page.readPosition, bytesRead, bytesToReadFromPage)
            page.readPosition += bytesToReadFromPage
            bytesRead += bytesToReadFromPage
            if (page.readPosition == page.writePosition) {
                pageNumbersQueue.removeFirst()
                freePageNumbers.add(pageNumber)
            }
        }
        return result
    }

    /**
     * Write data to the transport
     */
    public func write(data: Data): Unit {
        let size = data.size
        if (size == 0) {
            return
        }
        writeInternal(data.toArray())
    }

    private func writeInternal(array: Array<Byte>): Unit {
        let size = array.size
        if (pageNumbersQueue.isEmpty()) {
            let pg = PageData(pageSize)
            pages.add(pg)
            pageNumbersQueue.addLast(pages.size - 1)
        }
        var bytesWrite = 0
        while (bytesWrite < size) {
            let pageNumberLast = pageNumbersQueue.last ?? 0
            let lastPage = pages[pageNumberLast]
            let bytesToWriteToPage = min(size - bytesWrite, pageSize - lastPage.writePosition)
            array.copyTo(lastPage.storage, bytesWrite, lastPage.writePosition, bytesToWriteToPage)
            lastPage.writePosition += bytesToWriteToPage
            bytesWrite += bytesToWriteToPage
            if (bytesWrite < size) {
                // need to create a new page or reuse an existing one
                if (let Some(pageNumber) <- freePageNumbers.iterator().next()) {
                    let page = pages[pageNumber]
                    page.reset()
                    pageNumbersQueue.addLast(pageNumber)
                    freePageNumbers.remove(pageNumber)
                } else {
                    let pg = PageData(pageSize)
                    pages.add(pg)
                    pageNumbersQueue.addLast(pages.size - 1)
                }
            }
        }
    }

    private func unreadBytesCount(): Int {
        if (pageNumbersQueue.isEmpty()) {
            return 0
        }
        let firstPage = pages[pageNumbersQueue.first ?? 0]
        let lastPage = pages[pageNumbersQueue.last ?? 0]
        return if (pageNumbersQueue.first == pageNumbersQueue.last) {
            firstPage.writePosition - firstPage.readPosition
        } else {
            pageSize - firstPage.readPosition + lastPage.writePosition + (pageNumbersQueue.size - 2) * pageSize
        }
    }

    /**
     * Check if the transport is open
     */
    public func isOpen(): Bool {
        true
    }

    /**
     * Open the transport (no-op for in-memory transport)
     */
    public func open(): Unit {
        // No-op for in-memory transport
    }

    /**
     * Close the transport (no-op for in-memory transport)
     */
    public func close(): Unit {
        // No-op for in-memory transport
    }

    /**
     * Clear the buffer and reset position
     */
    public func clear(): Unit {
        pages.clear()
        pageNumbersQueue.clear()
        freePageNumbers.clear()
    }
}
