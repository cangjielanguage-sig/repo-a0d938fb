public struct LinkedNode { // ERROR: 'LinkedNode' recursively references itself
    public var value = None<Any>
    public var next: LinkedNode
}

public struct HeadNode { // Error: 'HeadNode' and 'TailNode' mutually recursive
    public var tail: TailNode
}

public struct TailNode { // Error: 'HeadNode' and 'TailNode' mutually recursive
    public var head: HeadNode
}
