package user.service
import utility.db.RootService

public interface FavoriteService <: RootService {
    func add(userId: Int64, url: String): String
    func query(userId: Int64, page: Int64, pageSize: Int64): String
    func delete(userId: Int64, id: Int64): String
}