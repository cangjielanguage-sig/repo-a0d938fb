package doc
@Annotation[target:[
    Init, MemberFunction, 
    MemberProperty, MemberVariable, 
    Parameter, Type]]
@Document[note:'标注自身，这是一个用于文档说明的注解']
public class Document <: ToString{
    @Document[note:'note是被注解的语法元素相关说明']
    public const Document(public let note!: String = ''){}
    public func toString(){
        note
    }
}
