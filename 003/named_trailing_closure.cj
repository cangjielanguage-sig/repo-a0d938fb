func test(val: Int64, fn!: (Int64) -> String) {
    println(fn(val))
}

main() {
    test(212) {v => "${v}"} //OK
}
