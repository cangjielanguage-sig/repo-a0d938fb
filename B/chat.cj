import std.io.*
import std.convert.*
import std.collection.ArrayList
import std.collection.concurrent.{ConcurrentHashMap, BlockingQueue}
import std.net.*
import std.process.Process
import std.sync.ReentrantMutex

public interface CommonData <: ToString {
    //这个函数用来为网络传输准备数据，toString()返回的就是按照RESP协议格式化后的数据
    func toBytes(): Array<Byte> {
        unsafe{
            toString().rawData()
        }
    }
}
public interface ToRespString<T> <: CommonData {
    prop data: ?T
}
//没有数据时返回nil
public class Nil <: ToRespString<String> {
    private const init() {}
    public static const instance = Nil()
    public prop data: ?String {
        get() {
            None
        }
    }
    public func toString(): String {
        "_\r\n" //RESP对nil的表示
    }
}

public abstract sealed class SimpleData <: ToRespString<String> {
    protected SimpleData(private let tag: String, public let value: String) {}
    public prop data: ?String {
        get() {
            value
        }
    }
    public func toString(): String {
        '${tag}${value}\r\n'
    }
}

public class SimpleString <: SimpleData {
    public static let ok = SimpleString("OK")
    public init(value: String) {
        super('+', value) //+是Simple String的标志
    }
}

public class SimpleError <: SimpleData {
    public init(value: String) {
        super('-', value) //-是Simple Error的标志
    }
}

public class BlobString <: ToRespString<String> {
    public BlobString(public let value: String) {}
    public prop data: ?String {
        get() {
            value
        }
    }
    /*
      $是Blob String的标记，一个字符串如果是'test'则toString()返回：$4\r\ntest\r\n，读者应该发现了Blob String可以有换行，比如字符串'test\r\nok'，toString()返回：$8\r\ntest\r\nok\r\n
     */
    public func toString(): String {
        '$${value.size}\r\n${value}\r\n'
    }
}

public class BulkArray <: ToRespString<Array<String>> {
    public BulkArray(public let value: Array<String>) {}
    public prop data: ?Array<String> {
        get() {
            value
        }
    }
    public func toString(): String {
        let builder = StringBuilder()
        builder.append('*') //*是数组的标志

        /*
        数组['key', 'value']会格式化成*2\r\n$3\r\nkey\r\n$5\r\nvalue\r\n，为了方便阅读下面增加了换行和缩进
         * 2\r\n
          $3\r\n
          key\r\n
          $5\r\n
          value\r\n
         */
        builder.append(value.size)
        builder.append('\r\n')
        for (v in value) {
            builder.append(BlobString(v))
        }
        builder.toString()
    }
}
//Parser是所有解析的父类，每种数据类型的解析都继承了它
public abstract sealed class Parser<T, D> where T <: ToRespString<D> {
    protected var buf = ByteBuffer()
    public func fromBytes(bytes: Array<Byte>): ParsedData<T, D>
    protected func intergrateBytes(data: Array<Byte>): Array<Byte> {
        let bytes = if (buf.remainLength == 0) {
            data
        } else {
            buf.write(data)
            let b = buf.bytes()
            b
        }
        buf.clear()
        bytes
    }
    protected func extractData(startTag: Byte, data: Array<Byte>): ParsedData<SimpleString, String> {
        let bytes = intergrateBytes(data)
        if (bytes[0] == startTag) {
            var end = -1
            for (i in 1..bytes.size) {
                let b = bytes[i]
                if (b == b'\r') {
                    if (i + 1 < bytes.size && bytes[i + 1] == b'\n') {
                        end = i
                        break
                    }
                }
                buf.write([b])
            }
            if (end == -1) {
                ParsedData<SimpleString, String>(progress: Continue)
            } else {
                let buffered = buf.bytes()
                let pd = ParsedData<SimpleString, String>(remain: bytes[(end + 2)..],
                    data: SimpleString(String.fromUtf8(buffered)))
                buf.clear()
                pd
            }
        } else {
            ParsedData<SimpleString, String>(remain: bytes, progress: ParsingProgress.Error)
        }
    }
}

public class ParsedData<T, D> where T <: ToRespString<D> {
    public ParsedData(public let remain!: Array<Byte> = [], public let data!: ?T = None,
        public let progress!: ParsingProgress = Completed) {}
}

public class NilParser <: Parser<Nil, String> {
    public func fromBytes(data: Array<Byte>): ParsedData<Nil, String> {
        let bytes = intergrateBytes(data)
        if (bytes.size >= 3 && bytes[0] == b'_' && bytes[1] == b'\r' && bytes[2] == b'\n') {
            ParsedData<Nil, String>(remain: bytes[3..], data: Nil.instance)
        } else if (bytes.size < 3) {
            buf.write(bytes)
            ParsedData<Nil, String>(progress: Continue)
        } else {
            ParsedData<Nil, String>(remain: bytes, progress: ParsingProgress.Error)
        }
    }
}

public class SimpleStringParser <: Parser<SimpleString, String> {
    public func fromBytes(data: Array<Byte>): ParsedData<SimpleString, String> {
        extractData(b'+', data)
    }
}

public class SimpleErrorParser <: Parser<SimpleError, String> {
    public func fromBytes(data: Array<Byte>): ParsedData<SimpleError, String> {
        let pd = extractData(b'-', data)
        if (pd.progress == Completed) {
            ParsedData<SimpleError, String>(remain: pd.remain, data: SimpleError(pd.data.getOrThrow().data.getOrThrow()),
                progress: pd.progress)
        } else {
            ParsedData<SimpleError, String>(remain: pd.remain, progress: pd.progress)
        }
    }
}

public class BlobStringParser <: Parser<BlobString, String> {
    public func fromBytes(data: Array<Byte>): ParsedData<BlobString, String> {
        let bytes = intergrateBytes(data)
        let pd = extractData(b'$', bytes)
        if (pd.progress == Completed) {
            let remain = pd.remain
            if (let Some(len) <- Int64.tryParse(pd.data.getOrThrow().data.getOrThrow())) {
                if (remain.size >= len + 2) {
                    if (remain[len] == b'\r' && remain[len + 1] == b'\n') {
                        return ParsedData<BlobString, String>(remain: remain[(len + 2)..],
                            data: BlobString(String.fromUtf8(remain[0..len])))
                    }
                } else {
                    buf.write(remain)
                    return ParsedData<BlobString, String>(data: BlobString(''), progress: Continue)
                }
            }
            ParsedData<BlobString, String>(remain: bytes[1..], progress: ParsingProgress.Error)
        } else {
            ParsedData<BlobString, String>(remain: pd.remain, progress: pd.progress)
        }
    }
}

public class BulkArrayParser <: Parser<BulkArray, Array<String>> {
    public func fromBytes(data: Array<Byte>): ParsedData<BulkArray, Array<String>> {
        let bytes = intergrateBytes(data)
        let pd = extractData(b'*', bytes)
        if (pd.progress == Completed) {
            if (let Some(len) <- Int64.tryParse(pd.data.getOrThrow().data.getOrThrow())) {
                var remain = pd.remain
                let parser = BlobStringParser()
                let array = Array<String>(len, repeat: '')
                var idx = 0
                while (idx < len) {
                    let vpd = parser.fromBytes(remain)
                    match (vpd.progress) {
                        case Completed =>
                            remain = vpd.remain
                            array[idx] = vpd.data.getOrThrow().data.getOrThrow()
                            idx++
                        case Continue =>
                            this.buf = parser.buf
                            return ParsedData<BulkArray, Array<String>>(data: BulkArray([]), progress: Continue)
                        case Error => return ParsedData<BulkArray, Array<String>>(remain: vpd.remain,
                            progress: ParsingProgress.Error)
                    }
                }
                return ParsedData<BulkArray, Array<String>>(remain: remain, data: BulkArray(array))
            }
            ParsedData<BulkArray, Array<String>>(remain: bytes[1..], progress: ParsingProgress.Error)
        } else {
            ParsedData<BulkArray, Array<String>>(remain: pd.remain, progress: pd.progress)
        }
    }
}

public enum ParsingProgress <: Equatable<ParsingProgress> {
    | Completed
    | Continue
    | Error

    public operator func ==(right: ParsingProgress) {
        match ((this, right)) {
            case (Completed, Completed) | (Continue, Continue) | (Error, Error) => true
            case _ => false
        }
    }
}

const REGISTERED_RESP = 'REGISTERED'
const OCCUPIED_RESP = 'OCCUPIED'
const UNREGISTERED_RESP = 'UNREGISTERED'
const UNREGISTER_RESP = 'UNREGISTER'
const USERS_RESP = 'USERS'
const NO_USER_RESP = 'NO_USER'
const REGISTER_REQ = 'register'
const QUIT_REQ = 'quit'
const USERS_REQ = 'users'
const FROM = 'from'
const TO_REQ = 'to'

public class Server {
    private let queue = BlockingQueue<(SocketAddress, Array<Byte>)>() //为了避免产生多线程中竞争，客户端也是
    private let registered = ConcurrentHashMap<String, SocketAddress>()
    public func startup() {
        try (server = UdpSocket(bindAt: 8888)) {
            server.bind()
            println('server started')
            spawn {
                while (let resp <- queue.dequeue()) {
                    if (!server.isClosed()) {
                        server.sendTo(resp[0], resp[1])
                    }
                }
            }
            while (true) {
                let buf = Array<Byte>(1024, repeat: 0)
                let (clientAddress, length) = server.receiveFrom(buf)
                spawn {
                    let pd = BulkArrayParser().fromBytes(buf[0..length])
                    if (pd.progress == Completed) {
                        let message = pd.data.getOrThrow().data.getOrThrow()
                        let cmd = message[0]
                        if (cmd == REGISTER_REQ) {
                            let resp = if (let Some(_) <- registered.putIfAbsent(message[1], clientAddress)) {
                                OCCUPIED_RESP
                            } else {
                                REGISTERED_RESP
                            }
                            // println('register: ${message[1]} ${clientAddress} ${resp}')
                            queue.enqueue((clientAddress, SimpleString(resp).toBytes()))
                        } else if (cmd == USERS_REQ) {
                            let users = Array<String>(registered.size, repeat: '')
                            users[0] = USERS_RESP
                            var i = 1
                            for ((k, v) in registered where v != clientAddress) {
                                users[i] = '${k}:${v}'
                                i++
                            }
                            let bytes = if(users.size == 1){
                                SimpleString(NO_USER_RESP).toBytes()
                            }else{
                                BulkArray(users).toBytes()
                            }
                            queue.enqueue((clientAddress, bytes))
                        } else if (cmd == QUIT_REQ) {
                            let user = message[1]
                            registered.remove(user)
                            queue.enqueue((clientAddress, SimpleString(UNREGISTERED_RESP).toBytes()))
                            for ((_, addr) in registered) {
                                queue.enqueue((addr, BulkArray([UNREGISTER_RESP, user]).toBytes()))
                            }
                            println('quit: ${user}')
                        } else {
                            queue.enqueue((clientAddress, SimpleString("ILLEGAL MESSAGE SENT!!!").toBytes()))
                        }
                    } else {
                        queue.enqueue((clientAddress, SimpleString("ILLEGAL MESSAGE SENT!!!").toBytes()))
                    }
                }
            }
        }
    }
}

public enum ClientEvent {
    | Send
    | Print
}

public class Client {
    private let queue = BlockingQueue<(ClientEvent, String, Array<Byte>)>()
    private var name = ''
    private let users = ConcurrentHashMap<String, SocketAddress>()
    private let process = Process.current
    private let reader = StringReader(process.stdIn)
    private let stdOut = process.stdOut
    private let socket = UdpSocket(bindAt: 0)
    private var readStdFuture = None<Future<Unit>>
    private var chatFuture = None<Future<Unit>>
    private var receiveFuture = None<Future<Unit>>
    private static const serverName = '#server$'
    private static let CRNL = '\r\n'.toArray()

    public init(){
        socket.bind()
    }

    private func toStringRawData(string: String): Array<Byte> {
        unsafe {
            string.rawData()
        }
    }
    private func writeln(bytes: Array<Byte>) {
        stdOut.write(bytes)
        stdOut.write(CRNL)
        stdOut.flush()
    }
    private func writeln(content: String) {
        writeln(toStringRawData(content))
    }
    private func sendEvent(name: String, message: Array<String>) {
        queue.enqueue((Send, name, BulkArray(message).toBytes()))
    }
    private func sendServerEvent(message: Array<String>) {
        sendEvent(serverName, message)
    }
    private func printEvent(message: String) {
        queue.enqueue((Print, '', toStringRawData(message)))
    }
    private func checkName() {
        if (name.isEmpty()) {
            printEvent('please register first!')
            false
        } else {
            true
        }
    }
    private func readStd() {
        readStdFuture = spawn {
            for (line in reader.lines() where !line.trimAscii().isEmpty()) {
                let content = line.trimAscii().split(' ')
                let cmd = content[0].toAsciiLower()
                if (cmd == REGISTER_REQ && content.size >= 2) {
                    if (name.size > 0) {
                        printEvent('current client has registered as ${name}')
                        continue
                    }
                    name = content[1]
                    sendServerEvent(content[0..2])
                } else if (cmd == USERS_REQ) {
                    if (checkName()) {
                        sendServerEvent(content[0])
                    }
                } else if (cmd == QUIT_REQ) {
                    if (checkName()) {
                        sendServerEvent(content[0])
                    }
                    readStdFuture?.cancel()
                    chatFuture?.cancel()
                    receiveFuture?.cancel()
                    socket.close()
                    printEvent('quit!')
                    break
                } else if (cmd == TO_REQ && content.size > 2) {
                    if (!checkName()) {
                        continue
                    }
                    let message = StringBuilder()
                    for (c in content[2..]) {
                        message.append(c)
                        message.append(' ')
                    }
                    sendEvent(content[1], [FROM, name, message.toString().trimAscii()])
                } else {
                    printEvent('${line} is illegal command!!')
                }
            }
        }
    }
    private func chat() {
        chatFuture = spawn {
            while (let (event, user, content) <- queue.dequeue()) {
                match (event) {
                    case Send => if (let Some(addr) <- users.get(user)) {
                        // println('TO SEND: (${user}, ${addr}) ${String.fromUtf8(content)}')
                        socket.sendTo(addr, content)
                    } else {
                        writeln('${user} has not registered.')
                    }
                    case Print => writeln(content)
                }
            }
        }
    }
    private func receive() {
        receiveFuture = spawn {
            let buf = Array<Byte>(1024, repeat: 0)
            while (!(Thread.currentThread.hasPendingCancellation || socket.isClosed())) {
                try {
                    let (_, len) = socket.receiveFrom(buf)
                    // println('receive: ${socket.localAddress} ${String.fromUtf8(buf[0 .. len])}')
                    match (buf[0]) {
                        case b'+' =>
                            let pd = SimpleStringParser().fromBytes(buf[0..len])
                            let data = pd.data.getOrThrow().data.getOrThrow()
                            if (data == REGISTERED_RESP) {
                                printEvent(data)
                            } else if (data == OCCUPIED_RESP) {
                                name = ''
                                printEvent(data)
                            } else if (data == NO_USER_RESP){
                                printEvent('no other user registered.')
                            } else if (data == UNREGISTERED_RESP) {
                                process.exit(0)
                            } else {
                                printEvent('error response')
                            }
                        case b'*' =>
                            let pd = BulkArrayParser().fromBytes(buf[0..len])
                            let data = pd.data.getOrThrow().data.getOrThrow()
                            let cmd = data[0]
                            if (cmd == USERS_RESP) {
                                //todo
                                let allUsers = StringBuilder()
                                allUsers.append('registered users:\r\n')
                                for (user in data[1..]) {
                                    // println('user: ${user}')
                                    let meta = user.split(':')
                                    let (name, ip, port) = (meta[0], meta[1], UInt16.parse(meta[2]))
                                    if (name == this.name) {
                                        continue
                                    }
                                    let address = IPSocketAddress(ip, port)
                                    users[name] = address
                                    allUsers.append('\t(${name}, ${address})\r\n')
                                }
                                printEvent(allUsers.toString())
                            } else if (cmd == FROM) {
                                printEvent('${FROM.toAsciiUpper()} ${data[1]}: ${data[2]}')
                            } else if (cmd == UNREGISTER_RESP) {
                                let unregistered = data[1]
                                users.remove(unregistered)
                                printEvent('${unregistered} has unregistered')
                            }
                        case _ => printEvent('error response')
                    }
                } catch (e: Exception) {
                    if(!socket.isClosed()){
                        e.printStackTrace()
                    }
                }
            }
        }
    }
    private func initServer() {
        users[serverName] = IPSocketAddress('127.0.0.1', 8888)
    }
    public func startup() {
        readStd()
        chat()
        receive()
        initServer()
        println('client started')
        readStdFuture?.get()
        chatFuture?.get()
        receiveFuture?.get()
    }
}

/*
   编译cjc chat.cj -o chat 
   服务端启动：./chat server
   客户端启动：./chat client
   注册：register 【用户名】，注册成功返回REGISTERED，用户名占用返回OCCUPIED
   查看注册用户：users，返回'registered users: '，然后换一行每个用户一行，如果没有其他用户注册会返回'no other user registered.'
   发送信息：to 【目标用户名】【消息】
   退出：quit
 */
main(args: Array<String>) {
    func throws() {
        IllegalArgumentException('param count from command line must be client or server')
    }
    if (args.isEmpty()) {
        throw throws()
    }
    match (args[0].toAsciiLower()) {
        case 'server' => Server().startup()
        case 'client' => Client().startup()
        case _ => throw throws()
    }
    return 0
}
