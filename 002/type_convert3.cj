main(){
    let i: Any = 1i64
    let v = i as Int64
    println(v is Option<Int64>) // true
    println(v)//输出Some(1)
    println((v as UInt64))//输出None
}