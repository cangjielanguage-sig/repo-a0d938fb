macro package test_macro.macros
import std.ast.*
import std.collection.ArrayList
public macro Stopwatch(input: Tokens): Tokens{
    let decl = parseDecl(input)
    match(decl){
        case d: FuncDecl => weave(d)
        case d: ClassDecl => weave(d.body)
        case d: StructDecl => weave(d.body)
        case d: EnumDecl => weave(d.decls)
        case _ => diagReport(ERROR, input, '现在只支持函数、类、结构体、枚举声明','')
    }
    quote($decl)
}
func weave(body: Body){
    weave(body.decls)
}
func weave(decls: ArrayList<Decl>){
    for(d in decls){
        match(d){
            case x: FuncDecl => weave(x)
            case _ => ()
        }
    }
}
func weave(decl: FuncDecl): Tokens{
    let name = Token(STRING_LITERAL, decl.identifier.value)
    decl.block.nodes = FuncDecl(quote(
        func f(){
            func callee(){
                $(decl.block.nodes)
            }
            let start = MonoTime.now()
            try{
                return callee()
            }finally{
                println($(name) + ': ${MonoTime.now() - start}')
            }
        }
    )).block.nodes
    quote($decl)
}