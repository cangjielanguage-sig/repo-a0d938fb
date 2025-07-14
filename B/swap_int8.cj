import std.binary.*

main(){
  println(1i8.swapBytes())
  let buf = Array<Byte>(2, repeat: 0)
  println(true.writeBigEndian(buf))
  println(buf)
}
