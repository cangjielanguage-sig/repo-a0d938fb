macro package test_macro.macros
import std.ast.*
public macro Concat(attr: Tokens, input: Tokens): Tokens {
    var tokens = quote()
    for(i in 0 .. input.size){
        if(i > 0){
            tokens += attr//Tokens 重载了+和[index]取值、[range]取值
        }
        tokens += input[i]
    }
    tokens.toString().toTokens()
    //Tokens实现了ToString。
    //std.ast包的所有类型、基本类型、String和Array<T> where T <: ToTokens、ArrayList<T> where T <: ToTokens都实现或扩展了std.ast.ToTokens接口
}
