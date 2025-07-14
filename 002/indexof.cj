main() {
    var s = "hello"
    s = s.replace('l', "L")
    println(s) // heLLo
    s = "helloworld"
    s = s.replace("o", "O")
    println(s) // hellOwOrld
    println(s.indexOf("ell")) // Some(1)
    println(s.indexOf("ello")) // None<Int64>
}
