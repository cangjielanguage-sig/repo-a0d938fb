import std.time.*
main(){
    let date = DateTime.of(year: 2024, month: 10, 
                        dayOfMonth:1)
    println(date.toString('yyyy-MM-dd HH:mm:ss.SSS www'))//2024-10-01 00:00:00.000000000 Tue
    println(date)//2024-10-01T00:00:00+08:00
    println(date + Duration.millisecond)//格式化为2024-10-01T00:00:00.001+08:00
}






