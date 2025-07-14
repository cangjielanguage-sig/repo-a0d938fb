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
public class RequestParam {
    public const RequestParam(
        private let name!: String = ''
    ) {}
    public func getString(paramName: String, form: Form): String {
        let name = if (name.isEmpty()) {
            paramName
        } else {
            name
        }
        form.get(name).getOrThrow{HttpMappingException("form '${name}' is not found}.")}
    }
    public func get<T>(paramName: String, form: Form): T where T <: Parsable<T> {
        match (getString(paramName, form)) {
            case x: T => x
            case x => T.tryParse(x).getOrThrow {
                HttpMappingException('form ${name} cannot be parsed to $(TypeInfo.of<T>())')
            }
        }
    }
    public func get(paramName: String, form: Form, typeInfo: TypeInfo): Any{
        if(typeInfo == TypeInfo.of<String>()){
            getString(paramName, form)
        }else if(typeInfo == INT64_TYPE){
            get<Int64>(paramName, form)
        }else if(typeInfo == FLOAT64_TYPE){
            get<Float64>(paramName, form)
        }else if(typeInfo == BOOL_TYPE){
            get<Bool>(paramName, form)
        }else{
            throw HttpMappingException('type of controller function param ${paramName} does not support yet.')
        }
    }
}
