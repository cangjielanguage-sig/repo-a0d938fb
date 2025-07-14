package test
import doc.*
/*
//全局函数不能使用这个注解
@Document[note:'global function']
public func testGlobal(): Unit {}
*/
@Document[note:'test class']
public class Test{
  @Document[note:'test member function']
  public func testFunc(): Unit{}
}
