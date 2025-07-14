import std.collection.TreeMap
import std.random.Random
public interface Executor<E, T> {
    prop weight: UInt64
    func execute(arg: E): T
}
public class LoadBalance<E, T> {
    private let strategies = TreeMap<UInt64, Executor<E, T>>()
    public func register<A>(executor: A) where A <: Executor<E, T>{
        strategies.put((strategies.lastEntry()?[0] ?? 0) + executor.weight, executor)
    }
    public func execute(arg: E): T{
        let strategy = strategies.findUpper(Random().nextUInt64(strategies.lastEntry()?[0] ?? 0), inclusive: true)?.value
        if(let Some(s) <- strategy){
            s.execute(arg)
        }else if(let Some(s) <- strategies.firstEntry()?[1]){
            s.execute(arg)
        }else{
            throw Exception("no strategy is registered.")
        }
    }
}