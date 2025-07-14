/*
    Copyright (c) [2022] [WuJingrun（吴京润）]
    utility is licensed under Mulan PSL v2.
    You can use this software according to the terms and conditions of the Mulan PSL v2.
    You may obtain a copy of Mulan PSL v2 at:
            http://license.coscl.org.cn/MulanPSL2
    THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
    See the Mulan PSL v2 for more details.
 */
package utility.http

public class HttpServerLauncher {
    private static let server: Server
    private static var privilegeChecker_: PrivilegeChecker = EmptyPrivilegeChecker.instance
    private static var authChecher_: AuthChecker = EmptyAuthChecker.instance
    private static let HTTP_CONTEXT_TYPE = TypeInfo.of<HttpContext>()
    private static let HTTP_HEADERS_TYPE = TypeInfo.of<HttpHeaders>()
    private static let FORM_TYPE = TypeInfo.of<Form>()
    private static let HTTP_REQUEST_TYPE = TypeInfo.of<HttpRequest>()
    private static let HTTP_RESPONSE_BUILDER_TYPE = TypeInfo.of<HttpResponseBuilder>()
    static init() {
        server = ServerBuilder().addr('0.0.0.0').port(port()).distributor(HttpRequestDistributorImpl.instance).build()
    }
    private static func port() {
        let args = Process.current.arguments
        let port = ArgOpt(args).getArg('port') ?? '8888'
        UInt16.parse(port)
    }
    private static let initial_ = AtomicBool(false)
    private static func register(meta: RequestMeta) {
        if (!initial_.load()) {
            distributor.register(meta)
        }
    }
    private static func register(mapping: RequestMapping, handler: (HttpContext, Bool, PathPattern) -> Unit) {
        register(mapping.toMeta(handler))
    }
    private static prop patterns: PathPattern {
        get() {
            distributor.patterns
        }
    }
    private static prop distributor: HttpRequestPathPatterns {
        get() {
            (server.distributor as HttpRequestDistributorImpl).getOrThrow()
        }
    }
    //注册http请求
    public static func register<T>() {
        match (TypeInfo.of<T>()) {
            case x: ClassTypeInfo => for (f in x.instanceFunctions) {
                for (mapping in f.annotations) {
                    match (mapping) {
                        case m: RequestMapping =>//找到类型是RequestMapping的注解实例把它们和被它们注解的函数注册到HttpRequestDistributor
                            let params = f.parameters
                            register(m) {//尾闭包是http请求处理逻辑
                                ctx, headOnly, pattern =>
                                let actuals = Array<Any>(params.size) {
                                    i =>
                                    let param = params[i]
                                    let name = param.name
                                    let typeInfo = param.typeInfo
                                    for (annotation in param.annotations) {
                                        match (annotation) {//参数提取逻辑
                                            case x: PathVariable => return x.get(name, ctx.request.url.path, pattern,
                                                typeInfo)
                                            case x: RequestHeader => return x.get(name, ctx.request.headers, typeInfo)
                                            case x: RequestParam => return x.get(name, ctx.request.form, typeInfo)
                                            case _ => ()
                                        }
                                    }
                                    if(typeInfo == HTTP_CONTEXT_TYPE){
                                        return ctx
                                    }else if(typeInfo == HTTP_HEADERS_TYPE){
                                        return ctx.request.headers
                                    }else if(typeInfo == FORM_TYPE){
                                        return ctx.request.form
                                    }else if(typeInfo == HTTP_REQUEST_TYPE){
                                        return ctx.request
                                    }else if(typeInfo == HTTP_RESPONSE_BUILDER_TYPE){
                                        return ctx.responseBuilder
                                    }
                                    ()
                                }
                                match (f.apply(x.construct(), actuals)) {//响应处理逻辑，一般是把controller函数返回值作为响应体
                                    case x: InputStream => ctx.responseBuilder.body(x)
                                    case x: Array<Byte> => ctx.responseBuilder.body(x)
                                    case x: String => ctx.responseBuilder.body(x)
                                    case x: ToString => ctx.responseBuilder.body(x.toString())
                                    case x: Unit => ()
                                    case _ => HttpStatusOnlyHandler(HttpStatus.INTERNAL_SERVER_ERROR,
                                        message: 'returned type of controller function is illegal').handle(ctx)
                                }
                                ()
                            }
                        case _ => ()
                    }
                }
            }
            case _ => throw HttpMappingException('class which attempts to register as a controller must be a class')
        }
    }
    //启动服务
    public static func launch() {
        initial_.store(true)
        server.serve()
    }
    public mut static prop privilegeChecker: PrivilegeChecker {
        get() {
            privilegeChecker_
        }
        set(value) {
            privilegeChecker_ = value
        }
    }
    public mut static prop authChecker: AuthChecker {
        get() {
            authChecher_
        }
        set(value) {
            authChecher_ = value
        }
    }
}
