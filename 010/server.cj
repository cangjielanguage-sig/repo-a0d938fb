import net.http.*

main() {
    println('http server starting')
    let server /*: Server*/ = ServerBuilder().addr('0.0.0.0').port(8888).build()
    server.distributor.register(
        "/hello",
        {
            ctx => ctx.responseBuilder.body("Hello world!")
        }
    )
    println('http server started')
    server.serve() //启动服务
}
