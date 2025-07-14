import std.collection.HashMap
public interface ValueContainsMap<K, V> where K <: Equatable<K> {
    func values(): Collection<V>
    func containsValue(predicate: (V) -> Bool): Bool {
        for(v in this.values() where predicate(v)){
            return true
        }
        return false
    }
}
public interface ValueEqualMap<K, V> where K <: Equatable<K>, V <: Equal<V> {
    func containsValue(predicate: (V) -> Bool): Bool
    func containsValue(value: V): Bool {
        containsValue{v => v == value}
    }
}
extend<K, V> HashMap<K, V> <: ValueEqualMap<K, V> where K <: Hashable & Equatable<K>, V <: Equal<V> {}
extend<K, V> HashMap<K, V> <: ValueContainsMap<K, V> where K <: Hashable & Equatable<K> {}
main(){
    let map = HashMap<Int64, Int64>([(1, 1),(2, 2),(3, 3)])
    println(map.containsValue(3))
}