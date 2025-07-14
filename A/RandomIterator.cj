import std.random.Random
public class RandomIterator <: BaseIterator<Int64> {
    private let random = Random()
    public func next(): ?Int64 {
        random.nextInt64()
    }
}
main() {
    for (n in RandomIterator()) {
        println(n) //循环会一直运行下去，每次输出一行Some包含的Int64。
    }
}