func fib(arg: Int64) {
    if (arg == 1 || arg == 2) {
        arg
    } else {
        fib(arg - 2) + fib(arg - 1)
    }
}

main() {
    println(fib(10))
}
