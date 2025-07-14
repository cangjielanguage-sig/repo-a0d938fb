import std.net.*
import std.posix.*
import std.posix.*
import std.process.Process
main() {
    //首先确保当前用户对相应目录有读写权限
    let path = '/tmp/unix_socket_file'
    //进程退出时把创建的文件删除
    Process.current.atExit {unlink(path)}
    if (isSock(path)) {//isSock函数用来确认文件是否存在且是不是套接字文件
      //如果文件已经存在了就先删除它
        unlink(path)
        println("unlinked")
    }
    spawn {
        try (server = UnixServerSocket(bindAt: path)) {
            server.bind()
            try (socket = server.accept()) {
                var buf = Array<Byte>(8, repeat: 0)
                let len = socket.read(buf)
                buf = buf[0..len]
                for (i in 0..buf.size) {
                    buf[i] = buf[i] * 2
                }
                socket.write(buf)
            }
        }
    }
    try (socket = UnixSocket(path)) {
        socket.connect()
        socket.write([1, 2, 3, 4])
        let buf = Array<Byte>(8, repeat: 0)
        println(socket.read(buf))
        println(buf)
    }
}
