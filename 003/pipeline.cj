main() {
    func double(a: Int) {
        a * 2
    }
    func increment(a: Int) {
        a + 1
    }
    double(increment(double(double(5)))) // 42
    5 |> double |> double |> increment |> double // 42
}
