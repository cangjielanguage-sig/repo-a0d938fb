public struct LinkedNode {
    public var value = None<Any>
    public var next = None<LinkedNode>
}

public struct HeadNode {
    public var tail = None<TailNode>
}

public struct TailNode {
    public var head = None<HeadNode>
}
