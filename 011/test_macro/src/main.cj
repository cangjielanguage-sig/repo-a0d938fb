package test_macro

import test_macro.macros.*
import std.collection.HashMap
import std.time.MonoTime

main(): Int64 {
    println(@Exp(3)) // @Exp展开后是 Float64(3) ** Float64(3)
    println(@Exp((3 + 2))) //展开是Float64((3 + 2)) ** Float64((3 + 2))
    let a = 3
    println(@Exp(3 + a)) //展开是Float64(3 + a) ** Float64(3 + a)
    let b = 4
    println(@Exp(a * b)) //展开是Float64(a * b) ** Float64(a * b)
    println(@Exp(if(a == 3){a * b}else{a + b}))
    //展开是Float64(if(a == 3){a * b}else{a + b}) ** Float64(if(a == 3){a * b}else{a + b})
    println(@Concat[|](1234 5 6 7 8)) //展开是1234 | 5 | 6 | 7 | 8
    println(fib(20))
    println(fib2(20))
    println(fib3(20))
    println(@sourcePackage())
    println(@sourceFile())
    println(@sourceLine())
    let user = User(1234, 'Bob', 20)
    
    return 0
}
