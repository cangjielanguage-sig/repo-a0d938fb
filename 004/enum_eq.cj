public enum Color {
    | Red
    | Red(UInt8)
    | Green
    | Green(UInt8)
    | Blue
    | Blue(UInt8)
    | Other(UInt8, UInt8, UInt8)
    | Mixed(Color, Color)
    public operator func ==(other: Color): Bool {
        match ((this, other)) {
            case (Red, Red) | (Green, Green) | (Blue, Blue) => true
            case (Red(x), Red(y)) => x == y
            case (Green(x), Green(y)) => x == y
            case (Blue(x), Blue(y)) => x == y
            case (Other(a, b, c), Other(x, y, z)) => a == x && b == y && c == z
            case (Mixed(a, b), Mixed(x, y)) => a == x && b == y || a == y && b == x
            //因为此处有递归调用，所以编译器无法推断函数返回类型，只能显式指定
            case _ => false
        }
    }
}
main(){
    println(Color.Red(1) == Color.Red(2))//false
}