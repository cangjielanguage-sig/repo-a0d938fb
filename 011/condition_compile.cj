main(){
    @When[os == 'Linux']
    let os = 'Linux'
    @When[os == 'Windows']
    let os = 'Windows'
    @When[os == 'macOS']
    let os = 'macOS'
    @When[os == 'HarmonyOS']
    let os = 'HarmonyOS'
    println(os)
}