foreign func strlen(s: CString): UIntNative
main(){
    unsafe{
        let s = LibC.mallocCString('hello world')
        println(strlen(s))
        LibC.free(s)
    }
}