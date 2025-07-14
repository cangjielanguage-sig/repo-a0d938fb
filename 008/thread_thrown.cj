import std.time.Duration
import std.sync.*
main(){
  let f = spawn{
    sleep(Duration.second)
    throw Exception()
  }
  println("ok")
  try{
    f.get()
  }catch(e: Exception){
    println("catch 1")
    e.printStackTrace()
    println("catch 1 end")
  }
  try{
    f.tryGet()
  }catch(e: Exception){
    println("catch 2")
    e.printStackTrace()
    println("catch 2 end")
  }
  println("end")
}
