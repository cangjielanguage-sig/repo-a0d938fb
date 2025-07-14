import std.collection.HashMap
extend<K, V> HashMap<K, V> where K <: Hashable & Equatable<K>, V <: Equal<V> {
    func containsValue(value: V): Bool {
        containsValue{v => v == value}
    }
}
extend<K, V> HashMap<K, V> where K <: Hashable & Equatable<K> {
    func containsValue(predicate: (V) -> Bool): Bool {
        for(v in this.values() where predicate(v)){
            return true
        }
        return false
    }
}
main(){
    let map = HashMap<Int64, Int64>([(1, 1),(2, 2),(3, 3)])
    println(map.containsValue(3))
}