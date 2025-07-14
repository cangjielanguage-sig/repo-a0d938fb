public enum Color {
  | Red
  | Red(UInt8)
  | Green
  | Green(UInt8)
  | Blue
  | Blue(UInt8)
  | Other(UInt8, UInt8, UInt8)
  | Mixed(Color, Color)
  | Mixed(UInt32, UInt32)// 这样是不行的，即使参数类型不一样，但是数量一样，不能重载
}
main(){
    Color(1, 1)//ERROR
}