public class R <: Resource{
    private var closed = false
    public func isClosed(){
        closed
    }
    public func close(){
        if(!closed){
            closed = true
        }
    }
}
main(){
    try(r1 = R(), r2 = R()){
        //do something
    }
}
