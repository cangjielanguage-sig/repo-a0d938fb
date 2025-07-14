import crypto.digest.{HashType,HMAC,MD5}
import crypto.crypto.SecureRandom
let key = SecureRandom().nextBytes(8)
main(){
    let data = 'helloworld'.toArray()
    let hmac = HMAC(key, HashType.MD5)//其它签名算法也是一样的做法，只是把这一行的类名换一下
    // let hmac = HMAC(key){MD5()}
    hmac.write(data)
    let sign = hmac.finish()
    //sign就是签名的结果，验签过程就是用原始数据重新计算一遍签名，两次签名比较相等性。
    println(sign)
}