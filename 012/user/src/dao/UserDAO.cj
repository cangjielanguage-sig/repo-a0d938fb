package user.dao

import std.collection.ArrayList
import std.database.sql.{SqlBigInt, SqlVarchar, SqlDbType}
import utility.db.macros.DAO
import utility.db.{RootDAO, SqlExecutor}
import user.model.po.UserPO
@DAO//展开后SqlExecutor就扩展了UserDAO，一个Srvice实现可能会依赖多个DAO，所以务必确保各DAO的函数不要重名
public interface UserDAO <: RootDAO {
    func saveUser(user: UserPO): Unit {
        executor.setSql(
            '''
            insert 
            into favorite_user_info(
                 `name`,
                 `password`
         )values(?,?)'''
        ).setArgs(SqlVarchar(user.name), SqlVarchar(user.password)).insert
    }
    func findUser(name: String): UserPO {
        let row: Array<SqlDbType> = [SqlBigInt(0), SqlVarchar(''), SqlVarchar('')]
        executor/*: SqlExecutor*/.setSql(//executor是RootDAO的属性
            '''
            select `id`,
                  `name`, 
                  `password`
             from favorite_user_info 
            where `name` = ?
            limit 1'''
        ).setArg(SqlVarchar(name)).query.next(row)
        UserPO(id: (row[0] as SqlBigInt)?.value ?? 0, name: (row[1] as SqlVarchar)?.value ?? '', password: (row[2] as SqlVarchar)?.value ?? '')
    }
}
