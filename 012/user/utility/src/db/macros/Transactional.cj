/*
    Copyright (c) [2022] [WuJingrun（吴京润）]
    utility is licensed under Mulan PSL v2.
    You can use this software according to the terms and conditions of the Mulan PSL v2.
    You may obtain a copy of Mulan PSL v2 at:
            http://license.coscl.org.cn/MulanPSL2
    THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
    See the Mulan PSL v2 for more details.
*/
macro package utility.db.macros

import std.ast.*
import std.collection.ArrayList
import std.reflect.TypeInfo

//用于标注Service函数，被标注的函数所在类型必须实现了utility.db.RootService
public macro Transactional(input: Tokens): Tokens {
    match(parseDecl(input)){
        case x: FuncDecl => //本宏只接收函数声明
            let expr/*尾闭包表达式*/ = TrailingClosureExpr(quote(
                executor.execute(true)$(x.block)
            ))//把函数体的Block作为execute的尾闭包
            x.block.nodes.clear()//清空原函数体
            x.block.nodes.append(expr)//把尾闭包表达式作为新的Service函数体
            let tokens = quote($x)
            return tokens
        case x => diagReport(ERROR, input, 'Transactional accept func decl only, but ${x.identifier.value} is ${TypeInfo.of(x)}', '')
    }
    quote()
}