main(){
  let x = 1
  let opt = Some(x)
  if (let Some(a) <- opt && a > 0) {
    println(a)
  }
}
