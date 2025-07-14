import std.sync.{AtomicInt64, MultiConditionMonitor, ConditionID}

class LinkedNodeIterator<T> <: Iterator<T> {
    private let reversed: Bool
    LinkedNodeIterator(private var current: Node<T>) {
        this.current = match (current) {
            case n: HeadNode<T> =>
                reversed = false
                n.next
            case n: TailNode<T> =>
                reversed = true
                n.prev
            case _ => throw Exception('unreachable')
        }
    }

    /**
     * 返回迭代过程中的下一个元素
     * 返回值 Option<E> - 迭代过程中的下一个元素
     */
    public func next(): Option<T> {
        match (current) {
            case n: ValueNode<T> =>
                let val = n.value
                current = if (reversed) {
                    n.prev
                } else {
                    n.next
                }
                val
            case _ => None<T>
        }
    }
}

//这是节点类型的根接口，由于作者不想使用Option，就只能让节点类型实现这样一个接口，在不得不使用空值的时候，使用NoneNode<T>的实例表示空值
public interface Node<T> {
    func insertPrev(value: T): ValueNode<T> {
        throw Exception('unreachable')
    }
    func insertNext(value: T): ValueNode<T> {
        throw Exception('unreachable')
    }
    func remove(): T {
        throw Exception('unreachable')
    }
    func removePrev(): Option<T> {
        throw Exception('unreachable')
    }
    func removeNext(): Option<T> {
        throw Exception('unreachable')
    }
}
//表示空节点的类型
public class NoneNode<T> <: Node<T> {
    static const instance = NoneNode<T>()
    private const init() {}
}
//队列的头节点，它没有前驱节点，只有后继节点，并且不保存数据，在前尾节点的实例互相引用的时候队列为空
public class HeadNode<T> <: Node<T> & Iterable<T> {
    var next: Node<T>
    let tail = TailNode<T>()
    init() {
        this.next = tail
        this.reset(tail)
    }
    public func insertNext(value: T): ValueNode<T> {
        ValueNode<T>(value, this)
    }
    public func removeNext(): Option<T> {
        match (this.next) {
            case n: ValueNode<T> => n.remove()
            case n: TailNode<T> => None<T>
            case _ => throw Exception('unreachable')
        }
    }
    public func reset(tail: TailNode<T>): Unit {
        tail.prev = this
        this.next = tail
    }
    public func iterator(): Iterator<T> {
        LinkedNodeIterator<T>(this)
    }
}
//队列的尾结点，它只有前驱节点没有后继节点，并且不保存数据
public class TailNode<T> <: Node<T> & Iterable<T> {
    TailNode(var prev!: Node<T> = NoneNode<T>.instance) {}
    public func insertPrev(value: T): ValueNode<T> {
        ValueNode<T>(value, this)
    }
    public func removePrev(): Option<T> {
        match (this.prev) {
            case n: ValueNode<T> => n.remove()
            case n: HeadNode<T> => None<T>
            case _ => throw Exception('unreachable')
        }
    }
    public func iterator(): Iterator<T> {
        LinkedNodeIterator<T>(this)
    }
}
//用于保存数据的节点，同时有前驱节点和后继节点
public class ValueNode<T> <: Node<T> {
    ValueNode(var value: T, var prev: Node<T>, var next: Node<T>) {
        match (next) {
            case n: TailNode<T> => n.prev = this
            case n: ValueNode<T> => n.prev = this
            case _: NoneNode<T> => ()
            case _ => throw Exception('unreachable')
        }
        match (prev) {
            case n: HeadNode<T> => n.next = this
            case n: ValueNode<T> => n.next = this
            case _: NoneNode<T> => ()
            case _ => throw Exception('unreachable')
        }
    }
    init(value: T, prev: HeadNode<T>) {
        this(value, prev, prev.next)
    }
    init(value: T, next: TailNode<T>) {
        this(value, next.prev, next)
    }
    public func remove(): T {
        match (this.prev) {
            case n: HeadNode<T> => n.next = this.next
            case n: ValueNode<T> => n.next = this.next
            case _ => throw Exception('unreachable')
        }
        match (this.next) {
            case n: TailNode<T> => n.prev = this.prev
            case n: ValueNode<T> => n.prev = this.prev
            case _ => throw Exception('unreachable')
        }
        this.prev = this
        this.next = this
        this.value
    }
    public func removeNext(): Option<T> {
        match (this.next) {
            case n: ValueNode<T> => n.remove()
            case n: TailNode<T> => None<T>
            case _ => throw Exception('unreachable')
        }
    }
    public func removePrev(): Option<T> {
        match (this.prev) {
            case n: ValueNode<T> => n.remove()
            case n: HeadNode<T> => None<T>
            case _ => throw Exception('unreachable')
        }
    }
    public func turnTo(node: HeadNode<T>): Unit {
        if (this.prev is HeadNode<T>) {
            return
        }
        remove()
        match (node.next) {
            case n: TailNode<T> =>
                n.prev = this
                this.next = n
            case n: ValueNode<T> =>
                n.prev = this
                this.next = n
            case _ => throw Exception('unreachable')
        }
        node.next = this
        this.prev = node
    }
    public func turnTo(node: TailNode<T>): Unit {
        if (this.next is TailNode<T>) {
            return
        }
        remove()
        match (node.prev) {
            case n: HeadNode<T> =>
                n.next = this
                this.prev = n
            case n: ValueNode<T> =>
                n.next = this
                this.prev = n
            case _ => throw Exception('unreachable')
        }
        node.prev = this
        this.next = node
    }
}

public class SyncDeque<T> {
    //队列的同步锁
    private let monitor = MultiConditionMonitor()
    private let notEmpty: ConditionID//队列空时线程用来等待的条件，等待队列非空，非空时用来唤醒使用本条件等待的线程
    private let notFull: ConditionID//队列满时线程用来等待的条件，等待队列不满，不满时用来唤醒使用本条件等待的线程
    private let head_ = HeadNode<T>()//队列头
    private let tail_ = head_.tail//队列尾
    private let size_ = AtomicInt64(0)
    public SyncDeque(private let maxSize_: Int64) {
        synchronized(monitor) {//初始化条件，条件实例必须在同步块内部创建
            //这些条件实例只能由创建它们的锁实例使用
            notEmpty = monitor.newCondition()
            notFull = monitor.newCondition()
        }
    }

    public prop size: Int64 {
        get() {
            size_.load()
        }
    }
    public prop maxSize: Int64 {
        get() {
            maxSize_
        }
    }
    public prop headNode: Node<T> {
        get() {
            head_
        }
    }
    public prop tailNode: Node<T> {
        get() {
            tail_
        }
    }
    //非空时唤醒，本函数只能在成员变量monitor的同步块内调用，被唤醒的线程重新竞争锁实例，竞争失败的线程会阻塞直到成功持有锁
    private func notifyNotFull() {
        monitor.notify(notFull)
    }
    //不满时唤醒，本函数只能在成员变量monitor的同步块内调用，被唤醒的线程重新竞争锁实例，竞争失败的线程会阻塞直到成功持有锁
    private func notifyNotEmpty() {
        monitor.notify(notEmpty)
    }
    //非空时唤醒，本函数只能在成员变量monitor的同步块内调用，被唤醒的线程重新竞争锁实例，竞争失败的线程会阻塞直到成功持有锁
    private func notifyAllNotFull() {
        monitor.notifyAll(notFull)
    }
    //不满时唤醒，本函数只能在成员变量monitor的同步块内调用，被唤醒的线程重新竞争锁实例，竞争失败的线程会阻塞直到成功持有锁
    private func notifyAllNotEmpty() {
        monitor.notifyAll(notEmpty)
    }
    //非空时等待，本函数只能在成员变量monitor的同步块内调用，线程进入等待状态后立即释放锁，其它线程得以竞争同一锁实例
    private func waitNotEmpty() {
        monitor.wait(notEmpty)
    }
    //不满时等待，本函数只能在成员变量monitor的同步块内调用，线程进入等待状态后立即释放锁，其它线程得以竞争同一锁实例
    private func waitNotFull() {
        monitor.wait(notFull)
    }
    //清空队列
    public func clear(): Unit {
        synchronized(monitor) {
            head_.reset(tail_)
            size_.store(0)
            notifyNotFull()//清空后队列不满，唤醒所有等待队列不满的线程
        }
    }
    public func isEmpty(): Bool {
        synchronized(monitor) {
            size == 0
        }
    }
    //队列满时等待不满，本函数只能在成员变量monitor的同步块内调用
    private func waitIfOverSize(): Unit {
        if (size >= maxSize) {
            waitNotFull()
        }
    }
    //队列空时等待非空，本函数只能在成员变量monitor的同步块内调用
    private func waitIfEmpty() {
        if (isEmpty()) {
            waitNotEmpty()
        }
    }
    //将数据推入队列头
    public func push(value: T): SyncDeque<T> {
        synchronized(monitor) {//试图持有锁，如果有其它线程已持有锁则会等待
        //需要额外说明的是绝对不会发生线程既等待非空又等待不满这种状况，而且整个队列只有一个锁，所以不会发生死锁
            waitIfOverSize()//如果队列已满则等待
            head_.insertNext(value)
            size_.fetchAdd(1)
            notifyNotEmpty()//插入数据后唤醒等待队列非空的线程
        }
        this
    }
    public func pushAll(elements: Iterable<T>): SyncDeque<T> {
        for (e in elements) {
            push(e)
        }
        this
    }
    //删除本指定节点的数据，如果参数是头或尾节点返回None
    private func doRemove(node: Node<T>): ?T {
        let v = match (node) {
            case n: HeadNode<T> => None<T>
            case n: TailNode<T> => None<T>
            case n: ValueNode<T> =>
                size_.fetchSub(1)
                n.remove()
            case _ => throw Exception('unreachable')
        }
        notifyNotFull()//已删除了一个节点，肯定是不满的队列唤醒等待队列不满的线程
        v
    }
    public func pop(): Option<T> {
        synchronized(monitor) {
            waitIfEmpty()//如果队列为空没有数据可以弹出，则等待
            doRemove(head_.next)//从队列头删除并返回删除的数据
        }
    }
    public func offer(value: T): SyncDeque<T> {
        synchronized(monitor) {
            waitIfOverSize()
            tail_.insertPrev(value)
            size_.fetchAdd(1)
            notifyNotEmpty()
        }
        this
    }
    public func offerAll(elements: Iterable<T>): SyncDeque<T> {
        for (e in elements) {
            offer(e)
        }
        this
    }
    public func poll(): Option<T> {
        pop()
    }
    public func head(): Option<T> {
        synchronized(monitor) {
            match (head_.next) {
                case n: TailNode<T> => None<T>
                case n: ValueNode<T> => n.value
                case _ => throw Exception('unreachable')
            }
        }
    }
    public func tail(): Option<T> {
        synchronized(monitor) {
            match (tail_.prev) {
                case n: HeadNode<T> => None<T>
                case n: ValueNode<T> => n.value
                case _ => throw Exception('unreachable')
            }
        }
    }
}
