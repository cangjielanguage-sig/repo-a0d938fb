package user.util

import std.time.DateTime
import crypto.crypto.SecureRandom
import utility.cache.*
import utility.jwt.JWT

public class UserSession {
    private init(){}
    private static let sessions = SimpleCache<Array<Byte>>(timeout: Duration.hour)

    private static func genKey(userId: Int64){
        'user: ${userId}'
    }
    private static func createJWT(salt: Array<Byte>){
        JWT().hmacSHA1(salt).expire(Duration.hour)//utility.jwt.JWT支持了标准库提供的全部签名算法
    }
    public static func set(userId: Int64){
        let salt = SecureRandom().nextBytes(16)
        let jwt = createJWT(salt).addPayload('userId', userId).encoder().sign()
        sessions.put(genKey(userId), salt)//每次登录都创建新的签名盐，并把它缓存在内存
        jwt
    }
    public static func remove(userId: Int64): Unit {
        sessions.remove(genKey(userId))
    }
    public static func check(jwt: String): (Bool, Int64) {
        let jwtInstance = JWT()
        let verifier = jwtInstance.verifier(jwt)//JWT实现把jwt串的数据提取出来填充到JWT实例
        if(let Some(at) <- verifier.getExpireAt()){
            if(at <= DateTime.now()){
                return (false, 0)
            }
        }
        if(let Some(userId) <- verifier.getPayloadValue<Int64>('userId')){//JWT串有userId，因此可以从中提取出userId
            if(let Some(salt) <- sessions.get(genKey(userId))){
                jwtInstance.hmacSHA1(salt)
                return (verifier.verify(), userId)//返回登录验证结果和userId
            }
        }//如果提取不到userId说明是无效访问
        (false, 0)
    }
}
