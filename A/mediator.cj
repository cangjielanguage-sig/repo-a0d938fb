import std.collection.HashMap
public interface Strategy<N, E, T> where N <: Hashable & Equatable<N> {
    prop name: N
    func execute(arg: E): T
}
public class StrategyMediator<N, E, T> where N <: Hashable & Equatable<N> {
    private let executors = HashMap<N, Strategy<N, E, T>>()
    /**注册具体的策略*/
    public func register<A>(strategy: A) where A <: Strategy<N, E, T> {
        executors.put(strategy.name, strategy)
    }
    public func execute(name: N, arg: E): T {
        executors[name].execute(arg)
    }
}