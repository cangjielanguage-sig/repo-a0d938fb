import std.time.*

main(){
    let now = DateTime.now()
    println('${now.year}-${now.month.toString()[0 .. 3]}-${now.dayOfMonth} ${now.hour}:${now.minute}:${now.second}.${now.nanosecond} ${now.dayOfWeek.toString()[0 .. 3]}')
    //上一行输出形如这样的日期字符串：2024-Oct-2 8:17:37.532616770 Wed
}