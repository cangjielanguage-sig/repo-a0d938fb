main(){
    println(Some(1234567890)?.toString()[0 .. 10].hashCode().toString().indexOf("3"))//由于indexOf返回?Int64，最终输出Some(Some(6))
}