import encoding.url.*

main(){
  println(URL.parse('file:///'))
  let url = URL.parse('http://localhost:8080/song/%E6%AD%8C%E5%94%B1%E7%A5%96%E5%9B%BD?singer=%E4%B8%9C%E6%96%B9%E7%BA%A2%E5%90%88%E5%94%B1%E5%9B%A2#playing')
  println(url.scheme)//http
  println('${url.host} ${url.hostName} ${url.port}')// localhost:8080 localhost 8080
  println(url.path)//  /song/歌唱祖
  println(url.rawPath)// /song/%E6%AD%8C%E5%94%B1%E7%A5%96%E5%9B%BD
  println(url.query)// ?singer=东方红歌唱团
  println(url.rawQuery)// ?singer=%E4%B8%9C%E6%96%B9%E7%BA%A2%E5%90%88%E5%94%B1%E5%9B%A2
  println(url.fragment)// #playing
}

