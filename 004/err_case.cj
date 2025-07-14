main() {
    let a: Any = 1
    match (a) {
        case x: Int64 | x: Bool => println("${x} is an Int64") //ERROR
        case x: Char | String => println("${x} is a Bool") // ERROR
        case _ => println("other")
    }
}
