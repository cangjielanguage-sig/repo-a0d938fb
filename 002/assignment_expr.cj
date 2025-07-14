main(): Unit {
    var a: Int64
    a = 1 // 赋值结束，a的值是1，但是整个表达式的类型是Unit
    println(a) //输出1
    let b = (a = 2) // 因此b的类型会被推断为Unit，而不是Int64
    println(a) // 输出2
    println(b is Unit) // 输出true，is是一个操作符，详见2.5.7小节

}
