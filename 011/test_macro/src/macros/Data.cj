macro package test_macro.macros
import std.ast.*
import std.collection.{ArrayList, HashSet}
//只能标注类，标注其它声明会出错
public macro Data(input: Tokens): Tokens {
    var tokens = input
    match(parseDecl(input)){
        case x: ClassDecl => 
            let excluded = HashSet<String>()
            for(m in getChildMessages('DataExclude')){
                excluded.put(m.getString('exclude'))
            }
            let decls = x.body.decls
            let props = ArrayList<Decl>()
            let vars = ArrayList<Decl>()
            for(d in decls){
                func gen(v: VarDecl){
                    var notGen = false
                    for(m in v.modifiers where m.keyword.value == 'static' || m.keyword.value == 'public'){
                        notGen = true
                        break
                    }
                    if(notGen){
                        return
                    }
                    let name = v.identifier
                    if(excluded.contains(name.value)){
                        return
                    }
                    let t = v.declType
                    let mutable = v.keyword.value == 'var'
                    v.identifier = Token(IDENTIFIER, v.identifier.value + '_')
                    let (mutToken, setter) = if(mutable){
                        (quote(mut), quote(
                            set(value){
                              $(v.identifier) = value
                            }
                        ))
                    }else{
                        let empty = quote()
                        (empty, empty)
                    }
                    props.append(PropDecl(quote(
                        public $mutToken prop $name: $(t){
                            get(){
                              $(v.identifier)
                            }
                            $(setter)
                        }
                    )))
                }
                if(let Some(v) <- (d as VarDecl)){
                    gen(v)
                }else if(let Some(pc) <- (d as PrimaryCtorDecl)){
                    let args = ArrayList<FuncParam>()
                    for(p in pc.funcParams where p.isMemberParam()){
                        let member = VarDecl()
                        member.modifiers = p.modifiers
                        member.keyword = p.keyword
                        member.identifier = p.identifier
                        member.colon = p.colon
                        member.declType = p.paramType
                        if(p.assign.kind.toString() == 'ASSIGN'){
                            member.assign = p.assign
                            member.expr = p.expr
                        }
                        vars.append(member)
                        args.append(p)
                        p.modifiers = ArrayList<Modifier>()
                        p.keyword = Token(ILLEGAL)
                        gen(member)
                    }
                    let ctorBody = pc.block.nodes
                    for(i in 0 .. vars.size){
                        ctorBody.prepend(parseExpr(quote(this.$(vars[i].identifier) = $(args[i].identifier))))
                    }
                }
            }
            decls.prependAll(vars)
            decls.appendAll(props)
            tokens = quote($x)
        case _ => diagReport(ERROR, input, 'Data accept class decl only.', '')
    }
    tokens
}
//只接收实例成员变量或成员变量形参
public macro DataExclude(input: Tokens): Tokens{
    match(parseDecl(input)){
        case x: VarDecl => 
            for(m in x.modifiers where m.keyword.value == 'static'){
                diagReport(WARNING, input, 'DataExclude accepts instance var decl only.', '')
                return input
            }
            assertParentContext('Data')
            setItem('exclude', x.identifier.value)
            ()
        case _ => diagReport(WARNING, input, 'DataExclude accepts instance var decl only.', '')
    }
    input
}