struct User {
    User(let name: String, var age: Int64) {}
    prop name: String { //这是一个只读的实例成员属性
        get() {
            name
        }
    }
    mut prop age: Int64 { //这是一个可读写的实例成员属性
        get() {
            age
        }
        set(value) {
            age = value
        }
    }
    func name(): String {
        this.name
    }
}
main(){
    let user = User('bob', 24)
    println(user.name)//编译器无法分辨应该使用哪个成员
}