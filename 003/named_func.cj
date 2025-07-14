func printUser(name: String, age!: Int64, gender!: String) {
    println("${name} ${age} ${gender}")
}
func test(fn!: ()->Nothing){
  fn()
}
main() {
    let fn: (String, Int64, String) -> Unit = printUser
    fn("Bob", 24, "Male") //OK
    test{
      println('test func')
      throw Exception()
    }
    //下面的做法不行
    /*
    let fn2: (String, String, Int64) -> Unit = printUser // ERROR
    fn2("Bob", 24, "Male")
    */
}
