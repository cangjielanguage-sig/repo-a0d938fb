main() {
    let i = 1
    match (i) {
        case 0 => println(0) //常量匹配是refutable模式。
        case 1 => println(1)
        case 2 | 3 => println("2|3") //字面量匹配时，一个`case`后面可以用`|`分割多个待匹配的值。
        case _ => println("other") //通配符匹配是irretable模式，如果没有这个分支会报编译错误，因为match强制要求必须有一个分支会匹配到变量i
    }
}
