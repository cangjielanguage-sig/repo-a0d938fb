// package test_macro.macros
import std.ast.*
import std.collection.LinkedList
import std.math.numeric.Decimal

private func calculate(expr: Expr): Decimal {
  match(expr){
    case x: LitConstExpr => convert(x)
    case x: ParenExpr => calculate(x.parenthesizedExpr)
    case x: BinaryExpr => 
        match(x.op.kind){
          case ADD => calculate(x.leftExpr) + calculate(x.rightExpr)
          case SUB => calculate(x.leftExpr) - calculate(x.rightExpr)
          case MUL => calculate(x.leftExpr) * calculate(x.rightExpr)
          case DIV => calculate(x.leftExpr) / calculate(x.rightExpr)
          case _ => throws(expr)
        }
    case _ => throws(expr)
  }
}
private func convert(expr: LitConstExpr): Decimal {
  let tokens = expr.toTokens()
  match(tokens.size){
    case 1 => Decimal(tokens[0].value)
    case 2 where tokens[0].value == '-' => Decimal(tokens[0].value + tokens[1].value)
    case _ => throws(tokens)
  }
}
private func throws(expr: Tokens): Nothing{
    throw Exception('ILLEGAL EXPRESSION: ${expr}')
}
private func throws(expr: Expr): Nothing{
  throws(expr.toTokens())
}
public func calculate(expr: String): Decimal {
    calculate(parseExpr(cangjieLex(expr, true)))//第二个参数是去掉kind是END结尾的Token。
}
main(args: Array<String>){
    if(args.isEmpty()){
        throw Exception('there must be one and only one command line argument, but ${if(args.isEmpty()){'it is empty.'}else{'the arguments are ${args}'}}')
    }
    println(calculate(args[0]))
}
