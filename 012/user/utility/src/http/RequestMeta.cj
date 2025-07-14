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

public class RequestMeta <: HttpRequestHandler {
    private let consumes = HashSet<String>()
    private let produces = HashSet<String>()
    private let headOnly = ThreadLocal<Bool>()
    private var pathPattern = None<PathPattern>

    public RequestMeta(
        consumes!: Array<String> = [],
        produces!: Array<String> = [],
        public let ignoreAuth!: Bool = false,
        public let ignorePrivilege!: Bool = false,
        public let method!: RequestMethod,
        public let path!: String = "",
        private let handler!: (HttpContext, Bool, PathPattern) -> Unit){
            addConsumes(consumes)
            addProduces(produces)
    }
    func acceptable(accept: String){
        accept == '' || accept == '*/*' || produces.contains(accept) || {=>
            let parts = accept.split('/')
            for(p in produces){
                let pp = p.split('/')
                if((parts[0] == '*' || parts[0] == pp[0]) && 
                   (parts[1] == '*' || parts[1].split(' ')[0].trimAscii() == pp[1].split(' ')[0].trimAscii())){
                    return true
                }
            }
            false
        }()
    }
    func supportedMediaType(mediaType: String) {
        consumes.contains(mediaType) || 
        (consumes.isEmpty() && (mediaType.isEmpty() || mediaType == 'application/x-www-form-urlencoded')) ||
        (mediaType.isEmpty() && consumes.contains('application/x-www-form-urlencoded'))
    }
    func setPathPattern(pattern: PathPattern){
        this.pathPattern = pattern
    }
    private func addMediaTypes(set: HashSet<String>, mediaTypes: Array<String>){
        for(c in mediaTypes){
            set.put(c.trimAscii())
        }
    }
    public func addConsumes(mediaTypes: Array<String>): Unit {
        if(mediaTypes.isEmpty()){
            addMediaTypes(consumes, 'application/x-www-form-urlencoded')
        }else{
            addMediaTypes(consumes, mediaTypes)
        }
    }
    public func addProduces(mediaTypes: Array<String>): Unit {
        addMediaTypes(produces, mediaTypes)
    }
    func setHeadOnly(){
        headOnly.set(true)
    }
    public func handle(ctx: HttpContext): Unit {
        try{
            handler(ctx, headOnly.get() ?? false, pathPattern.getOrThrow())
        } finally {
            headOnly.set(None)
        }
    }
}
