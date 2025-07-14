package user
//不论项目的编译目标是什么，src目录下都要有一个文件，即使这个文件什么也不做，也要有一行包声明。
//这个包就是模块名也就是项目名
import mysqlclient_ffi.*
import user.controller.*
import utility.db.SqlExecutor
import utility.http.HttpServerLauncher
import user.util.authChecker

main() {
    println('user server starting...')
    //初始化数据库驱动，本项目仅仅是一个DEMO没有采用连接池
    SqlExecutor.datasource = MysqlDriver("mysql").open(
        "HOST=127.0.0.1;USER=root;PASSWD=xxxxxx;DB=favorite;PORT=3306;UNIX_SOCKET=;CLIENT_FLAG=0",
        []
    )
    HttpServerLauncher.authChecker = authChecker//注册登录检查逻辑
    //HttpServerLauncher内部默认持有一个空的登录检查和权限检查实现，这两个实现什么也不做，仅仅是返回true
    HttpServerLauncher.launch()
}
