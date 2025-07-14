import std.time.*

main(){
    println(DateTime.UnixEpoch)//零时区的1970年1月1日零点整
    let now = DateTime.now()
    println(now)//2024-10-02T08:17:37.53261677+08:00
    println('${now.year}-${now.month.toString()[0 .. 3]}-${now.dayOfMonth} ${now.hour}:${now.minute}:${now.second}.${now.nanosecond} ${now.dayOfWeek.toString()[0 .. 3]}')
    //上一行输出形如这样的日期字符串：2024-Oct-2 8:17:37.532616770 Wed
}


