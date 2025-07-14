package user.dao

import std.collection.ArrayList
import std.database.sql.{SqlBigInt, SqlVarchar, SqlNullableBigInt, SqlTimestamp, SqlDbType, QueryResult}
import std.time.DateTime
import encoding.json.*
import utility.db.macros.DAO
import utility.db.{RootDAO, SqlExecutor}
import user.model.po.FavoritePO

@DAO
public interface FavoriteDAO <: RootDAO {
    func saveFavorite(userId: Int64, md5: String, url: String): Int64 {
        executor.setSql(
            '''
        insert 
         into favorite(
              user_id,
              md5,
              url
      )values(?, ?, ?)
        '''
        ).setArgs(SqlBigInt(userId), SqlVarchar(md5), SqlVarchar(url)).insert.lastInsertId
    }
    func findFavoriteId(userId: Int64, md5: String): Bool {
        let id = Array<SqlDbType>(1, repeat: SqlNullableBigInt(None))
        executor.setSql(
            '''
        select id 
          from favorite 
         where user_id = ? 
           and md5 = ?
            '''
        ).setArgs(SqlBigInt(userId), SqlVarchar(md5)).query.next(id)
        (id[0] as SqlNullableBigInt).getOrThrow().value.isSome()
    }
    func queryFavorites(userId: Int64, page: Int64, pageSize: Int64): JsonArray {
        let start = (page - 1) * pageSize
        let r = executor.setSql(
            '''
        select user_id,
               url,
               save_time
          from favorite 
         where user_id = ? 
         limit ?, ?
        '''
        ).setArgs(SqlBigInt(userId), SqlBigInt(start), SqlBigInt(pageSize)).query
        populateFavorites(r)
    }
    func deleteFavorite(userId: Int64, id: Int64) {
        executor.setSql(
            '''
        delete 
          from favorite 
         where user_id = ?
           and id = ?
        ''')
        .setArgs(SqlBigInt(userId), SqlBigInt(id)).delete
    }
}

private func populateFavorites(result: QueryResult): JsonArray {
    let array = Array<SqlDbType>(3) {
        i => match (i) {
            case 0 => SqlBigInt(0)
            case 1 => SqlVarchar('')
            case 2 => SqlTimestamp(DateTime.now())
            case _ => throw Exception('unreachable')
        }
    }
    let jarray = JsonArray()
    while (result.next(array)) {
        let userId = (array[0] as SqlBigInt)?.value ?? 0
        let url = (array[1] as SqlVarchar)?.value ?? ''
        let saveTime = (array[2] as SqlTimestamp)?.value ?? DateTime.UnixEpoch
        let json = JsonObject()
        json.put('userId', JsonInt(userId))
        json.put('url', JsonString(url))
        json.put('saveTime', JsonString(saveTime.toString('yyyy-MM-dd HH:mm:ss')))
        jarray.add(json)
    }
    jarray
}
