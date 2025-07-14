main() {
    var array = Array(10) {i => i}
    let arr2 = array[3..8]
    arr2[0..3] = [2, 4, 6]
    println(array) //输出[0, 1, 2, 2, 4, 6, 6, 7, 8, 9]
    let old = array
    array = Array(20) {
        i => //可以用这种方式为数组扩容
        if (i < 10) {
            old[i]
        } else {
            0
        }
    }
    println(array)
}
