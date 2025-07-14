import net.http.*
import std.fs.*
import std.io.*
import std.process.*
//代码有点多，只截取一部分。服务端
func server(){
    println('http server starting')
    let server /*: Server*/ = ServerBuilder().addr('0.0.0.0').port(8888).build()
    server.distributor.register(
        "/test", {ctx => 
            let reader = StringReader(ctx.request.body)
            ctx.responseBuilder.body("OK! ${ctx.request.bodySize} ${reader.readToEnd()}")
        }
    )
    println('http server started')
    server.serve()
}
func client(){
    func readResp(resp: HttpResponse){
        let body = StringReader(resp.body)
        println(body.readToEnd())
    }
    var client = ClientBuilder().build()
    try{
        let resp = client.post('http://localhost:8888/test', 'byte array'.toArray())
        readResp(resp)
    }finally{
        client.close()
    }
    client = ClientBuilder().build()
    try{
        let resp = client.post('http://localhost:8888/test', 'string')
        readResp(resp)
    }finally{
        client.close()
    }
    client = ClientBuilder().build()
    try{
        let bytes = 'ByteBuffer'.toArray()
        let stream = ByteBuffer()
        stream.write(bytes)
        let resp = client.post('http://localhost:8888/test', stream)
        readResp(resp)
    }finally{
        client.close()
    }
    
    //客户端
    client = ClientBuilder().build()
    try{
        let bytes = 'file'.toArray()
        let path = Process.current.workingDirectory.join('test.txt')
        try(file = File(path, CreateOrTruncate(false))){
            file.write(bytes)
            file.flush()
        }
        try(file = File(path, Open(true, false))){
            let resp = client.post('http://localhost:8888/test', file)
            readResp(resp)
        }
        File.delete(path)
    }finally{
        client.close()
    }
    client = ClientBuilder().build()
    try{
        let stream = TestInputStream()//自定义输入流
        let req = HttpRequestBuilder()
            .header('Content-Length', '${stream.size}')
            .url('http://localhost:8888/test')
            .post().body(stream).build()
        let resp = client.send(req)
        readResp(resp)
    }finally{
        client.close()
    }
}
public class TestInputStream <: InputStream {
    public let bytes = 'TestInputStream'.toArray()
    public prop size: Int64 {
        get(){
            bytes.size
        }
    }
    public func read(buf: Array<Byte>): Int64 {
        buf[0 .. size] = bytes
        size
    }
}
main(args: Array<String>){
    if(args.isEmpty()){
        throw Exception('command argument must not be empty')
    }
    match(args[0].toAsciiLower()){
        case 'server' => server()
        case 'client' => client()
        case _ => throw Exception('command argument must be server or client')
    }
}
