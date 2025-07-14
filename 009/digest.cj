import crypto.digest.MD5
main(){
    let data = 'helloworld'.toArray()
    let md5 = MD5()
    md5.write(data)
    let sign = md5.finish()
    //sign就是签名的结果，验签过程就是用原始数据重新计算一遍签名，两次签名比较相等性。
    println(sign)
}
