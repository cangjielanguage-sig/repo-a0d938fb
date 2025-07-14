import crypto.crypto.*

let (key, iv) = {=>
  let random = SecureRandom()
  (random.nextBytes(16), random.nextBytes(16))
}()//key和iv的长度必须是16
main() {
    var plains = "hello cangjie!"
    var sm4 = SM4(OperationMode.CBC, key, iv: iv)
    var enRe = sm4.encrypt(plains.toArray())
    var dd = sm4.decrypt(enRe)
    println(String.fromUtf8(dd))
}



