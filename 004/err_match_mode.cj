main() {
    let a: Any = 1
    match (a) {
        case 0 | 1 => println("0 or 1")
        case true => println(true)
        case 3 => println(3)
        case _ => println("other")
    }
}
