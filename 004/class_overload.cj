public class ArrayByteBuffer {
    public ArrayByteBuffer(var buffer: Array<UInt8>) {}
    public func set(index: Int64, value: Byte) {
        buffer[index] = value
    }
    public func set(index: Int64, value: Bool) {
        set(index, if (value) {
            1
        } else {
            0
        })
    }
}
main(){
    let buf = ArrayByteBuffer([0, 0, 0])
    buf.set(0, true)
    println(buf.buffer)//[1, 0, 0]
}