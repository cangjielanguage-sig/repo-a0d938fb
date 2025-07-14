package user.controller

import utility.http.*
import utility.http.macros.*
import utility.http.{GetMapping, PostMapping, DeleteMapping}

import user.service.impl.FavoriteServiceImpl

@Controller
public class FavoriteController {
    private let favoriteService = FavoriteServiceImpl()
    @PostMapping[path:'/user/favorite', produces: 'application/json', ignoreAuth: false]
    public func save(
        @RequestHeader[name: 'User-ID'] userId: Int64,
        @RequestParam url: String
    ){
        favoriteService.add(userId, url)
    }
    @GetMapping[path: '/user/favorite/{page}/{pageSize}', produces: 'application/json', ignoreAuth: false]
    public func queryPage(
        @RequestHeader[name: 'User-ID'] userId: Int64,
        @PathVariable page: Int64,
        @PathVariable pageSize: Int64
    ){
        favoriteService.query(userId, page, pageSize)
    }
    //检查登录状态
    @DeleteMapping[path: '/user/favorite/{id}', produces: 'application/json', ignoreAuth: false]
    public func delete(
        @RequestHeader[name: 'User-ID'] userId: Int64,//检查登录状态后会把JWT里的usreId提取出来填到请求头User-ID
        @PathVariable id: Int64//从请求路径提取请求参数
    ){
        favoriteService.delete(userId, id)
    }
}
