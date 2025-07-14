struct User {
    User(let name_: String, var age_: Int64) {}
    prop name: String { //这是一个只读的实例成员属性
        get() {
            name_
        }
    }
    mut prop age: Int64 { //这是一个可读写的实例成员属性
        get() {
            age_
        }
        set(value) {
            age_ = value
        }
    }
}

main() {
    var user = User("Bob", 24)
    let (name, age) = (user.name, user.age)
    println("${name}, ${age}") // 输出：(Bob, 24)
    user.age = 25
    println(user.age) // 输出：25
}
