import std.reflect.*
main(){
  let ti = TypeInfo.of<TypeInfo>()
  println(ti)
  for(mi in ti.modifiers){
    print('${mi} ')
  }
}


