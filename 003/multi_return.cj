func test(): (Int64, Bool) {
    (1, true)
}

main() {
    let (x, y) = test()
    println("(${x}, ${y})") // 输出(1, true)
}
