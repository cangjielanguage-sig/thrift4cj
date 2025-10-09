package thrift4cj

/**
 * @brief Base transport with endpoint-oriented message size tracking and configuration
 * This abstract class provides message size tracking capabilities for Thrift transports.
 * It includes configuration support, message size limits, and consumption tracking
 * to prevent resource exhaustion attacks and ensure proper message handling.
 */
public abstract class TEndpointTransport <: TTransport {
    private let configuration: TConfiguration

    protected var knownMessageSize: Int64 = 0

    protected var remainingMessageSize: Int64 = 0

    /**
     * @brief Creates a new endpoint transport with the given configuration
     * @param config Optional configuration object (uses default if None)
     */
    public init(config!: ?TConfiguration = None) {
        configuration = config ?? TConfiguration.DEFAULT

        // Initialize counters
        knownMessageSize = configuration.getMaxMessageSize()
        remainingMessageSize = knownMessageSize
    }

    /**
     * Resets remainingMessageSize to the configured maximum.
     * @throws TTransportException when attempting to grow beyond known size
     */
    protected func resetConsumedMessageSize(newSize: Int64): Unit {
        if (newSize < 0) {
            knownMessageSize = getMaxMessageSize()
            remainingMessageSize = knownMessageSize
            return
        }
        if (newSize > knownMessageSize) {
            throw TTransportException(
                TTransportException.MESSAGE_SIZE_LIMIT,
                "Message size exceeds limit: ${getMaxMessageSize()}"
            )
        }
        knownMessageSize = newSize
        remainingMessageSize = newSize
    }

    /**
     * @brief Returns the configuration associated with this transport
     * @return The TConfiguration object used by this transport
     */
    public func getConfiguration(): TConfiguration {
        configuration
    }

    /**
     * Returns the maximum allowed message size from the configuration.
     */
    protected func getMaxMessageSize(): Int64 {
        Int64(configuration.getMaxMessageSize())
    }

    /**
     * @brief Returns the maximum allowed frame size from the configuration
     * @return The maximum allowed frame size in bytes
     */
    public func getMaxFrameSize(): Int {
        configuration.getMaxFrameSize()
    }

    /**
     * @brief Updates the maximum allowed frame size in the configuration
     * @param maxFrameSize The new maximum allowed frame size in bytes
     */
    public func setMaxFrameSize(maxFrameSize: Int): Unit {
        configuration.setMaxFrameSize(maxFrameSize)
    }

    /**
     * @brief Updates known message size while preserving already-consumed bytes
     * This method is typically called after reading a frame header to update
     * the known message size while preserving the count of already-consumed bytes.
     * @param size The new known message size (0 to reset to maximum)
     * @throws TTransportException when new size is invalid or limits exceeded
     */
    public func updateKnownMessageSize(size: Int64): Unit {
        let consumed = knownMessageSize - remainingMessageSize
        resetConsumedMessageSize(if (size == 0) {
            -1
        } else {
            size
        })
        countConsumedMessageBytes(consumed)
    }

    /**
     * @brief Ensures that the specified number of bytes are available for reading
     * Throws an exception if fewer than the requested number of bytes remain
     * or if the requested number is negative.
     * @param numBytes The number of bytes that must be available
     * @throws TTransportException when remaining capacity is insufficient
     */
    public func ensureReadBytesAvailable(numBytes: Int64): Unit {
        if (remainingMessageSize < numBytes || numBytes < 0) {
            throw TTransportException(
                TTransportException.MESSAGE_SIZE_LIMIT,
                "Message size exceeds limit: ${getMaxMessageSize()}"
            )
        }
    }

    /**
     * @brief Flushes the transport and resets message size tracking
     * This method resets the consumed message size to the maximum allowed,
     * effectively clearing the current message tracking state.
     */
    public open override func flush(): Unit {
        this.resetConsumedMessageSize(-1)
    }

    /**
     * Consumes numBytes from the remaining message budget.
     * @throws TTransportException when consumption exceeds remaining bytes
     */
    protected func countConsumedMessageBytes(numBytes: Int64): Unit {
        if (remainingMessageSize >= numBytes) {
            remainingMessageSize -= numBytes
        } else {
            remainingMessageSize = 0
            throw TTransportException(
                TTransportException.MESSAGE_SIZE_LIMIT,
                "Message size exceeds limit: ${getMaxMessageSize()}"
            )
        }
    }
}
