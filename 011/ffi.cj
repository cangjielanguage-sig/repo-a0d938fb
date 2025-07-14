main(){
    let s = unsafe{LibC.mallocCString('hello world')}
    println(s)
    unsafe{LibC.free(s)}
}