package thrift4cj

import stdx.log.Logger
import stdx.log.getGlobalLogger

/**
 * Simple server implementation that handles one client at a time.
 * This server accepts connections, processes requests, and handles errors gracefully.
 */
public class TSimpleServer <: TServer {
    private static let LOGGER: Logger = getGlobalLogger()
    private let serverTransport: TServerTransport
    private let args: ServerArgs

    private var serving: Bool = false
    private var stopped: Bool = false

    public init(args: ServerArgs) {
        this.serverTransport = args.serverTransport
        this.args = args
    }

    public func serve(): Unit {
        this.serverTransport.listen()

        this.serving = true

        while (!this.stopped) {
            try {
                let client = this.serverTransport.accept()
                spawn {
                    try {
                        let processor = args.processor(client)
                        let inputTransport = args.inputTransport(client)
                        let outputTransport = args.outputTransport(client)
                        let inputProtocol = args.inputProtocol(inputTransport)
                        let outputProtocol = args.outputProtocol(outputTransport)
                        // Process requests until client disconnects
                        while (true) {
                            processor.process(inputProtocol, outputProtocol)
                        }
                    } catch (e: TException) {
                        // Client died, just move on
                        LOGGER.debug("Client transportation exception: ${e.message}")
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

    public func stop(): Unit {
        this.stopped = true
        this.serverTransport.interrupt()
    }

    public func isServing(): Bool {
        this.serving
    }

    public func getShouldStop(): Bool {
        this.stopped
    }

    public func setShouldStop(shouldStop: Bool): Unit {
        this.stopped = shouldStop
    }
}
