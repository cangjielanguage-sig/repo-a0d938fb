func test() {
    var r = 0
    for (i in 0..10) {
        if (i == 9) {
            return r
        } else {
            r += i
        }
    }
    0
}

main() {
    println(test())
}
