struct UserName {
    var name = "name"
}

main() {
    var name = UserName() //name是结构体UserName的一个实例
    name.name = "Bob"
    println(name.name) //这是在结构体外部访问实例成员变量的方式，输出Bob
    let name2 = name
    name2.name = "Alice" // ERROR
}
