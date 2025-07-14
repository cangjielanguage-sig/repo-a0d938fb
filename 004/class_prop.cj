class User {
    User(var name_: String, let age_: Int64, let gender_: String) {}
    mut prop name: String {
        get() {
            name_
        }
        set(value) {
            name_ = value
        }
    }
    prop age: Int64 {
        get() {
            age_
        }
    }
    prop gender: String {
        get() {
            gender_
        }
    }
    static prop male: String {
        get() {
            "male"
        }
    }
    static prop female: String {
        get() {
            "female"
        }
    }
}
main(){
    let user = User('bob', 24, User.male)
    println('${user.name}, ${user.age}, ${user.gender}')
}