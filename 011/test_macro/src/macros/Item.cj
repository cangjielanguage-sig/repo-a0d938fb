macro package test_macro.macros
import std.ast.*

public macro Item(name: Tokens, input: Tokens): Tokens {
    let nl = Token(NL)
    var i = 0 
    var memberTokens = quote()
    while(i < input.size){
        let t = input[i]
        if(let BITOR <- t.kind){
            i++
            let identifier = input[i]
            i++
            let lparen = input[i]
            if(let LPAREN <- lparen.kind){
                let start = i
                i++
                while(i < input.size && input[i].kind.toString() != 'RPAREN'){
                    i++
                }
                if(i < input.size){
                    memberTokens += quote(
                        public static let $(identifier) = $(name[0])$(input[start ..= i])
                    ) + nl
                }
            }
        }else if (t.kind.toString() != 'NL'){
            break
        }
        i++
    }
    quote(
        public class $(name){
            $(memberTokens)
            $(input[i .. input.size - 1])
        }
    )
}
