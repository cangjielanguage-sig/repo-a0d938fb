package test_macro
import test_macro.macros.*

@Data
public class User {
    User(@DataExclude public let id: Int64, 
         private let name: String, 
         private var age: Int64) {}
}
