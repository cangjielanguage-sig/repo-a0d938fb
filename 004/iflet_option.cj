main(){
    var opt = Some(1)
    if (let Some(x) <- opt) {// 变量x 不可修改，只能依赖类型推断，此处x被推断为Int64
    println(x)
    } else {//如果opt是None就会执行到这个分支
    println("none")
    }
    opt = None
    if (let None <- opt) {//由于已经确认opt的类型，此处也可以把<>部分省略，编译可以推断得到此处的None就是Option<Int64>.None
    println("none")
    }
    opt = Some(1)
    //如果只希望在opt是Some时执行分支，而不关心Some的值可以有以下做法
    if (let Some(_) <- opt) {// _ 是一个占位符，表示此处有一个变量，但是不关心这个变量的值，后面的代码也用不到这个变量
    println("some")
    }
}