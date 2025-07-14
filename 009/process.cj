import std.process.*
//执行cjc process.cj -o process && ./process a b c
main(){
  let p = Process.current
  println(p.command)//输出./process
  println(p.commandLine)//输出 ./process a b c
  p.atExit{println('AT EXIT!!!')}//进程退出时会输出AT EXIT!!!
}

