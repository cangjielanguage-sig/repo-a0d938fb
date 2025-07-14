main(){
    var s = Some("hello")
    println(s?[0 .. 3]) // Some("hel")
    println(s?.replace("h", "H")) // Some("Hello")
    s = None
    println(s?[0 .. 3]) // None
}
