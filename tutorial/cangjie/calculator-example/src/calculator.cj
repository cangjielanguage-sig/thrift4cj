package thrift4cj_tutorial

import thrift4cj.TSerializable
import thrift4cj.TProtocol
import thrift4cj.TType
import thrift4cj.TField
import thrift4cj.TProtocolUtil
import thrift4cj.TBaseProcessor
import thrift4cj.ProcessFunction
import thrift4cj.TApplicationException
import thrift4cj.TException
import thrift4cj.TMessageType
import std.collection.HashMap

/**
 * Calculator service interface
 */
public interface Calculator <: SharedService {
    func ping(): Unit
    func add(num1: Int32, num2: Int32): Int32
    func calculate(logid: Int32, w: Work): Int32
    func zip(): Unit
}

/**
 * Calculator client implementation
 */
public class CalculatorClient <: Calculator {
    private let iprot: TProtocol
    private let oprot: TProtocol
    private var seqid: Int32 = 0

    public init(prot: TProtocol) {
        this.iprot = prot
        this.oprot = prot
    }

    public init(iprot: TProtocol, oprot: TProtocol) {
        this.iprot = iprot
        this.oprot = oprot
    }

    // SharedService implementation
    public func getStruct(key: Int32): SharedStruct {
        // Delegate to SharedService implementation
        // This would need to be implemented or delegated
        SharedStruct(key, Some("Default value"))
    }

    // Calculator methods
    public func ping(): Unit {
        send_ping()
        recv_ping()
    }

    private func send_ping(): Unit {
        let args = PingArgs()
        this.seqid++
        this.oprot.writeMessageBegin("ping", TMessageType.CALL, this.seqid)
        args.write(this.oprot)
        this.oprot.writeMessageEnd()
        this.oprot.getTransport().flush()
    }

    private func recv_ping(): Unit {
        let (name, messageType, sequenceID) = this.iprot.readMessageBegin()
        if (messageType == TMessageType.EXCEPTION) {
            let x = TApplicationException.read(this.iprot)
            this.iprot.readMessageEnd()
            throw x
        }
        if (sequenceID != this.seqid) {
            throw TApplicationException(TApplicationException.BAD_SEQUENCE_ID,
                "ping failed: out of sequence response: expected ${this.seqid} but got ${sequenceID}")
        }

        let result = PingResult.read(this.iprot)
        this.iprot.readMessageEnd()
    }

    public func add(num1: Int32, num2: Int32): Int32 {
        send_add(num1, num2)
        recv_add()
    }

    private func send_add(num1: Int32, num2: Int32): Unit {
        let args = AddArgs(num1, num2)
        this.seqid++
        this.oprot.writeMessageBegin("add", TMessageType.CALL, this.seqid)
        args.write(this.oprot)
        this.oprot.writeMessageEnd()
        this.oprot.getTransport().flush()
    }

    private func recv_add(): Int32 {
        let (name, messageType, sequenceID) = this.iprot.readMessageBegin()
        if (messageType == TMessageType.EXCEPTION) {
            let x = TApplicationException.read(this.iprot)
            this.iprot.readMessageEnd()
            throw x
        }
        if (sequenceID != this.seqid) {
            throw TApplicationException(TApplicationException.BAD_SEQUENCE_ID,
                "add failed: out of sequence response: expected ${this.seqid} but got ${sequenceID}")
        }

        let result = AddResult.read(this.iprot)
        this.iprot.readMessageEnd()

        if (result.isSetSuccess()) {
            if (let Some(successValue) <- result.getSuccess()) {
                return successValue
            }
        }
        throw TApplicationException(TApplicationException.MISSING_RESULT, "add failed: unknown result")
    }

    public func calculate(logid: Int32, w: Work): Int32 {
        send_calculate(logid, w)
        recv_calculate()
    }

    private func send_calculate(logid: Int32, w: Work): Unit {
        let args = CalculateArgs(logid, w)
        this.seqid++
        this.oprot.writeMessageBegin("calculate", TMessageType.CALL, this.seqid)
        args.write(this.oprot)
        this.oprot.writeMessageEnd()
        this.oprot.getTransport().flush()
    }

    private func recv_calculate(): Int32 {
        let (name, messageType, sequenceID) = this.iprot.readMessageBegin()
        if (messageType == TMessageType.EXCEPTION) {
            let x = TApplicationException.read(this.iprot)
            this.iprot.readMessageEnd()
            throw x
        }
        if (sequenceID != this.seqid) {
            throw TApplicationException(TApplicationException.BAD_SEQUENCE_ID,
                "calculate failed: out of sequence response: expected ${this.seqid} but got ${sequenceID}")
        }

        let result = CalculateResult.read(this.iprot)
        this.iprot.readMessageEnd()

        if (result.isSetSuccess()) {
            if (let Some(successValue) <- result.getSuccess()) {
                return successValue
            }
        }
        if (result.isSetOuch()) {
            if (let Some(ouchValue) <- result.getOuch()) {
                throw ouchValue
            }
        }
        throw TApplicationException(TApplicationException.MISSING_RESULT, "calculate failed: unknown result")
    }

    public func zip(): Unit {
        send_zip()
    }

    private func send_zip(): Unit {
        let args = ZipArgs()
        this.seqid++
        this.oprot.writeMessageBegin("zip", TMessageType.ONEWAY, this.seqid)
        args.write(this.oprot)
        this.oprot.writeMessageEnd()
        this.oprot.getTransport().flush()
    }
}

/**
 * Calculator processor implementation
 */
public class CalculatorProcessor <: TBaseProcessor<Calculator> {
    public init(service: Calculator) {
        super(service, HashMap<String, (Int32, TProtocol, TProtocol, Calculator) -> Unit>())
        let processMap = this.getProcessMapView()
        processMap.add("ping", PingProcessFunction().process)
        processMap.add("add", AddProcessFunction().process)
        processMap.add("calculate", CalculateProcessFunction().process)
        processMap.add("zip", ZipProcessFunction().process)
    }
}

/**
 * Process function for ping method
 */
public class PingProcessFunction <: ProcessFunction<Calculator, PingArgs, PingResult> {
    public init() {
        super("ping")
    }

    protected override func processEndpoint(iface: Calculator, args: PingArgs): PingResult {
        iface.ping()
        PingResult()
    }

    protected override func readArgsInstance(iprot: TProtocol): PingArgs {
        PingArgs.read(iprot)
    }

    protected override func isOneway(): Bool {
        false
    }
}

/**
 * Process function for add method
 */
public class AddProcessFunction <: ProcessFunction<Calculator, AddArgs, AddResult> {
    public init() {
        super("add")
    }

    protected override func processEndpoint(iface: Calculator, args: AddArgs): AddResult {
        let result = iface.add(args.getNum1(), args.getNum2())
        AddResult(Some(result))
    }

    protected override func readArgsInstance(iprot: TProtocol): AddArgs {
        AddArgs.read(iprot)
    }

    protected override func isOneway(): Bool {
        false
    }
}

/**
 * Process function for calculate method
 */
public class CalculateProcessFunction <: ProcessFunction<Calculator, CalculateArgs, CalculateResult> {
    public init() {
        super("calculate")
    }

    protected override func processEndpoint(iface: Calculator, args: CalculateArgs): CalculateResult {
        try {
            let w = args.getW()
            if (let Some(work) <- w) {
                let result = iface.calculate(args.getLogid(), work)
                CalculateResult(Some(result), None)
            } else {
                throw Exception("Work parameter is required")
            }
        } catch (ex: Exception) {
            if (ex is InvalidOperation) {
                let invalidOp = (ex as InvalidOperation).getOrThrow()
                CalculateResult(None, invalidOp)
            } else {
                throw ex
            }
        }
    }

    protected override func readArgsInstance(iprot: TProtocol): CalculateArgs {
        CalculateArgs.read(iprot)
    }

    protected override func isOneway(): Bool {
        false
    }
}

/**
 * Process function for zip method
 */
public class ZipProcessFunction <: ProcessFunction<Calculator, ZipArgs, PingResult> {
    public init() {
        super("zip")
    }

    protected override func processEndpoint(iface: Calculator, args: ZipArgs): PingResult {
        iface.zip()
        PingResult()
    }

    protected override func readArgsInstance(iprot: TProtocol): ZipArgs {
        ZipArgs.read(iprot)
    }

    protected override func isOneway(): Bool {
        true
    }
}
