main() {
    var hello = "Hello"
    println(hello[0] == UInt8(UInt32(r'H'))) // true
    hello = "你好"
    println(hello[0]) // 输出的是'你'字的UTF-8字节序列的第一个字节
}
