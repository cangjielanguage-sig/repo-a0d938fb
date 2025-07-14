main(){
    let s = #"a"#
    println(s == "a")
    let ss = #"
        abcd
        efgh
        ${i}
    "#
    let s2 = "\n        abcd\n        efgh\n        \${i}\n    "
    println(ss == s2) // true
    println("${ss.size} ${s2.size}")
    println(ss)
    println(s2)
}