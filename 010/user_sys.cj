import net.http.*
import crypto.crypto.SecureRandom
import encoding.hex.*
import encoding.json.*
import std.collection.concurrent.ConcurrentHashMap

class UserSessionController{
    private let sessions = ConcurrentHashMap<String, String>()
    private func login(name: String): String{
        let bytes = SecureRandom().nextBytes(16)
        let hex = toHexString(bytes)
        sessions[name] = hex
        hex
    }
    private func logout(name: String, token: String): Bool {
        if(let Some(t) <- sessions.get(name)){
            if(t == token){
                sessions.remove(t)
                return true
            }
        }
        false
    }
    //登录逻辑，这里只是一部分代码
    public func loginEntry(){
        ('/user/session', {ctx: HttpContext => 
            let form = ctx.request.form
            if(let Some(name) <- form.get('name')){
                let token = login(name)
                ctx.responseBuilder.body(token)
            }else{
                ctx.responseBuilder.body('缺少登录参数')
            }
            ()
        })
    }
    public func logoutEntry(){
        ('/user/logout', {ctx: HttpContext => 
            let form = ctx.request.form
            if(let (Some(name), Some(token)) <- (form.get('name'), form.get('token'))){
                if(logout(name, token)){
                    ctx.responseBuilder.body('已注销')
                }else{
                    ctx.responseBuilder.body('登录状态无效')
                }
            }else{
                ctx.responseBuilder.body('缺少注销参数')
            }
            ()
        })
    }
    
}
main(){
    println('http server starting')
    let controller = UserSessionController()
    var (path, handler) = controller.loginEntry()
    let server /*: Server*/ = ServerBuilder().addr('0.0.0.0').port(8888).build()
    server.distributor.register(path, handler)
    (path, handler) = controller.logoutEntry()
    server.distributor.register(path, handler)
    println('http server started')
    server.serve() //启动服务
}

