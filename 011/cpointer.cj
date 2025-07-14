@C//@C标注的类型不能实现接口
public struct Point3D /*<: ToString*/ {
    public Point3D(
        public var x: Float64,
        public var y: Float64,
        public var z: Float64
    ) {}
    public func toString(): String{
        'x:${x}, y:${y}, z:${z}'
    }
}
main(){
    unsafe{
        let pps = CPointer<Point3D>()
        unsafe{
            let up: CPointer<Unit> = LibC.malloc(count: 24 * 3)
            let pp = CPointer<Point3D>(up)
            var p = pp
            for(i in 0 .. 3){
                p.write(Point3D(Float64(i), Float64(i), Float64(i)))
                p += 1//CPointer重载了 + -，没有重载++ --
            }
            p = pp
            for(i in 0 .. 3){
                println((p + i).read().toString())
            }
            LibC.free(up)
        }
    }
}
