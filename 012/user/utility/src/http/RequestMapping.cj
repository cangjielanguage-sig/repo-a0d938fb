/*
    Copyright (c) [2022] [WuJingrun（吴京润）]
    fountain is licensed under Mulan PSL v2.
    You can use this software according to the terms and conditions of the Mulan PSL v2.
    You may obtain a copy of Mulan PSL v2 at:
            http://license.coscl.org.cn/MulanPSL2
    THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
    See the Mulan PSL v2 for more details.
*/
package utility.http

sealed abstract class RequestMapping{
    public const RequestMapping(
        private let consumes!: String = '',//对应请求头Content-Type，可以是,分割的多个mime type
        private let produces!: String = '',//对应请求头Accept，可以是,分割的多个mime type
        private let ignoreAuth!: Bool = false,//是否忽略登录状态验证
        private let ignorePrivilege!: Bool = false,//是否忽略权限检查
        private let method!: RequestMethod,//请求方法
        private let path!: String = ""//请求路径
    ){}

    /**
     * 当前RequestMapping转化成请求元数据，参数是请求执行逻辑，这个函数在HttpServerLauncher.register函数调用。
     * @param handler 参数被HttpServer.register()内用反射调被RequestMapping实例标注的函数
     */
    public func toMeta(handler: (HttpContext, Bool, PathPattern) -> Unit): RequestMeta{
        RequestMeta(
            consumes: this.consumes.split(','),
            produces: this.produces.split(','),
            ignoreAuth: this.ignoreAuth,
            ignorePrivilege: this.ignorePrivilege,
            method: this.method,
            path: this.path,
            handler: handler
        )
    }
}
/**
 * 每个请求方法一个RequestMapping的子类
 */
@Annotation[target: [MemberFunction]]
public class PostMapping <: RequestMapping{
    public const init(
        consumes!: String = '',
        produces!: String = '',
        ignoreAuth!: Bool = false,
        ignorePrivilege!: Bool = false,
        path!: String = ""
    ){
        super(consumes: consumes, 
              produces: produces,
              ignoreAuth: ignoreAuth,
              ignorePrivilege: ignorePrivilege,
              path: path,
              method: POST)
    }
}
@Annotation[target: [MemberFunction]]
public class GetMapping <: RequestMapping{
    public const init(
        consumes!: String = '',
        produces!: String = '',
        ignoreAuth!: Bool = false,
        ignorePrivilege!: Bool = false,
        path!: String = ""
    ){
        super(consumes: consumes, 
              produces: produces,
              ignoreAuth: ignoreAuth,
              ignorePrivilege: ignorePrivilege,
              path: path,
              method: GET)
    }
}
@Annotation[target: [MemberFunction]]
public class PutMapping <: RequestMapping{
    public const init(
        consumes!: String = '',
        produces!: String = '',
        ignoreAuth!: Bool = false,
        ignorePrivilege!: Bool = false,
        path!: String = ""
    ){
        super(consumes: consumes, 
              produces: produces,
              ignoreAuth: ignoreAuth,
              ignorePrivilege: ignorePrivilege,
              path: path,
              method: PUT)
    }
}
@Annotation[target: [MemberFunction]]
public class DeleteMapping <: RequestMapping{
    public const init(
        consumes!: String = '',
        produces!: String = '',
        ignoreAuth!: Bool = false,
        ignorePrivilege!: Bool = false,
        path!: String = ""
    ){
        super(consumes: consumes, 
              produces: produces,
              ignoreAuth: ignoreAuth,
              ignorePrivilege: ignorePrivilege,
              path: path,
              method: DELETE)
    }
}
@Annotation[target: [MemberFunction]]
public class PatchMapping <: RequestMapping{
    public const init(
        consumes!: String = '',
        produces!: String = '',
        ignoreAuth!: Bool = false,
        ignorePrivilege!: Bool = false,
        path!: String = ""
    ){
        super(consumes: consumes, 
              produces: produces,
              ignoreAuth: ignoreAuth,
              ignorePrivilege: ignorePrivilege,
              path: path,
              method: PATCH)
    }
}
