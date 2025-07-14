import std.reflect.*
main(){
  let ti = TypeInfo.of<TypeInfo>()
  for(pi in ti.instanceProperties){
    print('${i} ')
  }
}

