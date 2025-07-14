import std.math.numeric.Decimal
import std.math.RoundingMode
main(){
  println(Decimal(1)/Decimal(3))//0.3333333333333333333333333333333333
  println(Decimal(2)/Decimal(3))//0.6666666666666666666666666666666667
  println(Decimal('3.100001').reScale(0))
  println(Decimal('3.000001').reScale(0))
  println(Decimal('3.4').reScale(0))
  println(Decimal('3.6').reScale(0))
  println(Decimal('3.5').reScale(0))
  println(Decimal('4.5').reScale(0))
  println(Decimal('4.500001').reScale(0))
}

