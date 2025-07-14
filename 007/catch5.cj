func makeTrap(character: Character) {
    (character as Hunber).getOrThrow().makeTrap()
}
main() {
    let team = MinerTeam()
        + Miner.grumpy
        + Miner.bashful
        + Miner.sleepy
        + Miner.sneezy
        + Miner.happy
        + Miner.doc
        + Miner.dopey
    for (i in 0..=7) {
        try {
            makeTrap(team[i])
        } catch (_: NoneValueException) {
            println("an exception occured.")
        } catch (e: IndexOutOfBoundsException) {
            e.printStackTrace()
        }
    }
}
