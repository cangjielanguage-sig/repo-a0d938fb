import net.http.*
import std.io.StringReader
main () {
    var param = 'name=bob'
    var client = ClientBuilder().build()
    var rsp = client.send(
            HttpRequestBuilder()
            .url("http://localhost:8888/user/session")
            // .header('Content-Type', 'application/x-www-form-urlencoded')
            .header('Content-Length', param.size.toString())
            .post()
            .body(param)
            .build())
    // var rsp = client.post("http://localhost:8888/user/session", param)
    var reader = StringReader(rsp.body)
    let token = reader.readToEnd()
    param = '${param}&token=${token}'
    println('logged token ${token}')
    rsp = client.send(
            HttpRequestBuilder()
            .url("http://localhost:8888/user/logout")
            .header('Content-Type', 'application/x-www-form-urlencoded')
            .header('Content-Length', param.size.toString())
            .post()
            .body(param)
            .build())
    // rsp = client.post("http://localhost:8888/user/logout", param)
    reader = StringReader(rsp.body)
    let logout = reader.readToEnd()
    println(logout)
    client.close()
}