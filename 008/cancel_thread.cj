main(): Unit {
  spawn{
    while(!Thread.currentThread.hasPendingCancellation){
      println("OK")
    }
    println("END")
}.cancel()
}
