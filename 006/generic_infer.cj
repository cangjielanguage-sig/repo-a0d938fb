class Test<T> <: ToString where T <: ToString{
  private let v: String
  public init(v: T){
    this.v = v.toString()
  }
  public func toString(): String{
    v
  }
}
main(){
  println(Test(10234))
}

