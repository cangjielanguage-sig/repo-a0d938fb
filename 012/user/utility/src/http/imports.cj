/*
    Copyright (c) [2022] [WuJingrun（吴京润）]
    utility is licensed under Mulan PSL v2.
    You can use this software according to the terms and conditions of the Mulan PSL v2.
    You may obtain a copy of Mulan PSL v2 at:
            http://license.coscl.org.cn/MulanPSL2
    THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
    See the Mulan PSL v2 for more details.
*/
package utility.http

internal import std.argopt.ArgOpt
internal import std.collection.{ArrayList, Map, HashMap, HashSet}
internal import std.collection.concurrent.ConcurrentHashMap
internal import std.convert.*
internal import std.io.InputStream
internal import std.process.Process
internal import std.reflect.*
internal import std.regex.{Regex, Matcher}
internal import std.sync.{ReentrantMutex, AtomicInt64, AtomicBool}
internal import std.time.DateTime
internal import encoding.url.Form
internal import net.http.*
internal import utility.collection.*
internal import utility.exception.UnreachableException
internal import utility.http.exception.*

internal let INT64_TYPE = TypeInfo.of<Int64>()
internal let FLOAT64_TYPE = TypeInfo.of<Float64>()
internal let BOOL_TYPE = TypeInfo.of<Bool>()