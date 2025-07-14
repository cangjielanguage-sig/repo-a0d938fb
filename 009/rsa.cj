import crypto.keys.*
import crypto.digest.*
import std.io.*
import std.crypto.digest.*

main() {
    let rsaPri = RSAPrivateKey(2048)
    let rsaPub = RSAPublicKey(rsaPri)

    let str: String = "hello world, hello cangjie"
    let bas1 = ByteBuffer()
    let bas2 = ByteBuffer()
    let bas3 = ByteBuffer()
    bas1.write(str.toArray())

    //加解密开始
    let encOpt = OAEPOption(SM3(), SM3())
    rsaPub.encrypt(bas1, bas2, padType: OAEP(encOpt))//加密。
    let encOpt2 = OAEPOption(SM3(), SM3())
    rsaPri.decrypt(bas2, bas3, padType: OAEP(encOpt2))//解密

    let buf = Array<Byte>(str.size, repeat:0)
    bas3.read(buf)
    if (str.toArray() == buf){
        println("success")
    } else {
        println("fail")
    }
    //加解密结束
    //签名、验签开始
    let sha = SHA512()
    let md = digest(sha, str)

    let sig = rsaPri.sign(sha, md, padType: PSS(PSSOption(512)))//签名
    if (rsaPub.verify(sha, md, sig, padType: PSS(PSSOption(512)))){//验签
        println("verify successful")
    }
    //签名、验签开始
}

