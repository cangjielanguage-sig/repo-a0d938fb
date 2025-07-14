// package test_macro.macros
import std.ast.*
import std.collection.LinkedList
import std.math.numeric.Decimal

//遍历Tokens，转后缀表达式，并返回计算结果
private func calculate(expr: Tokens): Decimal {
    let stack = LinkedList<String>()
    let suffix = LinkedList<ToString>()
    var i = 0
    while(i < expr.size){
        let op = expr[i]
        match(op.kind){
            case INTEGER_LITERAL | FLOAT_LITERAL =>
                suffix.append(Decimal(op.value))
            case MUL | DIV | ADD | SUB =>
                if(i == 0){
                    match(expr[i + 1].kind){
                        case MUL | DIV | ADD | SUB | LPAREN | RPAREN => throw throws(expr)
                        case INTEGER_LITERAL | FLOAT_LITERAL =>
                            if(op.value == '-'){
                                i++
                                suffix.append(-Decimal(expr[i].value))
                                i++
                                continue
                            }else{
                                throw throws(expr)
                            }
                        case _ => throw throws(expr)
                    }
                }else if(op.value == '-' ){
                    match((expr[i - 1].kind, expr[i + 1].kind)){
                        case (ADD, INTEGER_LITERAL) | (ADD, FLOAT_LITERAL) |
                             (SUB, INTEGER_LITERAL) | (SUB, FLOAT_LITERAL) |
                             (MUL, INTEGER_LITERAL) | (MUL, FLOAT_LITERAL) |
                             (DIV, INTEGER_LITERAL) | (DIV, FLOAT_LITERAL) |
                             (LPAREN, INTEGER_LITERAL) | (LPAREN, FLOAT_LITERAL) => 
                                i++ 
                                suffix.append(-Decimal(expr[i].value))
                                i++
                                continue
                        case _ => ()
                    }
                }
                match((expr[i - 1].kind, expr[i + 1].kind)){
                    case (INTEGER_LITERAL, INTEGER_LITERAL) | (INTEGER_LITERAL, FLOAT_LITERAL) |
                         (FLOAT_LITERAL, INTEGER_LITERAL) | (FLOAT_LITERAL, FLOAT_LITERAL) |
                         (INTEGER_LITERAL, LPAREN) | (FLOAT_LITERAL, LPAREN) |
                         (RPAREN, INTEGER_LITERAL) | (RPAREN, FLOAT_LITERAL) |
                         (RPAREN, LPAREN) | (RPAREN, SUB) |
                         (INTEGER_LITERAL, SUB) | (FLOAT_LITERAL, SUB) => ()
                    case _ => 
                        throw throws(expr) 
                }
                while(!stack.isEmpty() && priority(stack.first.getOrThrow()) >= priority(op.value)){
                    suffix.append(stack.popFirst().getOrThrow())
                }
                stack.prepend(op.value)
            case LPAREN =>
                stack.prepend(op.value)
            case RPAREN =>
                while(true){
                    let symbol = stack.popFirst().getOrThrow{throws(expr)}
                    if(symbol != '('){
                        suffix.append(symbol)
                    }else{
                        break
                    }
                }
            case _ => 
                throw throws(expr)
        }
        i++
    }
    while(let Some(op) <- stack.popFirst()){
        if(op == '(' || op == ')'){
            throw throws(expr)
        }
        suffix.append(op)
    }
    let semi = LinkedList<Decimal>()
    for(op in suffix){
        match(op){
            case x: Decimal => semi.prepend(x)
            case x: String => 
                if(let (Some(right), Some(left)) <- (semi.popFirst(), semi.popFirst())){
                    match(x){
                        case '+' => semi.prepend(left + right)
                        case '-' => semi.prepend(left - right)
                        case '*' => semi.prepend(left * right)
                        case '/' => semi.prepend(left / right)
                        case _ => throw throws(expr)
                    }
                }else{
                    throw throws(expr)
                }
            case _ => throw throws(expr)
        }
    }
    if(semi.size > 1){
        throw throws(expr)
    }
    semi.popFirst().getOrThrow{throws(expr)}
}
private func priority(op: String){
    match(op){
        case '+' | '-' => 1
        case '*' | '/' => 2
        case '(' => 0
        case _ => throw Exception('ILLEGAL OPERATOR: ${op}')
    }
}
private func throws(expr: Tokens){
    Exception('ILLEGAL EXPRESSION: ${expr}')
}
public func calculate(expr: String): Decimal {
    calculate(cangjieLex(expr, true))//第二个参数是去掉kind是END结尾的Token。
}
main(args: Array<String>){
    if(args.isEmpty()){
        throw Exception('there must be one and only one command line argument, but ${if(args.isEmpty()){'it is empty.'}else{'the arguments are ${args}'}}')
    }
    var expr = args.toString()
    expr = expr[1 .. expr.size - 1].replace(',', '').replace(' ', '')
    println(calculate(expr))
}
