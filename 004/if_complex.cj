main(){
    let opt = Some(1)
    let any: Any = opt
    let opt2 = Some(2)
    if (let Some(x) <- opt) {
        if (x > 0) {
            println(x)
        }
    } else if (any is Option<Int64>) {
        println("ok")
    } else if (let Some(x) <- opt && let Some(y) <- opt2){//这里还可以用逻辑或
        println('double let ${x} ${y}')
    } else {
        println("otherwise")
    }
}
