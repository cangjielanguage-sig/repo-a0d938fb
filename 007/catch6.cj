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
        } catch (e: NoneValueException) {
            e.printStackTrace()
        } catch (_) {
            println("an exception occured.")
        }
    }
}