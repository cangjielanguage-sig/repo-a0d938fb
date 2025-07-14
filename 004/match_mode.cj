main() {
    let a = 1
    match (a) {
        case 0 | 1 => println("0 or 1")
        case x => println("${x} is an Int64") //这个绑定模式已经覆盖了所有的可能性，下面的分支不会执行了
        case 3 => println("unreachable")
    }
}
