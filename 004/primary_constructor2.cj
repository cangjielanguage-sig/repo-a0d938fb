struct User3 {
    let name: String
    User3(name!: String, var age!: Int64) {
        this.name = name
        if (age < 0) {
            this.age = 0
        }
    }
    func print() {
        println(name)
    }
}

let user3 = User3(name: "Bob", age: 24)
main(){
    println('${user3.name} ${user3.age}')
}