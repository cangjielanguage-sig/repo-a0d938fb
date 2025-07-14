macro package test_macro.macros
import std.ast.*
//展开结束是x的x次方，x可以是任意仓颉语法单元，
//如果x不是合法的仓颉表达式或者这个表达式不能计算乘方，将会出编译错误，不过这个宏会正确地执行
public macro Exp(input: Tokens): Tokens {
    quote(Float64($(input)) ** Float64($(input)))
}
