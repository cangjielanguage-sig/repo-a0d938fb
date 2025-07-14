//以下函数都构成重载。
func test(val: Int64): Unit {
  println(val)
}
func test(val: String): Unit {
  println(val)
}
func test(val1: Int64, val2: String): String {
  "${val1} ${val2}"
}
func test(val1: String, val2: Int64): String {
  "${val1} ${val2}"
}
main(){
    test(100)
    test('200')
    test(100, '200')
    test('200', 100)
}