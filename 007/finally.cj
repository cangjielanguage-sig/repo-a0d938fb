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
        } catch (_) {
            println("an exception occured.")
        } finally {
            println("Miners can dig to get ore, but they cannot make trap.")
        }
    }
}