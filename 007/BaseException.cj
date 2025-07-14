public open class BaseException <: Exception {
    public BaseException(
        message: String,
        public let caused!: ?Exception = None<Exception>
    ) {
        super(message)
    }
    public init(){
        this("")
    }
}