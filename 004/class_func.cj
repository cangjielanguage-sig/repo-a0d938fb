class User {
    User(var name: String, let age: Int64, let gender: String) {}
    func setName(name: String) {
        this.name = name
    }
}
main(){
    let user = User('bob', 24, 'male')
    user.setName('john')
    println(user.name)
}