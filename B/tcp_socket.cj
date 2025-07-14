import std.net.*
main(){
  spawn{
    try(server = TcpServerSocket(bindAt: 8888)){
      server.bind()
      try(socket = server.accept()){
        var buf = Array<Byte>(8, repeat: 0)
        let len = socket.read(buf)
        buf = buf[0 .. len]
        for(i in 0 .. buf.size){
          buf[i] = buf[i] * 2
        }
        socket.write(buf)
      }
    }
  }
  try(socket = TcpSocket("127.0.0.1", 8888)){
    socket.connect()
    socket.write([1,2,3,4])
    let buf = Array<Byte>(8, repeat: 0)
    println(socket.read(buf))
    println(buf)
  }
}
