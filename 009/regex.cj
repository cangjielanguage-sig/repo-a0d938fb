import std.regex.*

main() {
    println(Regex('^[a-z[^ace]]+$').matcher('abcdefg').getString())
    //创建一个匹配只有小写字母长度至少是1的正则表达式
    var reg = Regex('^[a-z]+$')
    //创建一个匹配字母忽略大小写长度至少是1的正则表达式
    reg = Regex('^[a-z]+$', RegexOption().ignoreCase())
    reg = Regex('[a-z]+', RegexOption().ignoreCase())
    //如果字符串匹配正则表达式会在控制台打印true
    println(reg.matcher('abcdefg1234').find().isSome())//只要有匹配的子串就会打印true
    println(reg.matches('abcdefg1234').isSome())//必须整个字符串匹配才会打印true
    reg = Regex(',')
    let arr: Array<String> = reg.matcher('1,2,3,4').split()//切割字符串，用正则表达式作为切割标记
    println(arr)//[1, 2, 3, 4]
    println(reg.matcher('1,2,3,4').replaceAll('|'))//1|2|3|4
    let matcher = reg.matcher('1,2,3,4')
    var replaced = reg.matcher('1,2,3,4').replace('|')//从当前偏移位置起替换第一个匹配到的子串，并把偏移位向后移到下一个匹配子串
    println(replaced)//1|2,3,4
    replaced = reg.matcher(replaced).replace('|')
    println(replaced)//1|2|3,4
    replaced = reg.matcher(replaced).replace('|')
    println(replaced)//1|2|3|4

    reg = Regex(#'a(\d+([A-Z]+))b'#)
    for(md in reg.matcher('a1234ABCDbxzcva329ZXCWb').findAll() ?? []){//findAll()返回全部匹配的子串
      println('${md.matchStr()}-${md.matchStr(0)}-${md.matchStr(1)}-${md.matchStr(2)}')
      //a1234ABCDb-a1234ABCDb-1234ABCD-ABCD
      //a329ZXCWb-a329ZXCWb-329ZXCW-ZXCW
    }//matchStr()就是matchStr(0)，matchStr(group: Int64)返回的是匹配的子串内符合正则表达式的括号包含的子模式。
    //group实参是0时是匹配的整个子串，1是第一对圆括号包含的子模式匹配的子串，2是第二对圆括号包含的子模式匹配的子串，依此类推。
    let m = Regex('a+').matcher('abaabaaa')
    println(m.find(3)?.matchStr())//返回Some(a)
    println(Regex('a+').matcher('aba+abacada').setRegion(1, 5).split())//[, b, +, b, c, d, ]

    let rule = ##"^(\w+)\s(\d+)*$"##
    let pattern: String = """
Joe 164
Sam 208
Allison 211
Gwen 171
John 
"""

    let r1 = Regex(rule, RegexOption().multiLine())//多行模式下会逐行匹配pattern，单行模式什么也匹配不到
    let matcharr = r1.matcher(pattern).findAll() ?? []
    for (md in matcharr) {
        println("${md.matchStr()} ${md.groupNumber()}")
    }
}


