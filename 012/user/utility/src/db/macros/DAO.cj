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
import std.reflect.TypeInfo

//用于标注DAO接口，被标注的接口必须继承utility.db.RootDAO
public macro DAO(input: Tokens): Tokens {
    match(parseDecl(input)){
        case x: InterfaceDecl => 
            let tokens = quote(
                $x
                extend SqlExecutor <: $(x.identifier) {}
            )
            return tokens
        case x => diagReport(ERROR, input, 'DAO accept interface decl only, but ${x.identifier.value} is ${TypeInfo.of(x)}', '')        
    }
    quote()
}
