main(){
  let x = 1
  let opt = Some(1)
  if (x > 0 && let Some(x) <- opt) {
    println(x)
  }
}
