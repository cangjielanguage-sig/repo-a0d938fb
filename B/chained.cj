import std.io.*
main(){
  let s1 = ByteBuffer()
  s1.write(1)
  let s2 = ByteBuffer()
  s2.write(2)
  let chained = ChainedInputStream([s1, s2])
  let buf = Array<Byte>(2, repeat: 0)
  var len = chained.read(buf)
  println("${len} ${buf}")//1 [1, 0]
  len = chained.read(buf)
  println("${len} ${buf}")//1 [2, 0]
}