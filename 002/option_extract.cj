main(){
    var v = Some(1)
    println(v) // Some(1)
    println(v ?? 0) // 1
    v = None
    print(v ?? 0) // 0
}