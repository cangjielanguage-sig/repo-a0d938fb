package user.service.impl

import encoding.json.*
import utility.db.macros.Transactional
import utility.db.SqlExecutor
import user.dao.UserDAO
import user.model.po.UserPO
import user.model.entity.UserSessionEntity
import user.service.UserService
import user.util.UserSession

public class UserServiceImpl <: UserService {
    private prop userFinder: (String) -> UserPO {
        get() {
            {//UserService接口继承了utility.db.RootService，executor是RootService的属性。
             //即使executor属性可以在当前作用域访问，当前类型也必须同时导入SqlExecutor和UserDAO两个接口，这个executor扩展才生效。其它的SqlExecutor扩展也是如此，不再赘述。
                name => executor/*: SqlExecutor*/.findUser(name)
            }
        }
    }
    @Transactional
    public func register(name: String, password: String): String {
        UserSessionEntity(name, password).checkRegistry(userFinder).register {
            u => executor.saveUser(u)
        }.toString()
    }
    public func login(name: String, password: String): String {
        UserSessionEntity(name, password).login(userFinder).toString()
    }
    public func logout(userId: Int64): String {
        UserSession.remove(userId)
        let json = JsonObject()
        json.put('status', JsonInt(1))
        json.toString()
    }
}
