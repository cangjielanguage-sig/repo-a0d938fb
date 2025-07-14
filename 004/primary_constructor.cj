struct User {
    User(let name: String, var age: Int64) {
        if (age < 0) {
            this.age = 0
        }
        age = 100 //ERROR，编译器会认为试图修改函数参数，而函数参数不可变
    }
    func print() {
        println(name)
    }
}
//下面是命名的主构造函数成员变量形参
struct User2 {
    User2(let name!: String, var age!: Int64) {
        if (age < 0) {
            this.age = 0
        }
    }
    func print() {
        println(name)
    }
}

let user2 = User2(name: "Bob", age: 24)
main(){
    println('${user2.name} ${user2.age}')
}