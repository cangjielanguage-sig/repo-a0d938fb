main() {
    var f1: (Int64) -> Bool = {a => a > 0}
    let f2 = {=>} // 编译器会推断f2的类型为() -> Unit
    let f3 = {a: Int64 => a > 0}
    //闭包可以作为参数和返回值
    func test(val: Int64, fn: (Int64) -> Bool) {
        return {
            => if (fn(val)) {
                1
            } else {
                0
            }
        }
    }
    test(1, {i => i > 0})
    func test2(arg: Int64) {
        arg == 0
    }
    f1 = test2 //函数可以作为值为变量赋值
    test(1, f1)
    test(1, test2) //函数也可以作为函数参数
}
