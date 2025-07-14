main(){
    func test(){
        println(1)
    }() // ERROR
    func (){
        println(1)
    }() // ERROR
}