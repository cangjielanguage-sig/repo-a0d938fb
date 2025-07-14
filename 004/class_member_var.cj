class UserName {
    var name = "name"
}

main() {
    var name = UserName() //name是结构体UserName的一个实例
    name.name = "Bob" // OK
    println(name.name)
    let name2 = name
    name2.name = "Alice" // OK
}
