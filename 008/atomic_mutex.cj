import std.sync.*
import std.time.*
main(){
  var v = AtomicInt64(0)
  var s = MonoTime.now()
  for(_ in 0 .. 100000){
    v.fetchAdd(1)
  }
  var e = MonoTime.now()
  println(e - s)
  s = e
  var i = 0
  let mutex = ReentrantMutex()
    for(_ in 0 .. 100000){
      synchronized(mutex){
        i += 1
      }
    }
  println(MonoTime.now() - s)
}
