import std.sync.Timer
import std.time.DateTime
import std.math.MathExtension
public class TickTock {
  private let timer: Timer

  public init(task: (DateTime)->Unit){
    let now = DateTime.now()
    let twoSecondsLater = DateTime.of(
      year: now.year,
      month: now.month,
      dayOfMonth: now.dayOfMonth,
      hour: now.hour,
      minute: now.minute,
      second: now.second
    ) + Duration.second * 2
    timer = Timer.repeat(
      twoSecondsLater - DateTime.now(),//定时器延迟两秒后执行第一次
      Duration.second,//之后每秒执行一次
      {=>task(DateTime.now())}
    )
  }
  public func shutdown(){
    timer.cancel()
  }
}
