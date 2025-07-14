import std.collection.ArrayList
public interface Executor<E, T> where E <: Hashable {
    prop weight: Int64
    func execute(arg: E): T
}
public class LoadBalance<E, T> where E <: Hashable{
  private let list = ArrayList<Executor<E, T>>()
  public func add(executor: Executor<E, T>) {
    for(i in 0.. executor.weight){
        list.append(executor)
    }
  }
  public func execute(arg: E): T {
    list[arg.hashCode() % list.size].execute(arg)
  }
}