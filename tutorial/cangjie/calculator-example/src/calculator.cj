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
public class CalculatorClient <: SharedServiceClient & Calculator {
    public init(prot: TProtocol) {
        super(prot)
    }

    public init(iprot: TProtocol, oprot: TProtocol) {
        super(iprot, oprot)
    }
    // Calculator methods
    public func ping(): Unit {
        send_ping()
        recv_ping()
    }

    private func send_ping(): Unit {
        let args = PingArgs()
        sendBase("ping", args)
    }

    private func recv_ping(): Unit {
        receiveBase(PingResult.read, "ping")
    }

    public func add(num1: Int32, num2: Int32): Int32 {
        send_add(num1, num2)
        recv_add()
    }

    private func send_add(num1: Int32, num2: Int32): Unit {
        let args = AddArgs(num1, num2)
        sendBase("add", args)
    }

    private func recv_add(): Int32 {
        let result = receiveBase(AddResult.read, "add")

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
        sendBase("calculate", args)
    }

    private func recv_calculate(): Int32 {
        let result = receiveBase(CalculateResult.read, "calculate")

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
        sendBase("zip", args)
    }
}

/**
 * Calculator processor implementation
 */
public class CalculatorProcessor <: SharedServiceProcessor<Calculator> {
    public init(service: Calculator) {
        super(service)
        this.processMap.add("ping", PingProcessFunction().process)
        this.processMap.add("add", AddProcessFunction().process)
        this.processMap.add("calculate", CalculateProcessFunction().process)
        this.processMap.add("zip", ZipProcessFunction().process)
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
