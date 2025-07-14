import std.fs.{File, OpenMode, Path}
import std.io.{StringReader, StringWriter, InputStream, OutputStream}
import std.collection.concurrent.ConcurrentHashMap

public class Properties <: Iterable<(String, String)> {
    private let properties = ConcurrentHashMap<String, String>()
    public init(){}
    public static func new(path: String){
        new(Path(path))
    }
    public static func new(path: Path){
        new(File(path, Read))
    }
    public static func new(input: InputStream){
        new(StringReader(input))
    }
    public static func new<T>(reader: StringReader<T>): Properties where T <: InputStream{
        let instance = Properties()
        for(line in reader.lines()){
            let entry = line.split('=')
            let(key, value) = (entry[0].trimAscii(), entry[1].trimAscii())
            instance.properties[key] = value
        }
        instance
    }
    public func get(key: String): ?String{
        properties.get(key)
    }
    public operator func[](key: String): String{
        properties[key]
    }
    public func put(key: String, value: String): ?String{
        properties.put(key, value)
    }
    public operator func [](key: String, value!: String){
        properties[key] = value
    }
    public func iterator(): Iterator<(String, String)>{
        properties.iterator()
    }
    //将键值对写出到参数指定的流
    public func store<T>(writer: StringWriter<T>): Unit where T <: OutputStream {
        try{
            for((k, v) in properties){
                writer.writeln('${k}=${v}')
            }
        }finally{
            writer.flush()
        }
    }
    public func store(output: OutputStream){
        store(StringWriter(output))
    }
    public func store(path: Path){
        store(File(path, Write))
    }
    public func store(path: String){
        store(Path(path))
    }
}
main(){
    let props = Properties()
    props['a'] = '1'
    println(props['a'])
    props.store('./cfg.properties ')
}
