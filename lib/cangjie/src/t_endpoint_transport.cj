package thrift4cj

/**
 * Base transport with endpoint-oriented message size tracking and configuration.
 */
public abstract class TEndpointTransport <: TTransport {
    private let configuration: TConfiguration

    protected var knownMessageSize: Int64 = 0

    protected var remainingMessageSize: Int64 = 0

    /**
     * Creates a new endpoint transport with the given configuration.
     */
    public init(config!: ?TConfiguration = None) {
        configuration = config ?? TConfiguration.DEFAULT

        // Initialize counters
        knownMessageSize = configuration.getMaxMessageSize()
        remainingMessageSize = knownMessageSize
    }

    /**
     * Resets remainingMessageSize to the configured maximum.
     *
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
     * Returns the configuration associated with this transport.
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
     * Returns the maximum allowed frame size from the configuration.
     */
    public func getMaxFrameSize(): Int {
        configuration.getMaxFrameSize()
    }

    /**
     * Updates the maximum allowed frame size in the configuration.
     */
    public func setMaxFrameSize(maxFrameSize: Int): Unit {
        configuration.setMaxFrameSize(maxFrameSize)
    }

    /**
     * Updates known message size (e.g., after reading a frame header) while
     * preserving already-consumed bytes.
     *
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
     * Throws if fewer than numBytes remain or if numBytes is negative.
     *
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

    public open override func flush(): Unit {
        this.resetConsumedMessageSize(-1)
    }

    /**
     * Consumes numBytes from the remaining message budget.
     *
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
