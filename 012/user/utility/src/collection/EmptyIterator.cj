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

public class EmptyIterator<T> <: Iterator<T> {
    public static let instance = EmptyIterator<T>()
    private init() {}
    public func next(): Option<T> {
        None<T>
    }
}
public class EmptyIterable<T> <: Iterable<T> {
    public static let instance = EmptyIterable<T>()
    private init() {}
    public func iterator(): Iterator<T> {
        EmptyIterator<T>.instance
    }
}