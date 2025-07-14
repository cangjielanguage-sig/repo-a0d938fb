package user.service
import utility.db.RootService
public interface UserService <: RootService {
    func register(name: String, password: String): String
    func login(name: String, password: String): String
    func logout(userId: Int64): String
}