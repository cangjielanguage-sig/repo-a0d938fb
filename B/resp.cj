import std.io.*
import std.convert.*
import std.collection.ArrayList
import std.collection.concurrent.ConcurrentHashMap
import std.net.*

public interface ToRespString<T> <: ToString {
    //这个函数用来为网络传输准备数据，toString()返回的就是按照RESP协议格式化后的数据
    func toBytes(): Array<Byte> {
        toString().toArray()
    }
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
        "_\r\n"//RESP对nil的表示
    }
}
public abstract sealed class SimpleData <: ToRespString<String>{
    protected SimpleData(private let tag: String, public let value: String){}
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
        super('+', value)//+是Simple String的标志
    }
}
public class SimpleError <: SimpleData{
    public init(value: String){
        super('-', value)//-是Simple Error的标志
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
        builder.append('*')//*是数组的标志
        /*
        数组['key', 'value']会格式化成*2\r\n$3\r\nkey\r\n$5\r\nvalue\r\n，为了方便阅读下面增加了换行和缩进
        *2\r\n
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
        if(pd.progress == Completed){
            ParsedData<SimpleError, String>(remain: pd.remain, data: SimpleError(pd.data.getOrThrow().data.getOrThrow()), progress: pd.progress)
        }else{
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

func execClient(args: Array<String>) {
    //客户端实现仅仅是set get exit各执行了一次就结束了
    try(socket = TcpSocket(args[0], UInt16.parse(args[1]))){
        socket.connect()
        socket.write(BulkArray(['set', 'test', '1234']).toBytes())
        socket.flush()
        let buf = Array<Byte>(1024, repeat: 0)
        var len = socket.read(buf)
        var pd = SimpleStringParser().fromBytes(buf[0 .. len])
        println('set result: ${pd.data?.data}')
        socket.write(BulkArray(['get', 'test']).toBytes())
        socket.flush()
        len = socket.read(buf)
        pd = SimpleStringParser().fromBytes(buf[0 .. len])
        println('get test: ${pd.data?.data}')
        sleep(Duration.second * 10)
        socket.write(BulkArray(['exit']).toBytes())
  }
}

func execServer(port: String) {
    //这个实例仅仅用来模拟redis的存储。其实RESP协议不止用作redis协议，还可以自定义命令做更多的事情。
    let cache = ConcurrentHashMap<String, String>()
    try(server = TcpServerSocket(bindAt: UInt16.parse(port))){
        server.bind()
        println('server started')
        while(let connection <- server.accept()){
            spawn{//每个连接都开启一个新线程
                try(socket = connection){
                    let buf = Array<Byte>(1024, repeat:0)
                    var offset = 0
                    while(true){
                        let len = socket.read(buf)
                        if(len == 0){//连接断开
                            break
                        }
                        let pd = BulkArrayParser().fromBytes(buf[0 .. len])//所有命令都使用Bulk Array格式传输
                        match(pd.progress){
                            case Completed => 
                                let remain = pd.remain
                                offset = remain.size
                                let data = pd.data.getOrThrow().data ?? []
                                if(data.isEmpty()){
                                    socket.write(SimpleError('command is empty').toBytes())
                                    socket.flush()
                                    continue
                                }
                                match(data[0].toAsciiLower()){
                                    case 'get' where data.size == 2 => match(cache.get(data[1])){
                                        case Some(x) => 
                                            socket.write(SimpleString(x).toBytes())
                                            socket.flush()
                                        case _ => 
                                            socket.write(SimpleError('${data} is illegal command').toBytes())
                                            socket.flush()
                                    }
                                    case 'set' where data.size == 3 => 
                                        cache.put(data[1], data[2])
                                        socket.write(SimpleString.ok.toBytes())
                                        socket.flush()
                                    case 'exit' | 'quite' => 
                                        break//如果客户端传输了exit或quit表示客户端要断开连接，服务器退出循环。try-with-resource表达式会自动关闭socket连接
                                    case _ => 
                                        socket.write(SimpleError('${data} is illegal command').toBytes())
                                        socket.flush()
                                }
                            case _ =>
                                continue
                        }
                    }
                }
            }
        }
    }
}
/*
   执行cjc resp.cj -o resp完成编译，执行resp server 8888启动服务器并监听8888端口，执行resp client 127.0.0.1 8888启动客户端与本机监听8888端口的进程建立TCP连接
 */
main(args: Array<String>): Int64 {
    println(args)
    match (args[0].toAsciiLower()) {
        case 'client' => execClient(args[1 ..])
        case 'server' => execServer(args[1])
        case _ => throw IllegalArgumentException('args ${args} is illegal')
    }
    return 0
}
