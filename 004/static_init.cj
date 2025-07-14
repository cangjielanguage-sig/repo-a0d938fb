struct UserName {
    static let name: String //这是一个静态成员变量
    //static let name = "name"//当然成员变量也可以推断
    static init(){
        name = 'name'
    }
}

main() {
    println(UserName.name) //在结构体外部只能这样访问。
}
