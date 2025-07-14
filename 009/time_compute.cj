import std.time.*
main(){
    let date = DateTime.now()
    println(date)
    println(date + Duration.day * 7)//增加七天那么长的时间，并不是在日期时间单位上增加七天
    println(date.addWeeks(1))//日期增加一星期
    //下面三行能更直观地表现这个差异
    println(date.addMonths(1))
    println(DateTime.of(year:2024,month:11,dayOfMonth:1).addMonths(1))
    println(DateTime.of(year:2024,month:2,dayOfMonth:1).addMonths(1))
    println(DateTime.of(year:2024,month:3,dayOfMonth:30).addMonths(-1))
    println(DateTime.of(year:2024,month:3,dayOfMonth:31).addMonths(-1))
    println(DateTime.of(year:2024,month:4,dayOfMonth:30).addMonths(-1))
    println(DateTime.of(year:2024,month:4,dayOfMonth:30).addMonths(1))
}