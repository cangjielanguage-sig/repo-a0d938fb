struct A {
    static let val = 100
}

main() {
    let a = A()
    println(a.val) // ERROR
    println(A.val) // 输出100
}
