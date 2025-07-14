main() {
    let array = [1, 2, 3] //构造了一个Int64数组
    let empty: Array<Int64> = [] //构造了一个空的Int64数组

    //上面的数组等价于下面的代码
    // let array: Array<Int64> = [1, 2, 3]//Array是数组类型，数组元素的类型由<>内的类型名指定
    array[0] = 4
    println(array) //输出[4, 2, 3]
}
