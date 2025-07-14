import std.ast.*
main(){
   let tokens: Tokens = quote(let value: Int64 = 2 ** 10)
   for(t in tokens){
     println(t.kind)
   }
   let decl = parseDecl(tokens)
   match(decl){
     case d: VarDecl => 
       let dt: TypeNode = d.declType
       let pt = (dt as PrimitiveType).getOrThrow()
       let (keyword, identifier, colon, ptkeyword, assign): (Token, Token, Token, Token, Token) = (d.keyword, d.identifier, d.colon, pt.keyword, d.assign)
       println('${keyword.kind} ${identifier.kind} ${colon.kind} ${ptkeyword.kind} ${assign.kind}')
       //输出：LET IDENTIFIER COLON INT64 =
       println('${keyword.value} ${identifier.value}      ${colon.value}     ${ptkeyword.value} ${assign.value}')
       //输出：let value      :     Int64 =
       print('${keyword.kind}[${keyword.value}] ${identifier.kind}[${identifier.value}]${colon.kind}[${colon.value}] ${pt.keyword.value} ${d.assign.value} ')
       let expr = d.expr
       let binary = (expr as BinaryExpr).getOrThrow()
       let left = binary.leftExpr
       let right = binary.rightExpr
       let op = binary.op
       let leftConst = (left as LitConstExpr).getOrThrow()
       let rightConst = (right as LitConstExpr).getOrThrow()
       println('${leftConst.literal.kind} ${op.kind} ${rightConst.literal.kind}')
       //输出：INTEGER_LITERAL EXP INTEGER_LITERAL
       println('${leftConst.literal.value}               ${op.value}  ${rightConst.literal.value}')
       //输出：2               **  10
     case _ => println('no')
   }
}