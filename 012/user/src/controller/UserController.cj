package user.controller

import utility.http.*
import utility.http.macros.*
import utility.http.{GetMapping, PostMapping, DeleteMapping}
import user.service.impl.UserServiceImpl

@Controller
public class UserController {
    private let userService = UserServiceImpl()
    
    @PostMapping[path:'/user/registry', produces: 'application/json', ignoreAuth: true]
    public func register(
        @RequestParam name: String,
        @RequestParam password: String
    ){
        userService.register(name, password)
    }

    @PostMapping[path: '/user/session', //用户路径
                 produces: 'application/json', //Content-Type
                 ignoreAuth: true]//忽略登录检查，本项目没有权限检查的需求，HttpServerLauncher默认持有一个权限检查的空实现
    public func login(
        @RequestParam name: String, 
        @RequestParam password: String
    ){
        userService.login(name, password)
    }
    @DeleteMapping[path: '/user/session', produces: 'application/json', ignoreAuth: false]
    public func logout(@RequestHeader[name: 'User-ID'] userId: Int64){
        userService.logout(userId)
    }
}