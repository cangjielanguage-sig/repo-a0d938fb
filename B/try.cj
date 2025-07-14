public class Test <: Resource{
  public func isClosed(): Bool{
    false
  }
  public func close(): Unit{
    println("closed")
  }
  public func test(){
    throw Exception()
  }
}
main(){
  let t_ = Test()
  try(t = t_){
    t.test()
  }catch(e: Exception){
    println("caught")
    e.printStackTrace()
  }finally{
    println("finally")
  }
}