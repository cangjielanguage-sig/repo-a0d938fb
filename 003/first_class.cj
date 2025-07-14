//下面的三个函数声明可以为上面的三个变量赋值
func test1(): Unit {}

func test2(arg: Int64) {
    "${arg}"
}

func test3(arg1: Int64, arg2: Bool) {
    "(${arg1}, ${arg2})"
}

main() {
    let f1: () -> Unit //表示一个无参且返回类型是Unit的函数
    let f2: (Int64) -> String //表示一个参数是Int64且返回String的函数
    let f3: (Int64, Bool) -> String //表示一个参数是Int64和Bool且返回String的函数
    (f1, f2, f3) = (test1, test2, test3) //一行元组完成赋值
    f1()
    println(f2(100))
    println(f3(100, true))
}
