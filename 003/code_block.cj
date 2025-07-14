func test(a: Int64, fn!: ()-> Unit = {=>}){
    fn()
    println(a)
}
main(){
  test(123)
  {
    var i = 0
    i++
    println(i)
  }
}