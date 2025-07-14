main() {
    let team = MinerTeam()
        + Miner.grumpy
        + Miner.bashful
        + Miner.sleepy
        + Miner.sneezy
        + Miner.happy
        + Miner.doc
        + Miner.dopey
    //这个函数只是为了说明try-catch表达式的类型，
    //编译器会把函数返回类型推断为Character
    func checkCivilian(character: Character) {
        try {
            match (character.identity) {
                case x: Civilian => x
                case _ => throw Exception("I am ${character}")
            }
        } catch (e: Exception) {
            println(e.message)
            team[0]
        }
    }
    let character = checkCivilian(Princess.snow)
    println("I am ${character}")
}