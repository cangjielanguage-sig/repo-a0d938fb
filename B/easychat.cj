import std.io.*
import std.convert.*
import std.net.*
import std.console.*

//cjc easychat.cj -o easychat
//./easychat 127.0.0.1 6666 8888
//./easychat 127.0.0.1 8888 6666
//第一个参数是通讯目标ip，第二个参数是通讯目标的端口，第三个参数是当前进程绑定的端口号
main(args: Array<String>) {
    let reader = Console.stdIn
    let writer = Console.stdOut
    try(socket = UdpSocket(bindAt: UInt16.parse(args[2]))){
        socket.bind()
        let address = IPSocketAddress(args[0], UInt16.parse(args[1]))
        socket.connect(address)
        func check(thread: Thread){//检查线程和连接是否有效
            !(thread.hasPendingCancellation || socket.isClosed())
        }
        let rfuture = spawn{
            while(check(Thread.currentThread)){
                while(let Some(msg) <- reader.readln()){//从控制台按行读取
                    let bytes = unsafe{msg.rawData()}
                    socket.sendTo(address, bytes)//把数据发送到目标
                }
            }
        }
        let sfuture = spawn{
            while(check(Thread.currentThread)){
                let buf = Array<Byte>(1024, repeat: 0)
                let (_, len) = socket.receiveFrom(buf)//从对端读取数据
                let msg = String.fromUtf8(buf[0 .. len])
                writer.writeln("${address}: ${msg}")//把收到的数据输出到控制台
                writer.flush()//为了能在控制台及时显示刚收到的数据
            }
        }
        rfuture.get()//这两行是为了进程不会结束
        sfuture.get()
    }
}
