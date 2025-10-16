package thrift4cj

import std.core.Collection
import std.core.Iterator
import std.collection.ArrayList
import std.convert.Parsable

// cjlint-ignore -start !G.ITF.04
/**
 * @brief Thrift JSON protocol (version 1) implementation
 * This protocol provides JSON-based serialization for Thrift data structures.
 * No built-in JSON parser is used - all parsing and emitting is done manually
 * to ensure compatibility and control over the JSON format.
 */
public class TJSONProtocol <: TProtocol {
    /**
     * @brief JSON colon character ":"
     */
    public static let COLON: Data = ":".toData()
    /**
     * @brief JSON comma character ","
     */
    public static let COMMA: Data = ",".toData()
    /**
     * @brief JSON quote character "\""
     */
    public static let QUOTE: Data = "\"".toData()
    /**
     * @brief JSON backslash character "\\"
     */
    public static let BACKSLASH: Data = "\\".toData()
    /**
     * @brief JSON left brace character "{"
     */
    public static let LEFT_BRACE: Data = "{".toData()
    /**
     * @brief JSON right brace character "}"
     */
    public static let RIGHT_BRACE: Data = "}".toData()
    /**
     * @brief JSON left bracket character "["
     */
    public static let LEFT_BRACKET: Data = "[".toData()
    /**
     * @brief JSON right bracket character "]"
     */
    public static let RIGHT_BRACKET: Data = "]".toData()

    /**
     * @brief Quote byte (0x22) for JSON escaping
     */
    public static let QUOTE_BYTE: Data = [0x22u8].toData()

    /**
     * @brief Backslash byte (0x5C) for JSON escaping
     */
    public static let BACKSLASH_BYTE: Data = [0x5Cu8].toData()

    /**
     * @brief Prebuilt two-byte escape sequences to reduce write calls
     */
    public static let ESC_QUOTE: Data = [0x5Cu8, 0x22u8].toData() // \"
    public static let ESC_BACKSLASH: Data = [0x5Cu8, 0x5Cu8].toData() // \\
    public static let ESC_B: Data = [0x5Cu8, 0x62u8].toData() // \\b
    public static let ESC_F: Data = [0x5Cu8, 0x66u8].toData() // \\f
    public static let ESC_N: Data = [0x5Cu8, 0x6Eu8].toData() // \\n
    public static let ESC_R: Data = [0x5Cu8, 0x72u8].toData() // \\r
    public static let ESC_T: Data = [0x5Cu8, 0x74u8].toData() // \\t

    /**
     * @brief Character '0' byte (0x30) for JSON escaping
     */
    public static let CHAR_0: Data = [0x30u8].toData()
    /**
     * @brief Character 'b' byte (0x62) for JSON escaping
     */
    public static let CHAR_B: Data = [0x62u8].toData()
    /**
     * @brief Character 'f' byte (0x66) for JSON escaping
     */
    public static let CHAR_F: Data = [0x66u8].toData()
    /**
     * @brief Character 'n' byte (0x6E) for JSON escaping
     */
    public static let CHAR_N: Data = [0x6Eu8].toData()
    /**
     * @brief Character 'r' byte (0x72) for JSON escaping
     */
    public static let CHAR_R: Data = [0x72u8].toData()
    /**
     * @brief Character 't' byte (0x74) for JSON escaping
     */
    public static let CHAR_T: Data = [0x74u8].toData()
    /**
     * @brief Character 'u' byte (0x75) for JSON escaping
     */
    public static let CHAR_U: Data = [0x75u8].toData()

    private static let VERSION: Int32 = 1

    private let transport: TTransport

    private let reader: TJSONLookaheadReader

    private var currentContext: TJSONBaseContext

    /**
     * @brief Create JSON protocol with transport
     * @param transport The underlying transport for reading and writing JSON data
     */
    public init(transport: TTransport) {
        this.transport = transport
        reader = TJSONLookaheadReader(transport)
        currentContext = TJSONBaseContext()
    }

    /**
     * @brief Get the underlying transport used by this protocol
     * @return The transport instance
     */
    public func getTransport(): TTransport {
        transport
    }

    /**
     * @brief Begin reading a message header from the stream
     * @return Tuple of (message name, message type, sequence id)
     * @throws TProtocolException on malformed data or bad version
     */
    public func readMessageBegin(): (String, TMessageType, Int32) {
        resetContext()
        readJsonArrayStart()

        let version = readJsonInteger()
        if (Int32(version) != VERSION) {
            throw TProtocolException(TProtocolException.BAD_VERSION, "Bad version")
        }

        let name = readJsonString(false)
        let mtype = readJsonInteger()
        let seqid = readJsonInteger()

        (name, intToMessageType(Int32(mtype)), Int32(seqid))
    }

    /**
     * @brief Finish reading a message header (closes array context)
     */
    public func readMessageEnd(): Unit {
        readJsonArrayEnd()
    }

    /**
     * @brief Begin reading a struct
     * @return Empty name for JSON protocol
     */
    public func readStructBegin(): String {
        readJsonObjectStart()
        String.empty
    }

    /**
     * @brief Finish reading a struct
     */
    public func readStructEnd(): Unit {
        readJsonObjectEnd()
    }

    /**
     * @brief Begin reading a field
     * @return TField with field information, or STOP if '}' encountered
     */
    public func readFieldBegin(): TField {
        // If next non-space is '}', we're done
        let ch = reader.peek()
        if (ch == TJSONProtocol.RIGHT_BRACE[0]) {
            return TField(String.empty, TType.STOP, 0i16)
        }

        let fieldId = Int16(readJsonInteger())
        readJsonObjectStart()
        let fieldTypeName = readJsonString(false)
        let fieldType = typeNameToType(fieldTypeName)
        TField(String.empty, fieldType, fieldId)
    }

    /**
     * @brief Finish reading a field value
     */
    public func readFieldEnd(): Unit {
        readJsonObjectEnd()
    }

    /**
     * @brief Begin reading a map header
     * @return Tuple of (keyType, valueType, count)
     */
    public func readMapBegin(): (TType, TType, Int32) {
        readJsonArrayStart()
        let kName = readJsonString(false)
        let kType = typeNameToType(kName)
        let vName = readJsonString(false)
        let vType = typeNameToType(vName)
        let count = readJsonInteger()

        ensureReadBytesAvailable(kType, vType, count)

        readJsonObjectStart()
        (kType, vType, Int32(count))
    }

    /**
     * @brief Finish reading a map (closes object and header array)
     */
    public func readMapEnd(): Unit {
        readJsonObjectEnd()
        readJsonArrayEnd()
    }

    /**
     * @brief Begin reading a set header
     * @return Tuple of (elemType, count)
     */
    public func readSetBegin(): (TType, Int32) {
        readJsonArrayStart()
        let eName = readJsonString(false)
        let eType = typeNameToType(eName)
        let count = readJsonInteger()

        ensureReadBytesAvailable(eType, count)
        (eType, Int32(count))
    }

    /**
     * @brief Finish reading a set
     */
    public func readSetEnd(): Unit {
        readJsonArrayEnd()
    }

    /**
     * @brief Begin reading a list header
     * @return Tuple of (elemType, count)
     */
    public func readListBegin(): (TType, Int32) {
        readJsonArrayStart()
        let eName = readJsonString(false)
        let eType = typeNameToType(eName)
        let count = readJsonInteger()

        ensureReadBytesAvailable(eType, count)
        (eType, Int32(count))
    }

    /**
     * @brief Finish reading a list
     */
    public func readListEnd(): Unit {
        readJsonArrayEnd()
    }

    /**
     * @brief Read a boolean value
     * @return Boolean value read from JSON
     */
    public func readBool(): Bool {
        readJsonInteger() != 0
    }

    /**
     * @brief Read binary data encoded as base64 string
     * @return Binary data decoded from base64
     */
    public func readBinary(): Data {
        readJsonBase64()
    }

    /**
     * @brief Read a byte value
     * @return Byte value read from JSON
     */
    public func readByte(): Byte {
        UInt8(Int64(readJsonInteger()) & 0xFF_i64)
    }

    /**
     * @brief Read a 16-bit integer
     * @return 16-bit integer value read from JSON
     */
    public func readInt16(): Int16 {
        Int16(readJsonInteger())
    }

    /**
     * @brief Read a 32-bit integer
     * @return 32-bit integer value read from JSON
     */
    public func readInt32(): Int32 {
        Int32(readJsonInteger())
    }

    /**
     * @brief Read a 64-bit integer
     * @return 64-bit integer value read from JSON
     */
    public func readInt64(): Int64 {
        readJsonInteger()
    }

    /**
     * @brief Read a double-precision floating point number
     * @return Double-precision floating point value read from JSON
     */
    public func readFloat64(): Float64 {
        readJsonDouble()
    }

    /**
     * @brief Read a string value
     * @return String value read from JSON
     */
    public func readString(): String {
        readJsonString(false)
    }

    /**
     * @brief Read a message type encoded as integer
     * @return Message type read from JSON
     */
    public func readMessageType(): TMessageType {
        intToMessageType(Int32(readJsonInteger()))
    }

    /**
     * @brief Begin writing a message header
     * @param name Message name
     * @param messageType Type of message
     * @param sequenceID Sequence identifier
     */
    public func writeMessageBegin(name: String, messageType: TMessageType, sequenceID: Int32): Unit {
        resetContext()
        writeJsonArrayStart()
        writeJsonInteger(Int64(VERSION))
        writeJsonString(name)
        writeJsonInteger(Int64(messageType.toInt32()))
        writeJsonInteger(Int64(sequenceID))
    }

    /**
     * @brief Finish writing a message header
     */
    public func writeMessageEnd(): Unit {
        writeJsonArrayEnd()
    }

    /**
     * @brief Begin writing a struct
     * @param name Struct name (ignored by JSON protocol)
     */
    public func writeStructBegin(name: String): Unit {
        _ = name
        writeJsonObjectStart()
    }

    /**
     * @brief Finish writing a struct
     */
    public func writeStructEnd(): Unit {
        writeJsonObjectEnd()
    }

    /**
     * @brief Begin writing a field header
     * @param field Field information to write
     */
    public func writeFieldBegin(field: TField): Unit {
        writeJsonInteger(Int64(field.id))
        writeJsonObjectStart()
        writeJsonString(typeToTypeName(field.fieldType))
    }

    /**
     * @brief Write STOP field (no-op body)
     */
    public func writeFieldStop(): Unit {}

    /**
     * @brief Finish writing a field value
     */
    public func writeFieldEnd(): Unit {
        writeJsonObjectEnd()
    }

    /**
     * @brief Begin writing a map header
     * @param keyType Type of map keys
     * @param valueType Type of map values
     * @param size Number of elements in the map
     */
    public func writeMapBegin(keyType: TType, valueType: TType, size: Int32): Unit {
        writeJsonArrayStart()
        writeJsonString(typeToTypeName(keyType))
        writeJsonString(typeToTypeName(valueType))
        writeJsonInteger(Int64(size))
        writeJsonObjectStart()
    }

    /**
     * @brief Finish writing a map
     */
    public func writeMapEnd(): Unit {
        writeJsonObjectEnd()
        writeJsonArrayEnd()
    }

    /**
     * @brief Begin writing a set header
     * @param elementType Type of set elements
     * @param size Number of elements in the set
     */
    public func writeSetBegin(elementType: TType, size: Int32): Unit {
        writeJsonArrayStart()
        writeJsonString(typeToTypeName(elementType))
        writeJsonInteger(Int64(size))
    }

    /**
     * @brief Finish writing a set
     */
    public func writeSetEnd(): Unit {
        writeJsonArrayEnd()
    }

    /**
     * @brief Begin writing a list header
     * @param elementType Type of list elements
     * @param size Number of elements in the list
     */
    public func writeListBegin(elementType: TType, size: Int32): Unit {
        writeJsonArrayStart()
        writeJsonString(typeToTypeName(elementType))
        writeJsonInteger(Int64(size))
    }

    /**
     * @brief Finish writing a list
     */
    public func writeListEnd(): Unit {
        writeJsonArrayEnd()
    }

    /**
     * @brief Write a boolean value
     * @param value Boolean value to write
     */
    public func writeBool(value: Bool): Unit {
        writeJsonInteger(if (value) {
            1_i64
        } else {
            0_i64
        })
    }

    /**
     * @brief Write binary data encoded as base64 string
     * @param data Binary data to encode and write
     */
    public func writeBinary(data: Data): Unit {
        writeJsonBase64(data)
    }

    /**
     * @brief Write a byte value
     * @param value Byte value to write
     */
    public func writeByte(value: Byte): Unit {
        writeJsonInteger(Int64(Int32(value)))
    }

    /**
     * @brief Write a 16-bit integer value
     * @param value 16-bit integer value to write
     */
    public func writeInt16(value: Int16): Unit {
        writeJsonInteger(Int64(value))
    }

    /**
     * @brief Write a 32-bit integer value
     * @param value 32-bit integer value to write
     */
    public func writeInt32(value: Int32): Unit {
        writeJsonInteger(Int64(value))
    }

    /**
     * @brief Write a 64-bit integer value
     * @param value 64-bit integer value to write
     */
    public func writeInt64(value: Int64): Unit {
        writeJsonInteger(value)
    }

    /**
     * @brief Write a double-precision floating point value
     * @param value Double-precision floating point value to write
     */
    public func writeFloat64(value: Float64): Unit {
        writeJsonDouble(value)
    }

    /**
     * @brief Write a string value
     * @param value String value to write
     */
    public func writeString(value: String): Unit {
        writeJsonString(value)
    }

    /**
     * @brief Read UUID from JSON as a hyphenated string
     * @return UUID value read from JSON
     */
    public func readUuid(): UUID {
        let s = readString()
        UUID(s)
    }

    /**
     * @brief Write UUID to JSON as a hyphenated string
     * @param uuid UUID value to write
     */
    public func writeUuid(uuid: UUID): Unit {
        writeString(uuid.toString())
    }

    private func resetContext(): Unit {
        currentContext = TJSONBaseContext()
        reader.reset()
    }

    func writeJSONColon(): Unit {
        transport.write(TJSONProtocol.COLON)
    }

    func writeJSONComma(): Unit {
        transport.write(TJSONProtocol.COMMA)
    }

    private func writeJSONQuote(): Unit {
        transport.write(TJSONProtocol.QUOTE)
    }

    private func writeJSONBackslash(): Unit {
        transport.write(TJSONProtocol.BACKSLASH)
    }

    private func writeJSONLeftBrace(): Unit {
        transport.write(TJSONProtocol.LEFT_BRACE)
    }

    private func writeJSONRightBrace(): Unit {
        transport.write(TJSONProtocol.RIGHT_BRACE)
    }

    private func writeJSONLeftBracket(): Unit {
        transport.write(TJSONProtocol.LEFT_BRACKET)
    }

    private func writeJSONRightBracket(): Unit {
        transport.write(TJSONProtocol.RIGHT_BRACKET)
    }

    /**
     * @brief Read and verify an expected punctuation character.
     * @throws TProtocolException if an unexpected character is encountered
     */
    func readJsonSyntaxChar(expected: Byte): Unit {
        let ch = reader.read()
        if (ch != expected) {
            throw TProtocolException(TProtocolException.INVALID_DATA,
                "Unexpected character expected ${Rune(expected)} actual ${Rune(ch)}")
        }
    }

    private func writeJsonString(value: String): Unit {
        currentContext.writeConditionalDelimiter()
        writeJSONQuote()
        let bytes = value.toArray()
        var i: Int64 = 0
        let n: Int64 = Int64(bytes.size)
        var spanStart: Int64 = 0
        while (i < n) {
            let b = bytes[i]
            var escaped = false
            if (b == 0x22u8) { // '"'
                if (i > spanStart) {
                    transport.write(Data(bytes.slice(spanStart, i - spanStart)))
                }
                transport.write(TJSONProtocol.ESC_QUOTE)
                spanStart = i + 1
                escaped = true
            } else if (b == 0x5Cu8) { // '\\'
                if (i > spanStart) {
                    transport.write(Data(bytes.slice(spanStart, i - spanStart)))
                }
                transport.write(TJSONProtocol.ESC_BACKSLASH)
                spanStart = i + 1
                escaped = true
            } else if (b == 0x08u8) { // \b
                if (i > spanStart) {
                    transport.write(Data(bytes.slice(spanStart, i - spanStart)))
                }
                transport.write(TJSONProtocol.ESC_B)
                spanStart = i + 1
                escaped = true
            } else if (b == 0x0Cu8) { // \f
                if (i > spanStart) {
                    transport.write(Data(bytes.slice(spanStart, i - spanStart)))
                }
                transport.write(TJSONProtocol.ESC_F)
                spanStart = i + 1
                escaped = true
            } else if (b == 0x0Au8) { // \n
                if (i > spanStart) {
                    transport.write(Data(bytes.slice(spanStart, i - spanStart)))
                }
                transport.write(TJSONProtocol.ESC_N)
                spanStart = i + 1
                escaped = true
            } else if (b == 0x0Du8) { // \r
                if (i > spanStart) {
                    transport.write(Data(bytes.slice(spanStart, i - spanStart)))
                }
                transport.write(TJSONProtocol.ESC_R)
                spanStart = i + 1
                escaped = true
            } else if (b == 0x09u8) { // \t
                if (i > spanStart) {
                    transport.write(Data(bytes.slice(spanStart, i - spanStart)))
                }
                transport.write(TJSONProtocol.ESC_T)
                spanStart = i + 1
                escaped = true
            } else if (b < 0x20u8) { // control -> \u00xx
                if (i > spanStart) {
                    transport.write(Data(bytes.slice(spanStart, i - spanStart)))
                }
                writeJSONBackslash()
                transport.write(TJSONProtocol.CHAR_U)
                transport.write(TJSONProtocol.CHAR_0)
                transport.write(TJSONProtocol.CHAR_0)
                let hi = ((b >> 4) & 0x0Fu8)
                let lo = (b & 0x0Fu8)
                transport.write(byteToHexLower(hi))
                transport.write(byteToHexLower(lo))
                spanStart = i + 1
                escaped = true
            }
            // If not escaped, we continue the span
            i = i + 1
        }
        if (i > spanStart) {
            transport.write(Data(bytes.slice(spanStart, i - spanStart)))
        }
        writeJSONQuote()
    }

    /**
     * @brief Read a JSON string and unescape sequences (including \uXXXX and surrogate pairs).
     * @throws TProtocolException on invalid escapes or unmatched surrogates
     */
    // cjlint-ignore -start !G.FUN.01
    private func readJsonString(skipContext: Bool): String {
        return String.fromUtf8(readJsonStringAsData(skipContext))
    }
    // cjlint-ignore -end !G.FUN.01

    /**
     * @brief Read a JSON string and unescape sequences (including \uXXXX and surrogate pairs).
     * @throws TProtocolException on invalid escapes or unmatched surrogates
     */
    // cjlint-ignore -start !G.FUN.01
    private func readJsonStringAsData(skipContext: Bool): Data {
        if (!skipContext) {
            currentContext.readConditionalDelimiter()
        }
        readJsonSyntaxChar(QUOTE[0])
        var bytes = ArrayList<Byte>()
        var pendingHigh: Int32 = -1

        while (true) {
            let ch = reader.read()
            if (ch == QUOTE[0]) {
                break
            }

            if (ch != BACKSLASH[0]) {
                bytes.add(ch)
                continue
            }

            // escaped
            let e = reader.read()
            if (e != CHAR_U[0]) {
                let mapped = mapSimpleEscape(e)
                bytes.add(mapped)
                continue
            }

            // \uXXXX
            let d0 = reader.read()
            let d1 = reader.read()
            let d2 = reader.read()
            let d3 = reader.read()
            let code = (hexToVal(d0) << 12) | (hexToVal(d1) << 8) | (hexToVal(d2) << 4) | hexToVal(d3)
            if (code < 0) {
                throw TProtocolException(TProtocolException.INVALID_DATA, "Invalid unicode escape")
            }
            let u = Int32(code)
            if (u >= 0xD800 && u <= 0xDBFF) { // high surrogate
                if (pendingHigh != -1) {
                    throw TProtocolException(TProtocolException.INVALID_DATA, "Unexpected high surrogate")
                }
                pendingHigh = u
                continue
            } else if (u >= 0xDC00 && u <= 0xDFFF) { // low surrogate
                if (pendingHigh == -1) {
                    throw TProtocolException(TProtocolException.INVALID_DATA, "Unexpected low surrogate")
                }
                let cp = 0x10000 + ((pendingHigh - 0xD800) << 10) + (u - 0xDC00)
                encodeCodePointToUtf8Into(bytes, Int32(cp))
                pendingHigh = -1
            } else {
                encodeCodePointToUtf8Into(bytes, u)
            }
        }

        if (pendingHigh != -1) {
            throw TProtocolException(TProtocolException.INVALID_DATA, "Expected low surrogate")
        }
        return Data(bytes.toArray())
    }
    // cjlint-ignore -end !G.FUN.01

    private func writeJsonInteger(num: Int64): Unit {
        currentContext.writeConditionalDelimiter()
        let needQuote = currentContext.escapeNumbers()
        if (needQuote) {
            writeJSONQuote()
        }
        transport.write(num.toString().toData())
        if (needQuote) {
            writeJSONQuote()
        }
    }

    private func readJsonInteger(): Int64 {
        currentContext.readConditionalDelimiter()
        var quoted = false
        if (reader.peek() == QUOTE[0]) {
            quoted = true
            readJsonSyntaxChar(QUOTE[0])
        }
        let s = readJsonNumericChars()
        if (quoted) {
            readJsonSyntaxChar(QUOTE[0])
        }
        Int64.parse(s)
    }

    private func writeJsonDouble(value: Float64): Unit {
        currentContext.writeConditionalDelimiter()
        let s = value.toString()
        let startsWithNOrI = (s.size > 0 && (s[0..1] == "N" || s[0..1] == "I"))
        let startsWithMinusI = (s.size > 1 && s[0..1] == "-" && s[1..2] == "I")
        let special = startsWithNOrI || startsWithMinusI
        let needQuote = special || currentContext.escapeNumbers()
        if (needQuote) {
            writeJSONQuote()
        }
        transport.write(s.toData())
        if (needQuote) {
            writeJSONQuote()
        }
    }

    private func readJsonDouble(): Float64 {
        currentContext.readConditionalDelimiter()
        if (reader.peek() == QUOTE[0]) {
            let s = readJsonString(true)
            // numeric in quotes
            Float64.parse(s)
        } else {
            let s = readJsonNumericChars()
            Float64.parse(s)
        }
    }

    private func writeJsonBase64(data: Data): Unit {
        currentContext.writeConditionalDelimiter()
        writeJSONQuote()

        let input = data.toArray()
        let inputLen = Int32(input.size)
        let outputLen = ((inputLen + 2) / 3) * 4 // Calculate output length
        let output: Array<UInt8> = Array(Int64(outputLen), repeat: 0u8)

        var inputOff = Int32(0)
        var outputOff = Int32(0)

        // Encode 3-byte chunks
        while (inputOff + 3 <= inputLen) {
            TBase64Utils.encode(input, inputOff, 3, output, outputOff)
            inputOff = inputOff + 3
            outputOff = outputOff + 4
        }

        // Handle remaining bytes
        let remaining = inputLen - inputOff
        if (remaining > 0) {
            TBase64Utils.encode(input, inputOff, remaining, output, outputOff)
            transport.write(Data(output.slice(0, Int64(outputOff + remaining + 1))))
        } else {
            transport.write(Data(output.slice(0, Int64(outputOff))))
        }
        writeJSONQuote()
    }

    /**
     * @brief Read base64-encoded binary string.
     * @throws TProtocolException if base64 content is invalid
     */
    private func readJsonBase64(): Data {
        let data = readJsonStringAsData(false)
        let b = data.toArray()
        var len = Int32(data.size)
        var off = Int32(0)
        var size = Int32(0)

        // Ignore padding
        let bound = if (len >= 2) {
            len - 2
        } else {
            0i32
        }
        var i = len - 1
        while (i >= bound && b[Int64(i)] == 0x3Du8) { // '=' character
            len = len - 1
            i = i - 1
        }

        while (len >= 4) {
            // Decode 4 bytes at a time
            TBase64Utils.decode(b, off, 4, b, size) // NB: decoded in place
            off = off + 4
            len = len - 4
            size = size + 3
        }

        // Don't decode if we hit the end or got a single leftover byte (invalid
        // base64 but legal for skip of regular string type)
        if (len > 1) {
            // Decode remainder
            TBase64Utils.decode(b, off, len, b, size) // NB: decoded in place
            size = size + len - 1
        }

        // Copy the result to a new array
        let result: Array<UInt8> = Array(Int64(size), repeat: 0u8)
        for (i in 0..size) {
            result[Int64(i)] = b[Int64(i)]
        }

        Data(result)
    }

    private func writeJsonObjectStart(): Unit {
        currentContext.writeConditionalDelimiter()
        writeJSONLeftBrace()
        pushContext(TJSONPairContext())
    }

    private func writeJsonObjectEnd(): Unit {
        popContext()
        writeJSONRightBrace()
    }

    private func writeJsonArrayStart(): Unit {
        currentContext.writeConditionalDelimiter()
        writeJSONLeftBracket()
        pushContext(TJSONListContext())
    }

    private func writeJsonArrayEnd(): Unit {
        popContext()
        writeJSONRightBracket()
    }

    private func readJsonObjectStart(): Unit {
        currentContext.readConditionalDelimiter()
        readJsonSyntaxChar(TJSONProtocol.LEFT_BRACE[0])
        pushContext(TJSONPairContext())
    }

    private func readJsonObjectEnd(): Unit {
        readJsonSyntaxChar(TJSONProtocol.RIGHT_BRACE[0])
        popContext()
    }

    private func readJsonArrayStart(): Unit {
        currentContext.readConditionalDelimiter()
        readJsonSyntaxChar(TJSONProtocol.LEFT_BRACKET[0])
        pushContext(TJSONListContext())
    }

    private func readJsonArrayEnd(): Unit {
        readJsonSyntaxChar(TJSONProtocol.RIGHT_BRACKET[0])
        popContext()
    }

    private func pushContext(ctx: TJSONBaseContext): Unit {
        ctx.parent = Some(currentContext)
        ctx.proto = Some(this)
        currentContext = ctx
    }

    private func popContext(): Unit {
        match (currentContext.parent) {
            case Some(p) => currentContext = p
            case None => currentContext = TJSONBaseContext()
        }
    }

    private func readJsonNumericChars(): String {
        let list = ArrayList<Byte>()
        while (true) {
            let pk = tryPeek()
            if (!isJsonNumeric(pk)) {
                break
            }
            _ = reader.read()
            list.add(pk)
        }
        String.fromUtf8(list.toArray())
    }

    private func tryPeek(): Byte {
        try {
            reader.peek()
        } catch (_: TException) {
            0u8
        }
    }

    private func isJsonNumeric(b: Byte): Bool {
        // + - . 0-9 E e
        if (b == 0x2Bu8 || b == 0x2Du8 || b == 0x2Eu8) {
            return true
        }
        if (b >= 0x30u8 && b <= 0x39u8) {
            return true
        }
        if (b == 0x45u8 || b == 0x65u8) {
            return true
        }
        false
    }

    /**
     * @brief Map TType to compact JSON type name.
     * @throws TProtocolException if the type is not recognized
     */
    private func typeToTypeName(t: TType): String {
        match (t) {
            case TType.BOOL => "tf"
            case TType.BYTE => "i8"
            case TType.I16 => "i16"
            case TType.I32 => "i32"
            case TType.I64 => "i64"
            case TType.DOUBLE => "dbl"
            case TType.STRUCT => "rec"
            case TType.STRING => "str"
            case TType.MAP => "map"
            case TType.LIST => "lst"
            case TType.SET => "set"
            case TType.UUID => "uid"

            case _ => throw TProtocolException(TProtocolException.NOT_IMPLEMENTED, "Unrecognized type")
        }
    }

    /**
     * @brief Map compact JSON type name to TType.
     * @throws TProtocolException if the type name is not recognized
     */
    private func typeNameToType(name: String): TType {
        match (name) {
            case "tf" => TType.BOOL
            case "i8" => TType.BYTE
            case "i16" => TType.I16
            case "i32" => TType.I32
            case "i64" => TType.I64
            case "dbl" => TType.DOUBLE
            case "rec" => TType.STRUCT
            case "str" => TType.STRING
            case "map" => TType.MAP
            case "lst" => TType.LIST
            case "set" => TType.SET
            case "uid" => TType.UUID

            case _ => throw TProtocolException(TProtocolException.NOT_IMPLEMENTED, "Unrecognized type name")
        }
    }

    /**
     * @brief Map integer code to TMessageType.
     * @throws TProtocolException if the code is invalid
     */
    private func intToMessageType(v: Int32): TMessageType {
        match (v) {
            case 1 => TMessageType.CALL
            case 2 => TMessageType.REPLY
            case 3 => TMessageType.EXCEPTION
            case 4 => TMessageType.ONEWAY

            case _ => throw TProtocolException(TProtocolException.INVALID_DATA, "Invalid message type")
        }
    }

    private func mapSimpleEscape(b: Byte): Byte {
        match (b) {
            case 0x22u8 => 0x22u8 // " -> "
            case 0x5Cu8 => 0x5Cu8 // \\ -> \\
            case 0x2Fu8 => 0x2Fu8 // \/ -> /
            case 0x62u8 => 0x08u8 // b -> \b
            case 0x66u8 => 0x0Cu8 // f -> \f
            case 0x6Eu8 => 0x0Au8 // n -> \n
            case 0x72u8 => 0x0Du8 // r -> \r
            case 0x74u8 => 0x09u8 // t -> \t
            case _ => b
        }
    }

    private func hexToVal(b: Byte): Int32 {
        if (b >= 0x30u8 && b <= 0x39u8) {
            return Int32(b - 0x30u8)
        }
        if (b >= 0x41u8 && b <= 0x46u8) {
            return 10 + Int32(b - 0x41u8)
        }
        if (b >= 0x61u8 && b <= 0x66u8) {
            return 10 + Int32(b - 0x61u8)
        }
        -1
    }

    private func byteToHexLower(n: Byte): Data {
        Data(if (n < 10u8) {
            (0x30u8 + n)
        } else {
            (0x61u8 + (n - 10u8))
        })
    }

    private func encodeCodePointToUtf8(cp: Int32): Data {
        var tmp = ArrayList<Byte>()
        encodeCodePointToUtf8Into(tmp, cp)
        Data(tmp.toArray())
    }

    // Append UTF-8 encoding of code point directly into a byte list
    private func encodeCodePointToUtf8Into(out: ArrayList<Byte>, cp: Int32): Unit {
        if (cp <= 0x7F) {
            out.add(UInt8(cp))
        } else if (cp <= 0x7FF) {
            out.add(UInt8(0xC0 | ((cp >> 6) & 0x1F)))
            out.add(UInt8(0x80 | (cp & 0x3F)))
        } else if (cp <= 0xFFFF) {
            out.add(UInt8(0xE0 | ((cp >> 12) & 0x0F)))
            out.add(UInt8(0x80 | ((cp >> 6) & 0x3F)))
            out.add(UInt8(0x80 | (cp & 0x3F)))
        } else {
            out.add(UInt8(0xF0 | ((cp >> 18) & 0x07)))
            out.add(UInt8(0x80 | ((cp >> 12) & 0x3F)))
            out.add(UInt8(0x80 | ((cp >> 6) & 0x3F)))
            out.add(UInt8(0x80 | (cp & 0x3F)))
        }
    }

    /**
     * @brief Get minimum serialized size for a data type
     * @param dataType The Thrift data type
     * @return Minimum number of bytes required for serialization
     */
    public func getMinSerializedSize(dataType: TType): Int32 {
        match (dataType) {
            case TType.STOP => 0
            case TType.VOID => 0
            case TType.BOOL => 1
            case TType.BYTE => 1
            case TType.I16 => 1
            case TType.I32 => 1
            case TType.I64 => 1
            case TType.DOUBLE => 1
            case TType.STRING => 2
            case TType.STRUCT => 2
            case TType.MAP => 2
            case TType.SET => 2
            case TType.LIST => 2
            case TType.UUID => 2
        }
    }
}

/**
 * @brief Base JSON context that coordinates punctuation between elements
 * This class tracks whether numeric tokens must be escaped (quoted) and
 * coordinates punctuation between JSON elements. Used as a parent for
 * pair (object) and list (array) contexts.
 */
open class TJSONBaseContext {
    public var parent: ?TJSONBaseContext = None

    public var proto: ?TJSONProtocol = None

    public var firstWrite: Bool = true

    public var firstRead: Bool = true

    public var pairColon: Bool = true

    /**
     * @brief Create a new JSON base context
     */
    public init() {}

    /**
     * @brief Write a delimiter if required by the current JSON context
     * Writes delimiters like comma between array elements or colon/comma in objects.
     */
    public open func writeConditionalDelimiter(): Unit {}

    /**
     * @brief Consume an expected delimiter from input when required
     * Consumes delimiters like comma/colon between tokens as required by
     * the current JSON context.
     */
    public open func readConditionalDelimiter(): Unit {}

    /**
     * @brief Indicate whether numeric values must be quoted in this context
     * @return True if numbers should be emitted as strings (e.g., for object keys)
     */
    public open func escapeNumbers(): Bool {
        false
    }
}

/**
 * @brief JSON list (array) context
 * Manages comma insertion when writing and expects commas between
 * elements when reading JSON arrays.
 */
class TJSONListContext <: TJSONBaseContext {
    public override func writeConditionalDelimiter(): Unit {
        if (firstWrite) {
            firstWrite = false
        } else {
            proto?.writeJSONComma()
        }
    }

    public override func readConditionalDelimiter(): Unit {
        if (firstRead) {
            firstRead = false
        } else {
            proto?.readJsonSyntaxChar(TJSONProtocol.COMMA[0])
        }
    }
}

/**
 * @brief JSON pair (object) context
 * Alternates between name/value positions: writes/reads ':' between them
 * and ',' between pairs. Returns true from escapeNumbers() while at the
 * name position, forcing numeric keys to be quoted per JSON rules.
 */
class TJSONPairContext <: TJSONBaseContext {
    /**
     * @brief Write the required delimiter for object context
     * On first write, emits nothing; then alternates between ':' (key→value)
     * and ',' (between pairs).
     */
    public override func writeConditionalDelimiter(): Unit {
        if (firstWrite) {
            firstWrite = false
            pairColon = true
        } else {
            if (pairColon) {
                proto?.writeJSONColon()
            } else {
                proto?.writeJSONComma()
            }
            pairColon = !pairColon
        }
    }

    /**
     * @brief Consume the expected delimiter in object context
     * On first read, consumes nothing; then alternates between ':' (before value)
     * and ',' (before the next key).
     */
    public override func readConditionalDelimiter(): Unit {
        if (firstRead) {
            firstRead = false
            pairColon = true
        } else {
            proto?.readJsonSyntaxChar(if (pairColon) {
                TJSONProtocol.COLON[0]
            } else {
                TJSONProtocol.COMMA[0]
            })
            pairColon = !pairColon
        }
    }
    /**
     * @brief Return true when positioned at a key (numbers must be quoted)
     * @return True when at key position, false when at value position
     */
    public override func escapeNumbers(): Bool {
        pairColon
    }
}

/**
 * @brief JSON lookahead reader for one-byte lookahead semantics
 * Provides one-byte lookahead functionality for JSON parsing,
 * allowing peeking at the next byte without consuming it.
 */
class TJSONLookaheadReader {
    private let transport: TTransport
    private var buf: Data = Data()
    private var pos: Int64 = 0
    private var len: Int64 = 0
    private let chunkSize: Int32 = 4096

    /**
     * @brief Create a buffered lookahead reader on top of a transport
     * @param transport Underlying transport to read from
     */
    public init(transport: TTransport) {
        this.transport = transport
    }

    /**
     * @brief Reset the buffered state
     */
    public func reset(): Unit {
        buf = Data()
        pos = 0
        len = 0
    }

    /**
     * @brief Read one byte from the underlying transport.
     * Uses one-byte lookahead semantics based on the internal buffer.
     * @return The next byte.
     */
    public func read(): Byte {
        ensure()
        let b = buf[pos]
        pos += 1
        b
    }

    /**
     * @brief Ensure at least one byte is buffered for lookahead operations.
     * Refills the internal buffer by reading a minimal chunk from the
     * underlying transport (exactly one byte via readAll(1)) to preserve
     * one-byte lookahead semantics used by the parser.
     * @throws TProtocolException If the underlying transport has no more data (EOF).
     */
    private func ensure(): Unit {
        if (pos >= len) {
            // Read exactly one byte to preserve lookahead semantics and satisfy
            // tests that stub readAll(1) in mocked transports.
            let d = transport.readAll(1)
            if (d.size == 0) {
                throw TProtocolException(TProtocolException.UNKNOWN, "EOF")
            }
            buf = d
            pos = 0
            len = d.size
        }
    }

    /**
     * @brief Peek one byte ahead without consuming it.
     * Uses the same lookahead buffer as read().
     * @return The next byte (not consumed).
     */
    public func peek(): Byte {
        ensure()
        buf[pos]
    }
}
// cjlint-ignore -end !G.ITF.04
