package thrift4cj

import stdx.log.Logger
import stdx.log.getGlobalLogger

/**
 * @brief Abstract base class for process functions in Thrift services
 * This class handles the common processing logic for Thrift method calls,
 * including protocol reading, error handling, and response writing.
 * @tparam ServiceInterface The type of the service interface
 * @tparam InArg The input argument type that must be serializable
 * @tparam OutArg The output argument type that must be serializable
 */
public abstract class ProcessFunction<ServiceInterface, InArg, OutArg> where InArg <: TSerializable<InArg>,
    OutArg <: TSerializable<OutArg> {
    private let methodName: String

    private static let LOGGER: Logger = getGlobalLogger()

    /**
     * @brief Constructs a new ProcessFunction instance
     * @param name The name of the method this process function handles
     */
    public init(name: String) {
        methodName = name
    }

    /**
     * @brief Processes a Thrift method call
     * This method handles the complete lifecycle of a Thrift method call including
     * reading arguments, processing the request, handling errors, and writing responses.
     * @param seqid The sequence ID of the message
     * @param iprot Input protocol for reading the request
     * @param oprot Output protocol for writing the response
     * @param iface The service interface instance to call the method on
     * @throws Exception if the protocol error occurs
     */
    public func process(seqid: Int32, iprot: TProtocol, oprot: TProtocol, iface: ServiceInterface): Unit { //cjlint-ignore !G.ITF.04 // The type of parameters is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.
        let args = try { //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
            readArgsInstance(iprot)
        } catch (e: TProtocolException) {
            iprot.readMessageEnd()
            oprot.writeMessageBegin(getMethodName(), TMessageType.EXCEPTION, seqid)
            TApplicationException(TApplicationException.PROTOCOL_ERROR, e.message).write(oprot)
            oprot.writeMessageEnd()
            oprot.getTransport().flush()
            return
        }
        iprot.readMessageEnd()
        var result: ?TSerializable<OutArg> = None
        var error: ?TApplicationException = None
        var msgType = TMessageType.REPLY

        try {
            result = processEndpoint(iface, args)
        } catch (ex: TTransportException) {
            LOGGER.error("Transport error while processing ${getMethodName()} ${ex.message}")
            throw ex
        } catch (ex: TApplicationException) {
            LOGGER.error("Internal application error processing ${getMethodName()} ${ex.message}")
            msgType = TMessageType.EXCEPTION
            error = ex
        } catch (ex: Exception) {
            let msg = ex.message //cjlint-ignore !G.VAR.02 // Prefer variable to follow the principle of minimizing scope.
            LOGGER.error("Internal error processing ${getMethodName()} ${msg}")
            if (rethrowUnhandledExceptions()) {
                throw Exception(msg)
            }
            if (!isOneway()) {
                error = TApplicationException(
                    TApplicationException.INTERNAL_ERROR,
                    "Internal error processing " + getMethodName()
                )
                msgType = TMessageType.EXCEPTION
            }
        }

        if (!isOneway()) {
            oprot.writeMessageBegin(getMethodName(), msgType, seqid)
            if (let Some(e) <- error) {
                e.write(oprot)
            } else if (let Some(r) <- result) {
                r.write(oprot)
            }
            oprot.writeMessageEnd()
            oprot.getTransport().flush()
        }
    }

    protected func rethrowUnhandledExceptions(): Bool {
        false
    }

    protected func isOneway(): Bool

    protected func processEndpoint(iface: ServiceInterface, args: InArg): OutArg

    protected func readArgsInstance(_ /* iprot */ : TProtocol): InArg //cjlint-ignore !G.ITF.04 // The type of parameter is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter.

    /**
     * @brief Gets the name of the method this process function handles
     * @return The method name
     */
    public func getMethodName(): String {
        methodName
    }
}
