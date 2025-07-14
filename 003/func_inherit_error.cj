main() {
    let fn1: () -> Bool = {=> true}
    let fn2: () -> Any = fn1
    println(fn2() as Bool)
}
