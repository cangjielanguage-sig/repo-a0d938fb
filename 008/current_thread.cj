main(): Unit {
    spawn {
        println(Thread.currentThread.id) //输出当前线程ID
        println(Thread.currentThread.name) //输出当前线程名
    }
}
