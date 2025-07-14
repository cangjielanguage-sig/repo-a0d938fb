func fn(arg: Array<Int64>) {
    println(arg)
}

func fn2(arg!: Array<Int64>) {
    println(arg)
}

main(): Unit {
    fn(1, 2, 3)
    fn2(arg: [1, 2, 3]) // 命名参数只能这样调用
}
