package thrift4cj

import stdx.log.Logger
import stdx.log.getGlobalLogger

/**
 * Abstract base class for process functions in Thrift services.
 * Handles the common processing logic for Thrift method calls.
 */
public abstract class ProcessFunction<ServiceInterface, InArg, OutArg> where InArg <: TSerializable<InArg>,
    OutArg <: TSerializable<OutArg> {
    private let methodName: String

    private static let LOGGER: Logger = getGlobalLogger()

    public init(name: String) {
        methodName = name
    }

    /**
     * @throws Exception if the protocol error occurs
     */
    public func process(seqid: Int32, iprot: TProtocol, oprot: TProtocol, iface: ServiceInterface): Unit {
        let args = try {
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
            let msg = ex.message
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

    protected func readArgsInstance(iprot: TProtocol): InArg

    public func getMethodName(): String {
        methodName
    }
}
