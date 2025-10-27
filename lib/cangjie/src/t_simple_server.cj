package thrift4cj

import stdx.log.Logger
import stdx.log.getGlobalLogger
import std.sync.Semaphore

/**
 * @brief Simple server implementation that handles one client at a time.
 * This server accepts connections, processes requests, and handles errors gracefully.
 * Uses a single-threaded approach with spawned tasks for each client connection.
 */
public class TSimpleServer <: TServer {
    private static let LOGGER: Logger = getGlobalLogger()
    private let serverTransport: TServerTransport
    private let args: ServerArgs

    private var serving: Bool = false
    private var stopped: Bool = false

    /**
     * @brief Creates a new TSimpleServer with the specified configuration.
     * @param args Server configuration including transport, processor, and protocol factories
     */
    public init(args: ServerArgs) {
        this.serverTransport = args.serverTransport
        this.args = args
    }

    /**
     * @brief Start the server and begin accepting client connections.
     * Runs in a loop accepting connections and spawning tasks to handle each client.
     * Each client is processed independently in its own task.
     */
    public func serve(): Unit {
        this.serverTransport.listen()

        this.serving = true
        let semaphore = Semaphore(args.maxParallelRequests) //cjlint-ignore !G.VAR.02 // Semaphore needs to be accessible in spawned tasks
        while (!this.stopped) {
            try {
                semaphore.acquire()
                let client = this.serverTransport.accept() //cjlint-ignore !G.VAR.02 // Client needs to be captured by spawned task
                spawn {
                    try (input = args.inputTransport(client), output = args.outputTransport(client)) { //cjlint-ignore !G.VAR.02 // Variables used throughout client handling
                        let processor = args.processor(client) //cjlint-ignore !G.VAR.02 // Processor used in loop
                        let inputProtocol = args.inputProtocol(input) //cjlint-ignore !G.VAR.02 // Protocol used in loop
                        let outputProtocol = args.outputProtocol(output) //cjlint-ignore !G.VAR.02 // Protocol used in loop
                        // Process requests until client disconnects
                        while (true) {
                            processor.process(inputProtocol, outputProtocol)
                        }
                    } catch (e: TException) {
                        // Client died, just move on
                        LOGGER.debug("Client transportation exception: ${e.message}")
                    } finally {
                        semaphore.release()
                    }
                }
            } catch (e: TTransportException) {
                // Client died, just move on
                LOGGER.debug("Client transportation exception: ${e.message}")
            } catch (e: TException) {
                if (!this.stopped) {
                    LOGGER.error("Thrift error occurred during processing of message: ${e.message}")
                }
            } catch (e: Exception) {
                if (!this.stopped) {
                    LOGGER.error("Error occurred during processing of message: ${e.message}")
                }
            }
        }

        this.serving = false
    }

    /**
     * @brief Stop the server and interrupt the server transport.
     * Sets the stopped flag and interrupts the server transport to break out of the accept loop.
     */
    public func stop(): Unit {
        this.stopped = true
        this.serverTransport.interrupt()
    }

    /**
     * @brief Check if the server is currently serving.
     * @return True if the server is actively serving requests
     */
    public func isServing(): Bool {
        this.serving
    }

    /**
     * @brief Check if the server should stop.
     * @return True if the server is scheduled to stop
     */
    public func getShouldStop(): Bool {
        this.stopped
    }

    /**
     * @brief Set whether the server should stop.
     * @param shouldStop True to signal the server to stop, false otherwise
     */
    public func setShouldStop(shouldStop: Bool): Unit {
        this.stopped = shouldStop
    }
}
