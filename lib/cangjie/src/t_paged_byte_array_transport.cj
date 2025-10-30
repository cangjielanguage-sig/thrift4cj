package thrift4cj

import std.collection.ArrayList

/**
 * @brief TPagedByteArrayTransport implements TTransport using Data as storage.
 * This is a simple in-memory transport for testing and small data operations.
 * Provides efficient random access to buffered data with automatic growth.
 */
public class TPagedByteArrayTransport <: TEndpointTransport {
    private var pageSize: Int = 1024 * 1024
    private let pageNumbersQueue = ArrayList<Int>(200)
    private let pages = ArrayList<PageData>(200)
    private let freePageNumbers = ArrayList<Int>(200)

    /**
     * Default constructor - creates an empty transport
     */
    public init() {
    }

    /**
     * Constructor with preallocated capacity.
     */
    public init(capacity: Int64) {
        this.pageSize = capacity
    }

    /**
     * Constructor with preallocated capacity.
     */
    public init(capacity: Int64, pageCount: Int64) {
        this.pageSize = capacity
        for (i in 0i64..pageCount) {
            let pg = PageData(pageSize)
            pages.add(pg)
            freePageNumbers.add(pages.size - 1)
        }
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

    /**
     * Read data from the transport into a buffer
     * @param buffer The buffer to read data into
     * @param offset Position in the buffer to start writing
     * @param len Number of bytes to read
     * @return The actual number of bytes read
     * @throws TTransportException if there is not enough data available
     */
    public override func read(buffer: Array<Byte>, offset: Int64, len: Int64): Int64 {
        if (len <= 0) {
            return 0
        }
        ensureReadBytesAvailable(len)

        if (pageNumbersQueue.isEmpty()) {
            return 0
        }

        let bytesToRead = len
        let arr = readInternal(bytesToRead)

        // Copy the data to the destination buffer
        arr.copyTo(buffer, 0, offset, arr.size)

        countConsumedMessageBytes(Int64(arr.size))
        return Int64(arr.size)
    }

    /**
     * Read data from the transport
     * @throws TTransportException if there is not enough data available
     */
    public func read(size: Int32): Data {
        ensureReadBytesAvailable(Int64(size))
        if (pageNumbersQueue.isEmpty()) {
            return Data(0, repeat: 0_u8)
        }
        let bytesToRead = Int64(size)
        if (bytesToRead == 0) {
            return Data(0, repeat: 0_u8)
        }
        let arr = readInternal(bytesToRead)
        countConsumedMessageBytes(bytesToRead)
        return Data(arr)
    }

    private func readInternal(size: Int): Array<Byte> {
        var result: ?Array<Byte> = None
        var bytesRead = 0i64
        while (bytesRead < size) {
            let page = getPageForRead()
            let bytesToReadFromPage = if (size - bytesRead < page.writePosition - page.readPosition) {
                size - bytesRead
            } else {
                page.writePosition - page.readPosition
            }
            let initialReadPosition = bytesRead
            if (page.readPosition + bytesToReadFromPage == page.writePosition) {
                let pageNumber = if (pageNumbersQueue.isEmpty()) {
                    0
                } else {
                    pageNumbersQueue.remove(at: 0)
                }
                freePageNumbers.add(pageNumber)
            }
            if (initialReadPosition == 0 && bytesToReadFromPage == size) {
                let slice = page.storage.slice(page.readPosition, bytesToReadFromPage)
                page.readPosition += bytesToReadFromPage
                bytesRead += bytesToReadFromPage
                return slice
            } else {
                if (initialReadPosition == 0) {
                    result = Array<Byte>(size, repeat: 0_u8)
                }
                page.storage.copyTo(result.getOrThrow(), page.readPosition, bytesRead, bytesToReadFromPage) // cjlint-ignore !G.ERR.03 - Avoid using the getOrThrow() function of the Option type. This is a transport for testing.
                page.readPosition += bytesToReadFromPage
                bytesRead += bytesToReadFromPage
            }
        }

        return result.getOrThrow() // cjlint-ignore !G.ERR.03 - Avoid using the getOrThrow() function of the Option type. This is a transport for testing.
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
            getPageForWrite()
        }
        var bytesWrite = 0
        while (bytesWrite < size) {
            let pageNumberLast = if (pageNumbersQueue.isEmpty()) {
                0
            } else {
                pageNumbersQueue[pageNumbersQueue.size - 1]
            }
            let lastPage = pages[pageNumberLast]
            let bytesToWriteToPage = if (size - bytesWrite < pageSize - lastPage.writePosition) {
                size - bytesWrite
            } else {
                pageSize - lastPage.writePosition
            }
            array.copyTo(lastPage.storage, bytesWrite, lastPage.writePosition, bytesToWriteToPage)
            lastPage.writePosition += bytesToWriteToPage
            bytesWrite += bytesToWriteToPage
            if (bytesWrite < size) {
                getPageForWrite()
            }
        }
    }

    private func getPageForWrite(): PageData {
        return if (!freePageNumbers.isEmpty()) {
            let pageNumber = freePageNumbers.remove(at: freePageNumbers.size - 1)
            let page = pages[pageNumber]
            page.reset()
            pageNumbersQueue.add(pageNumber)
            page
        } else {
            let page = PageData(pageSize)
            pages.add(page)
            pageNumbersQueue.add(pages.size - 1)
            page
        }
    }

    private func getPageForRead(): PageData {
        if (pageNumbersQueue.isEmpty()) {
            throw TTransportException("No page available for read") // cjlint-ignore !G.ERR.01 - The exception types that may be thrown should be described in the API comments.
        }
        return pages[pageNumbersQueue[0]]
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
