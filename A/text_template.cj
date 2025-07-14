from std import convert.*
from std import collection.ArrayList
from std import reflect.*
abstract class Value2String <: ToString {
  func format<T>(data: Array<T>): String where T <: ToString {
    match(this){
      case x: OriginValue2String => x.doFormat()
      case x: Value2PlainString => x.doFormat<T>(data)
    }
  }
}
class OriginValue2String <: Value2String {
  OriginValue2String(private let value: String){}
  func doFormat(): String {
    value
  }
  public func toString(): String{
    value
  }
}
class Value2PlainString <: Value2String {
  Value2PlainString(private let index: Int64){}
  func doFormat<T>(data: Array<T>): String where T <: ToString {
    data[index].toString()
  }
  public func toString(): String {
    "#{${index}}"
  }
}
public class TextTemplate <: ToString{
  private let parts = ArrayList<Value2String>()
  private init(){}
  public func toString(): String {
    parts.toString()
  }
  public static func compile(template: String): TextTemplate {
    let tpl = TextTemplate()
    let builder = ArrayList<Byte>()
    func part(){
      let utf8 = builder.toArray()
      let txt = String.fromUtf8(utf8)
      builder.clear()
      txt
    }
    func append(fn: ()->Value2String) {
      if(builder.size > 0) {
        tpl.parts.append(fn())
      }
    }
    func appendOrigin(){
      append{OriginValue2String(part())}
    }
    func appendPlain(){
      let size = tpl.parts.size
      append{
        Value2PlainString(Int64.parse(part()))
      }
      if(size == tpl.parts.size){
        throw TextTemplateException("template is illegal: ${template}, ${tpl}")
      }
    }
    let itr = template.iterator()
    for (b in itr) {
      match(b) {
        case b'#' => match(itr.next()) {
          case Some(x) => match(x) {
            case b'{' =>
              appendOrigin()
              for(b in itr) {
                match(b) {
                  case b'}' =>
                    appendPlain()
                    break
                  case _ where b >= b'0' && b <= b'9' => builder.append(b)
                  case _ => throw TextTemplateException("template is illegal: ${template}")
                }
              }
            case _ =>
              builder.append(b)
              builder.append(x)
          }
          case _ => builder.append(b)
        }
        case _ => builder.append(b)
      }
    }
    appendOrigin()
    tpl
  }
  public func format<T>(data: Array<T>): String where T <: ToString {
    let builder = StringBuilder()
    for(p in parts){
      builder.append(p.format<T>(data))
    }
    builder.toString()
  }
}
public class TextTemplateException <: Exception{
  public init(message: String){
    super(message)
  }
}
main(){
  let tpl = TextTemplate.compile("#{0}爱#{1}天安门，#{2}上#{3}升")
  println(tpl.format<String>("我", "北京", "天安门", "太阳"))
}
