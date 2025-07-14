main(){
    unsafe{
        let up = LibC.malloc(count: 8)
        let floatp = CPointer<Float64>(up)
        floatp.write(99.999999)
        let intp = CPointer<Int64>(floatp)
        println(intp.read())
        let fp = CPointer<Float64>(intp)
        println(fp.read())
        LibC.free(up)
    }
}