func test() {
    var i = 1
    func inner() {
        println(i)
        i = 2 //这是允许的，仓颉允许嵌套函数修改它捕获的可变量，但是会出一个编译器警告
        println(i)
    }
    func inner2() {
        inner()
    }
    let f = inner // ERROR
    let f2 = inner2 // ERROR
    return inner // ERROR
}

main() {
    test()
}
