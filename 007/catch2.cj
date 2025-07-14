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
        //由于七个小矮人是矿工没有制作陷阱的能力，前七次都会抛出NoneValueException，没有第八个人了，第八次会抛出IndexOutOfBoundsException
        try {
            makeTrap(team[i])
        } catch (e: NoneValueException) {
            e.printStackTrace()
        } catch (e: IndexOutOfBoundsException) {
            e.printStackTrace()
        }
    }
}