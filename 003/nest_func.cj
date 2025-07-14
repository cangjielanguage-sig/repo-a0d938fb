func test(a: Int64) {
    let b = true
    func inner1() {
        println("${a} ${b}")
    }
    func inner2(a: String, b: Bool) {
        println("${a} ${b}") //覆盖了函数test的参数a和局部变量b，此处输出的是inner2的两个参数的值
    }
    println("${a} ${b}") //输出test函数的参数值和局部变量b
    func inner3() {
        println(c) //编译错误，标识符c未定义
    }
    let c = "haha"
}

main() {
    test(100)
}
