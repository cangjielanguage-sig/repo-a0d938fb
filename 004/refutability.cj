main() {
    let a: Any = 1
    match (a) {
        case x: Int64 => println("${x} is an Int64")
        case x: Bool => println("${x} is a Bool")
        case _ => println("other")
    }
    //或者
    match (a) {
        case x: Int64 => println("${x} is an Int64")
        case x: Bool => println("${x} is a Bool")
        case x: Int32 where x > 0 => println("${x} is an Int32 and it is greater than zero.")
        case x: Int32 => println("${x} is an Int32 and it is less than zero.")
        case x where x is String => println(x as String) // where后面跟一个逻辑表达式，逻辑表达式值为true时执行当前分支
        case _ where a is Rune => println(a as Rune) // 当然也可以使用变量占位符
        case x => match (x) { //也可以单独绑定一个变量，此时这个变量的类型与a相同，这是irrefutable模式
            case _ => println("other")
        }
    }
}
