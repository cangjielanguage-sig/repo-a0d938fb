func test(arg: Int64) {
    let val = if (arg < 0) {
        return -arg
    } else {
        arg
    }
    val * 2
}

main() {
    println(test(-1))
}
