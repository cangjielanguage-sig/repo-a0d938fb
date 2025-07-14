main() {
    for (x in 0..10 where x % 2 == 0) {
        // where后面是逻辑表达式。只有where后面的逻辑表达式为true的才会执行循环体，不过不论这个逻辑表达式的值是什么，遍历的序列都会从头遍历到尾。
        println(x)
    }
}
