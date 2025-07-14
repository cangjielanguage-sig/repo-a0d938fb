macro package test_macro.macros
import std.ast.*
public macro Memorize(input: Tokens): Tokens {
  let nl = Token(NL)
  let decl = FuncDecl(input)
  let params = decl.funcParams
  let firstParam = params[0]
  let psize = params.size
  let declType = decl.declType
  let paramName = firstParam.identifier
  let callee = Token(IDENTIFIER, 'callee')
  let bodyTokens = decl.block.nodes.toTokens()
  var calleeNodes = quote() + nl
  for(t in bodyTokens){//把函数体里与函数名相同的标识符都替换成callee
    if(let (IDENTIFIER, x) <- (t.kind, t.value)){
        if(x == decl.identifier.value){
            calleeNodes += callee
            continue
        }
    }
    calleeNodes += t
  }
  calleeNodes += nl
  //生成一个叫做callee的函数，实现记忆重复计算的结果
  let calleeFn = quote(
    func callee($(params)): $(declType){
        if(let Some(x) <- mem.get($(paramName))){
          x
        }else{
          let x = {=>$(calleeNodes)}()
          mem[$(paramName)] = x
          x
        }
    }
  )
  //单参数且参数可以做HashMap的key，执行缓存逻辑，否则执行原逻辑
  let result = quote(
    $(decl.modifiers) func $(decl.identifier)($(decl.funcParams)): $(declType){
      let psize = $(psize)
      if($(paramName) is Hashable && $(paramName) is Equatable<$(firstParam.paramType)> && psize == 1){
        let mem = HashMap<$(firstParam.paramType), $(declType)>()
        $(calleeFn)
        callee($(paramName))
      }else{
        $(bodyTokens)
      }
    }
  )
  result
}