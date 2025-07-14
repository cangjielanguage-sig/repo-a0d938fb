main() {
    func test(fn: () -> Unit) {
        fn()
    }
    test {println("OK")} //这个优化就是省略了=> 
}
