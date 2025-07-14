/*
    Copyright (c) [2022] [WuJingrun（吴京润）]
    utility is licensed under Mulan PSL v2.
    You can use this software according to the terms and conditions of the Mulan PSL v2.
    You may obtain a copy of Mulan PSL v2 at:
            http://license.coscl.org.cn/MulanPSL2
    THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
    See the Mulan PSL v2 for more details.
 */
macro package utility.http.macros

import std.ast.*

public macro Controller(input: Tokens): Tokens {
    let decl = parseDecl(input)
    match (decl) {
        case d: ClassDecl => quote(
                $input
                let _ = HttpServerLauncher.register<$(d.identifier)>()
            )//controller作为泛型实参传入register，register函数内用反射实例化controller并得到它的实例成员函数
        case _ =>
            diagReport(ERROR, input, 'macro utility.http.Controller can only modify a class decl', '')
            input
    }
}
