import std.sync.*
public class CustomMutex <: ReentrantMutex{}
main(){
  synchronized(CustomMutex()){
    println(1)
  }
}
