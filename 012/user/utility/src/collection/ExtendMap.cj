/*
    Copyright (c) [2022] [WuJingrun（吴京润）]
    utility is licensed under Mulan PSL v2.
    You can use this software according to the terms and conditions of the Mulan PSL v2.
    You may obtain a copy of Mulan PSL v2 at:
            http://license.coscl.org.cn/MulanPSL2
    THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
    See the Mulan PSL v2 for more details.
*/
package utility.collection

import std.collection.HashMap
import std.collection.concurrent.ConcurrentHashMap 
public interface ExtendMap<K, V> where K <: Equatable<K> {
    func computeIfAbsent(key: K, fn: (K)->V): V 
}
extend<K, V> HashMap<K, V> <: ExtendMap<K, V> where K <: Hashable & Equatable<K> {
    public func computeIfAbsent(key: K, fn: (K)->V): V {
        match(this.get(key)){
            case Some(v) => v
            case _ => 
                let v = fn(key)
                this[key] = v
                v
        }
    }
}
extend<K, V> ConcurrentHashMap<K, V> <: ExtendMap<K, V> where K <: Hashable & Equatable<K> {
    public func computeIfAbsent(key: K, fn: (K)->V): V {
        match(this.get(key)){
            case Some(v) => v
            case _ => 
                let v = fn(key)
                this[key] = v
                v
        }
    }
}