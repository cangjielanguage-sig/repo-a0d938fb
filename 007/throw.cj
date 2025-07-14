func fn(a: Int64): Int64 {
    if (a != 0) {
        100 / a
    } else {
        throw IllegalArgumentException("wrong arg")
    }
}
main(){
    fn(0)
}