/*
    Copyright (c) [2022] [WuJingrun（吴京润）]
    utility is licensed under Mulan PSL v2.
    You can use this software according to the terms and conditions of the Mulan PSL v2.
    You may obtain a copy of Mulan PSL v2 at:
            http://license.coscl.org.cn/MulanPSL2
    THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
    See the Mulan PSL v2 for more details.
*/
package utility.cache

import std.collection.concurrent.ConcurrentHashMap
import std.time.MonoTime
import std.sync.{Timer, CatchupStyle }

public class SimpleCache<T> {
    private let store = ConcurrentHashMap<String, (T, MonoTime)>()
    private var ticker: Timer = Timer.once(Duration.Zero){}
    public init(timeout!: Duration) {
        ticker = Timer.repeat(Duration.Zero, Duration.second,
            {
            => for ((k, (_, t)) in store where MonoTime.now() - t >= timeout) {
                store.remove(k)
            }
        }, style: Skip)
    }
    public func put(key: String, value: T): ?T {
        store.put(key, (value, MonoTime.now()))?[0]
    }
    public func remove(key: String): ?T {
        store.remove(key)?[0]
    }
    public func get(key: String): ?T {
        store.get(key)?[0]
    }
}
