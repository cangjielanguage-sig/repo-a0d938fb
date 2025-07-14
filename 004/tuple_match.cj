main() {
    let tuple = (true, 100)
    match (tuple) {
        case (false, 100) => println("(false, 100)")
        case (x, 100) => println("(${x}, 100)")
        case (x, y) => println("(${x}, ${y})")
    }
    match (tuple) {
        case (false, 100) => println("(false, 100)")
        case (x, 100) => println("(${x}, 100)")
        case _ => println("_")
    }
    match (tuple) {
        case (false, 100) => println("(false, 100)")
        case (x, 100) => println("(${x}, 100)")
        case (x, y) => println("(${x}, ${y})")
    }
    match (tuple) {
        case (false, 100) => println("(false, 100)")
        case (x, 100) => println("(${x}, 100)")
        case (_, y) => println("(_, ${y})")
    }
}
