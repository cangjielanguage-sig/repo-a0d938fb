func test(val1: Int64, val2: String): String {
  "${val1} ${val2}"
}
func test(val1: String, val3!: String): String {
  "${val1} ${val2}"
}
func test(val1: String, val4!: String): String {
  "${val1} ${val2}"
}
main(){
    test(100, '200')
    test('200', val3: '300')
    test('200', val4: '400')
}