package user.service.impl

import encoding.json.*
import utility.db.macros.Transactional
import utility.db.SqlExecutor
import user.dao.FavoriteDAO
import user.model.entity.FavoriteEntity
import user.service.FavoriteService

public class FavoriteServiceImpl <: FavoriteService {
    @Transactional
    public func add(userId: Int64, url: String): String{
        FavoriteEntity(userId, url).exists{uid, md5 =>
            executor.findFavoriteId(uid, md5)
        }.save{uid, md5, url => 
            executor.saveFavorite(uid, md5, url)
        }.toString()
    }
    public func query(userId: Int64, page: Int64, pageSize: Int64): String{
        try{
        let list = executor.queryFavorites(userId, page, pageSize)
        let json = JsonObject()
        json.put('statis', JsonInt(1))
        json.put('list', list)
        json.toString()
        }catch(e: Exception){
            e.printStackTrace()
            throw e
        }
    }
    @Transactional
    public func delete(userId: Int64, id: Int64): String{
        executor.deleteFavorite(userId, id)
        let json = JsonObject()
        json.put('status', JsonInt(1))
        json.toString()
    }
}
