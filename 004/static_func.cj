struct App {
  static var CONF_PATH: String = ""
  static func setPath(path: String){
    CONF_PATH = path
  }
}
main(){
    App.setPath('/tmp')
    println(App.CONF_PATH)
}