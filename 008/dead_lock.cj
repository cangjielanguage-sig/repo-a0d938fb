import std.sync.*

main(){
  let lock1 = ReentrantMutex()
  let lock2 = ReentrantMutex()
  let f1 = spawn{
    synchronized(lock1){
      synchronized(lock2){
        println(1234)
      }
    }
  }
  let f2 = spawn{
    synchronized(lock2){
      synchronized(lock1){
        println(5678)
      }
    }
  }
  f1.get()
  f2.get()
}
