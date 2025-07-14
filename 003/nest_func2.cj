func test(a: Int64) {
    let b = true
    inner() //这里会出标识符未定义错误
    func inner() {
        println("${a} ${b}")
    }
}
main(){
    test(100)
}