import std.process.*
import std.io.{StringReader, StringWriter, InputStream}
main(args: Array<String>){
    let current = Process.current
    println('${current.pid} ${current.commandLine}')
    if(!args.isEmpty() && args[0] == 'sub'){
        println('main pid: ${current.pid}')
        let command = current.command
        let sub = Process.start(command, stdIn: Pipe, stdOut: Pipe)
        spawn{
            for(line in StringReader(sub.stdOut).lines()){
                println('${line}; main pid: ${current.pid}')
                if(line == 'exit'){
                    return
                }
            }    
        }
        let subIn = sub.stdIn
        for(line in StringReader(current.stdIn).lines()){
            subIn.write('${line}\r\n'.toArray())
            subIn.flush()
        }
    }else{//sub process
        println('sub pid: ${current.pid}')
        for(line in StringReader(current.stdIn).lines()){
            println('${line} sub: ${current.pid}'.toAsciiUpper())
            if(line == 'exit'){
                return
            }
        }
    }
}


