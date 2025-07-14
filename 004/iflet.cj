main() {
  let x = 1
  if (let 1 <- x) {
    println("constant")
  }
  if (let _ <- 0) {
    println("wildcard")
  }
  if (let y <- x) {
    println("bound")
  }
  if (let (1,2) <- (x,2)) {
    println("tuple and constant")
  }
  if (let (a, b) <- (x, 2)) {
    println("tuple and bound(${a}, ${b})")
  }
  if (let (a, _) <- (x, 2)) {
    println("tuple and wildcard")
  }
  var e = Test.A
  if (let A <- e) {
    println("enum")
  }
  e = Test.B(1)
  if (let B(x) <- e) {
    println(x)
  }
}
enum Test{
 | A
 | B(Int64)
}
