package test_macro
import test_macro.macros.*
import std.collection.HashMap
import std.time.MonoTime
@Stopwatch
@Memorize//当宏接收的参数是一个声明就不必用括号把它包含起来了
public func fib(n: Int64): Int64 {
    if(n == 1 || n == 2) {
        return 1
    }
    return fib(n - 1) + fib(n - 2)
}
@Stopwatch
func fib2(n: Int64): Int64{
    if(n == 1 || n == 2){
        return 1
    }
    var f1 = 1
    var f2 = 1
    for(i in 3 ..= n){
        let t = f1 + f2
        f1 = f2
        f2 = t
    }
    f2
}
@Stopwatch
func fib3(n: Int64): Int64{
    fib4(n)
}
func fib4(n: Int64): Int64{
    if(n == 1 || n == 2) {
        return 1
    }
    return fib4(n - 1) + fib4(n - 2)
}