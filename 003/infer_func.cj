func test(i: Any){
  match(i) {
    case x: Int64 => x
    case x: Bool => x
    case x => (x as UInt64) ?? 0
  }
}
main(){
  let val = test('a') as ToString
  println(val)
}