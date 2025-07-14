import std.runtime.*
public class LinkedNode {
    public var value = None<Int64>
    public var next = None<LinkedNode>
    ~init() { //一些垃圾回收前的收尾工作的代码。
        println(value)
        value = None<Int64>
        next = None<LinkedNode>
    }
}
main(){
    var head = Some(LinkedNode())
    var node = head
    node?.value = 0
    for(i in 1 ..= 10){
        node?.next = LinkedNode()
        node?.next?.value = i
        node = node.getOrThrow().next
    }
    head = None
    GC(heavy: true)//主动执行垃圾回收，只有这样才能确定确实在回收时执行了终结器
    //一般不必主动执行垃圾回收
}