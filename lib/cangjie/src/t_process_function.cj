package thrift4cj

import stdx.log.Logger
import stdx.log.getGlobalLogger

/**
 * Abstract base class for process functions in Thrift services.
 * Handles the common processing logic for Thrift method calls.
 */
public abstract class ProcessFunction<SERVICEINTERFACE, INARG, OUTARG> where INARG <: TSerializable<INARG>,
    OUTARG <: TSerializable<OUTARG> {
    private let methodName: String

    private static let LOGGER: Logger = getGlobalLogger()

    public init(methodName: String) {
        this.methodName = methodName
    }

    public func process(seqid: Int32, iprot: TProtocol, oprot: TProtocol, iface: SERVICEINTERFACE): Unit {
        let args = try {
            readArgsInstance(iprot)
        } catch (e: TProtocolException) {
            iprot.readMessageEnd()
            let x = TApplicationException(TApplicationException.PROTOCOL_ERROR, e.message)
            oprot.writeMessageBegin(this.getMethodName(), TMessageType.EXCEPTION, seqid)
            x.write(oprot)
            oprot.writeMessageEnd()
            oprot.getTransport().flush()
            return
        }
        iprot.readMessageEnd()
        var result: ?TSerializable<OUTARG> = None
        var error: ?TApplicationException = None
        var msgType = TMessageType.REPLY

        try {
            result = this.processEndpoint(iface, args)
        } catch (ex: TTransportException) {
            LOGGER.error("Transport error while processing ${this.getMethodName()} ${ex.message}")
            throw ex
        } catch (ex: TApplicationException) {
            LOGGER.error("Internal application error processing ${this.getMethodName()} ${ex.message}")
            msgType = TMessageType.EXCEPTION
            error = ex
        } catch (ex: Exception) {
            LOGGER.error("Internal error processing ${this.getMethodName()} ${ex.message}")
            if (this.rethrowUnhandledExceptions()) {
                throw Exception(ex.message)
            }
            if (!this.isOneway()) {
                error = TApplicationException(TApplicationException.INTERNAL_ERROR,
                    "Internal error processing " + this.getMethodName())
                msgType = TMessageType.EXCEPTION
            }
        }

        if (!this.isOneway()) {
            oprot.writeMessageBegin(this.getMethodName(), msgType, seqid)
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

    protected func processEndpoint(iface: SERVICEINTERFACE, args: INARG): OUTARG

    protected func readArgsInstance(iprot: TProtocol): INARG

    public func getMethodName(): String {
        this.methodName
    }
}
