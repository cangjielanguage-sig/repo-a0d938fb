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

@Annotation[target: [Parameter]]
public class PathVariable {
    public const PathVariable(
        private let name!: String = ''//路径参数名，即被RequestMapping的注解实现的path属性字符串内用{}包含的部分，默认是函数参数名
    ) {}
    public func getString(paramName: String, path: String, pattern: PathPattern): String {
        let name = if (name.isEmpty()) {
            paramName
        } else {
            name
        }
        pattern.extractVariableInPath(path, name).getOrThrow{HttpMappingException('path variable ${name} is not found}.')}
    }
    public func get<T>(paramName: String, path: String, pattern: PathPattern): T where T <: Parsable<T> {
        match (getString(paramName, path, pattern)) {
            case x: T => x
            case x => T.tryParse(x).getOrThrow {HttpMappingException(
                    'path variable ${name} cannot be parsed to ${TypeInfo.of<T>()}')}
        }
    }
    public func get(paramName: String, path: String, pattern: PathPattern, typeInfo: TypeInfo): Any{
        if(typeInfo == TypeInfo.of<String>()){
            getString(paramName, path, pattern)
        }else if(typeInfo == INT64_TYPE){
            get<Int64>(paramName, path, pattern)
        }else if(typeInfo == FLOAT64_TYPE){
            get<Float64>(paramName, path, pattern)
        }else if(typeInfo == BOOL_TYPE){
            get<Bool>(paramName, path, pattern)
        }else{
            throw HttpMappingException('type of controller function param ${paramName} does not support yet.')
        }
    }
}
