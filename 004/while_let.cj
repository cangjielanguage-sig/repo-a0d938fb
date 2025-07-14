main() {
    var opt = Some(1)
    while (let Some(x) <- opt) { //当opt能匹配这个模式就执行循环体，直到opt是None结束循环，这个x是不可变量。
        println(x)
        if (x < 10) {
            opt = x + 1
        } else {
            opt = None
        }
    }
}
