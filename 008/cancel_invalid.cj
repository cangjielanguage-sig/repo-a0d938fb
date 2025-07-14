main(): Unit {
    let f = spawn {
        while (true) {//本例不会主动结束线程，直到主线程睡眠结束
            println("OK")
        }
    }
    f.cancel()
    sleep(Duration.day)//睡眠一天以后进程才会结束
}