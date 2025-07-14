struct User {
    User(let name: String, let age: Int64) {}
    init() {
        //在this(...)前面不能有别的代码
        this("Bob", 24)
        // 其它的初始化代码，
    }
    init(name: String) {
        this(name, 24)
    }
}
main(){
    let user = User('bob', 24)
    println('${user.name} ${user.age}')
}