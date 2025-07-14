import std.sync.AtomicInt64
let a = AtomicInt64(1)
@OverflowWrapping
func add(i: Int64) {
    a.fetchAdd(i)
}
main(): Unit {
    func newThread() {
        spawn {
            for (i in 1..=99999999) {
                add(i)
            }
            println("END")
            a.load()
        }
    }
    let f1 = newThread()
    let f2 = newThread()
    let f3 = newThread()
    let v1 = f1.get()
    let v2 = f2.get()
    let v3 = f3.get()
    println(v1)
    println(v2)
    println(v3)
}