import std.io.*
main(){
  let stream = ByteBuffer()
  println(stream.position)
  stream.write([1,2])
  println(stream.position)
  stream.read([0])
  println(stream.position)
  let stream2 = stream.clone()
  stream2.write([3,4,5,6])
  println(stream.bytes())
  stream.seek(Begin(1))
  println(stream.position)
  stream.seek(End(-1))
  println(stream.position)
  stream.seek(End(-1))
  println(stream.position)
}