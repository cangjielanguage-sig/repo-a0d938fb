import std.deriving.*
import std.deriving.*

@Derive[ToString, Hashable, Equatable]
@DeriveOrder[name, id, age] //按照这个顺序实现Derive指定的接口，如果使用了这个宏就必须包含全部参与计算的成员变量和发展
public class User {
    User(let id: Int64, let name: String, @DeriveExclude 
        //这个宏用来标注成员变量，意思是把它排除在外，不排除的成员变量都会被Derive编排
        private let age_: Int64) {}

    //这个宏用来标注属性，表示属性将被@Derive添加到实现接口的值当中，否则默认只有实例成员变量参与计算
    @DeriveInclude
    public prop age: Int64 {
        get() {
            age_
        }
    }
}

main() {
    let user = User(1234, 'Bob', 20)
    println(user) //宏已自动实现了ToString，输出User(name: Bob, id: 1234)
    println(user.hashCode())
}
