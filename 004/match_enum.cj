enum Test {
    | A
    | B(Int64)
}

main() {
    let t = Test.A
    match (t) {
        case A => println("A")
        case B(1) => println(1)
        case B(x) => println(x)
    }
}
