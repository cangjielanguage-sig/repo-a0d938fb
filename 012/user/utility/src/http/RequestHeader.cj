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
public class RequestHeader {
    public const RequestHeader(
        private let name!: String = ''
    ) {}
    public func getString(paramName: String, headers: HttpHeaders): String {
        let name = if (name.isEmpty()) {
            paramName
        } else {
            name
        }
        headers.getFirst(name).getOrThrow{HttpMappingException('request header ${name} is not found}.')}
    }
    public func get<T>(paramName: String, headers: HttpHeaders): T where T <: Parsable<T> {
        match (getString(paramName, headers)) {
            case x: T => x
            case x => T.tryParse(x).getOrThrow {
                HttpMappingException('request header ${name} cannot be parsed to $(TypeInfo.of<T>())')
            }
        }
    }
    public func get(paramName: String, headers: HttpHeaders, typeInfo: TypeInfo): Any{
        if(typeInfo == TypeInfo.of<String>()){
            getString(paramName, headers)
        }else if(typeInfo == INT64_TYPE){
            get<Int64>(paramName, headers)
        }else if(typeInfo == FLOAT64_TYPE){
            get<Float64>(paramName, headers)
        }else if(typeInfo == BOOL_TYPE){
            get<Bool>(paramName, headers)
        }else{
            throw HttpMappingException('type of controller function param ${paramName} does not support yet.')
        }
    }
}
