main() {
    func double(a: Int) {
        a * 2
    }
    func increment(a: Int) {
        a + 1
    }
    let comp = double ~> double ~> increment ~> double
    comp(5) //42
}
