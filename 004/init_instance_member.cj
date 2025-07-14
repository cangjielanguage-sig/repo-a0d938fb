struct UserName {
    let name: String
    let age: Int64
    init(name: String, age: Int64) {
        this.name = name
        println(name) //OK
        printlnUser() //ERROR，实例成员变量没有完成初始化，即使这个函数没有用到未初始化的成员变量
        this.age = age
    }
    func printlnUser() {
        println(name)
    }
}
main(){
    let user = UserName('bob', 24)
    user.printUser()
}