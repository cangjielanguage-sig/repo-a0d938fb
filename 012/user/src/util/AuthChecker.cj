package user.util

import net.http.HttpContext
import utility.http.{AuthChecker, PathPattern}

public class AuthCheckerImpl <: AuthChecker {
    private init(){}
    static let instance = AuthCheckerImpl()
    public func check(ctx: HttpContext, patterns: PathPattern): Bool {
        let auth = ctx.request.headers.getFirst('Authorization')
        if(let Some(x) <- auth){
            let (checked, userId) = UserSession.check(x)
            if(checked){
                ctx.request.headers.set('User-ID', userId.toString())
            }
            checked
        }else{
            false
        }
    }
}
public let authChecker: AuthChecker = AuthCheckerImpl.instance