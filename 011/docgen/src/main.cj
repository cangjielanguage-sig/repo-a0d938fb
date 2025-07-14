package docgen
import std.fs.{Path,File, OpenMode, Directory}
import std.io.StringWriter
import std.process.Process
import std.reflect.*
import std.sync.AtomicBool
import doc.Document
public class DocumentException <: Exception{
  public init(message: String){
    super(message)
  }
}
func getDocPath(args: Array<String>){
    if(args.isEmpty()){
        throw DocumentException('the command line argument must not be empty')
    }else if (args.size == 1){
        return Process.current.workingDirectory
    }
    let path = Path(args[1])
    if(FileInfo(path).isDirectory()){
        return path
    }else{
        throw DocumentException('the second command line argument must be a path to store document file.')
    }
}
func getLibPath(args: Array<String>){
    if(args.isEmpty()){
        throw DocumentException('the command line argument must not be empty')
    }else{
        args[0]
    }
}
main(args: Array<String>){
    println('start')
    println('first argument must be a dynamic library file and ignore extesion name')
    let docPath = getDocPath(args)//获取保存文档的目录，默认是当前目录
    let libPath = getLibPath(args)//获取动态链接库文件路径，忽略扩展名
    let module = ModuleInfo.load(libPath)//加载动态链接库
    let objectType = TypeInfo.of<Object>()
    let anyType = TypeInfo.of<Any>()
    for(p in module.packages){//遍历动态链接库内的包
        let qualifiedPackage = p.qualifiedName.replace('.', '/')
        let subPath = docPath.join(qualifiedPackage)
        if(!exists(subPath)){
            Directory.create(subPath, recursive: true)
        }
        for(t in p.typeInfos where t.findAnnotation<Document>().isSome()){
            let typeName = t.name
            //一个类型一个markdown文件
            try(docFile = File(subPath.join('${typeName}.md'), Write)){
                println('docFile: ${docFile.info.path}')
                let docWriter = StringWriter(docFile)
                docWriter.writeln('# package ${qualifiedPackage}')
                match(t){
                  case x: ClassTypeInfo => 
                    //输出类的声明
                    docWriter.write('## public ${if(x.isSealed()){'abstract sealed'}else if(x.isAbstract()){'abstract'}else if(x.isOpen()){'open'}else{''}} class ${typeName}')
                    let superClass = x.superClass
                    var i = 0
                    if(let Some(s) <- superClass){
                        if(s != objectType){
                            docWriter.write(' <: ${s.name}')
                            i++
                        }
                    }
                    for(si in x.superInterfaces where si != anyType){
                        let symbol = if(i == 0){
                            '<:'
                        } else {
                            '&'
                        }
                        docWriter.write(' ${symbol} ${si.name}')
                        i++
                    }
                    docWriter.writeln()
                    if(let Some(d) <- t.findAnnotation<Document>()){
                        docWriter.writeln(d)//找到标注类的@Document
                    }
                    docWriter.writeln()
                    for(v in x.staticVariables){//输出静态成员变量
                        docWriter.writeln('### public static ${if(v.isMutable()){'var'}else{'let'}} ${v.name}: ${v.typeInfo.name}')
                        if(let Some(d) <- v.findAnnotation<Document>()){
                            docWriter.writeln(d)//标注静态成员变量的@Document
                        }
                    }
                    docWriter.writeln()
                    for(v in x.instanceVariables){//输出实例成员变量
                        docWriter.writeln('### public ${if(v.isMutable()){'var'}else{'let'}} ${v.name}: ${v.typeInfo.name}')
                        if(let Some(d) <- v.findAnnotation<Document>()){
                            docWriter.writeln(d)//标注实例成员变量的@Document
                        }
                    }
                    docWriter.writeln()
                    for(c in x.constructors){
                        docWriter.writeln('### 构造函数')//输出构造函数声明
                        if(let Some(d) <- c.findAnnotation<Document>()){
                            docWriter.writeln(d)
                        }
                        let plist = c.parameters
                        if(!plist.isEmpty()){
                            docWriter.writeln('#### 构造函数参数：')
                        }
                        for(p in plist){//输出构造函数参数的@Document
                            docWriter.writeln('##### ${p.name}: ${p.typeInfo.name}')
                            if(let Some(d) <- p.findAnnotation<Document>()){
                                docWriter.writeln(d)
                            }
                        }
                    }
                  case x: StructTypeInfo =>
                    docWriter.writeln('## public struct ${typeName}')
                    if(let Some(d) <- t.findAnnotation<Document>()){
                        docWriter.writeln(d)
                    }
                    var i = 0
                    for(si in x.superInterfaces){
                        let symbol = if(i == 0){
                            '<:'
                        } else {
                            '&'
                        }
                        docWriter.write(' ${symbol} ${si.name}')
                        i++
                    }
                    docWriter.writeln()
                    if(let Some(d) <- t.findAnnotation<Document>()){
                        docWriter.writeln(d)
                    }
                    docWriter.writeln()
                    for(v in x.staticVariables){
                        docWriter.writeln('### public static ${if(v.isMutable()){'var'}else{'let'}} ${v.name}: ${v.typeInfo.name}')
                        if(let Some(d) <- v.findAnnotation<Document>()){
                            docWriter.writeln(d)
                        }
                    }
                    docWriter.writeln()
                    for(v in x.instanceVariables){
                        docWriter.writeln('### public ${if(v.isMutable()){'var'}else{'let'}} ${v.name}: ${v.typeInfo.name}')
                        if(let Some(d) <- v.findAnnotation<Document>()){
                            docWriter.writeln(d)
                        }
                    }
                    docWriter.writeln()
                    for(c in x.constructors){
                        docWriter.writeln('### 构造函数')
                        if(let Some(d) <- c.findAnnotation<Document>()){
                            docWriter.writeln(d)
                        }
                        let plist = c.parameters
                        if(!plist.isEmpty()){
                            docWriter.writeln('#### 构造函数参数：')
                        }
                        for(p in plist){
                            docWriter.writeln('##### ${p.name}: ${p.typeInfo.name}')
                            if(let Some(d) <- p.findAnnotation<Document>()){
                                docWriter.writeln(d)
                            }
                        }
                    }
                  case x: InterfaceTypeInfo =>
                    docWriter.writeln('## public ${if(x.isSealed()){'sealed'}else{''}} interface ${typeName}')
                    if(let Some(d) <- t.findAnnotation<Document>()){
                        docWriter.writeln(d)
                    }
                  case _ => ()
                }
                docWriter.writeln()
                for(p in t.staticProperties){
                    docWriter.writeln('### public static ${if(p.isMutable()){'mut'}else{''}} prop ${p.name}: ${p.typeInfo.name}')
                    if(let Some(d) <- p.findAnnotation<Document>()){
                        docWriter.writeln(d)
                    }
                }
                docWriter.writeln()
                for(p in t.instanceProperties){
                    docWriter.writeln('### public ${if(p.isOpen()){'open'}else{''}} ${if(p.isMutable()){'mut'}else{''}} prop ${p.name}: ${p.typeInfo.name}')
                    if(let Some(d) <- p.findAnnotation<Document>()){
                        docWriter.writeln(d)
                    }
                }
                docWriter.writeln()
                for(f in t.staticFunctions){//输出静态成员函数
                    docWriter.writeln('### public static func ${f.name}')
                    if(let Some(d) <- f.findAnnotation<Document>()){
                        docWriter.writeln(d)
                    }
                    let plist = f.parameters
                    if(!plist.isEmpty()){
                        docWriter.writeln('#### 函数参数：')
                    }
                    for(p in plist){//输出函数参数和标注它的@Document
                        docWriter.writeln('##### ${p.name}: ${p.typeInfo.name}')
                        if(let Some(d) <- p.findAnnotation<Document>()){
                            docWriter.writeln(d)
                        }
                    }
                }
                docWriter.writeln()
                for(f in t.instanceFunctions){//输出实例成员函数
                    docWriter.writeln('### public ${if(f.isOpen()){'open'}else{''}} func ${f.name}')
                    if(let Some(d) <- f.findAnnotation<Document>()){
                        docWriter.writeln(d)
                    }
                    let plist = f.parameters
                    if(!plist.isEmpty()){
                        docWriter.writeln('#### 函数参数：')
                    }
                    for(p in plist){//输出函数参数和标注它的@Document
                        docWriter.writeln('##### ${p.name}: ${p.typeInfo.name}')
                        if(let Some(d) <- p.findAnnotation<Document>()){
                            docWriter.writeln(d)
                        }
                    }
                }
                docWriter.flush()
            }
        }
    }
}
