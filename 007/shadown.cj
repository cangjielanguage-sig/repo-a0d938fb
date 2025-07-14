import std.io.{OutputStream, StringWriter}
import std.collection.ArrayList

public open class BaseException <: Exception {
    private var caused_ = None<Exception>
    private var suppressed_ = ArrayList<Exception>()

    public init() {}

    public init(message: String) {
        super(message)
    }
    public init(caused: Exception) {
        caused_ = caused
    }
    public init(message: String, caused: Exception) {
        this(message)
        caused_ = caused
    }

    public func addSuppressed(suppressed: Exception): Unit {
        this.suppressed_.append(suppressed)
    }
    public prop caused: Option<Exception> {
        get() {
            caused_
        }
    }
    public prop suppressed: ArrayList<Exception> {
        get() {
            suppressed_
        }
    }
    public func printStackTrace(writer: OutputStream): Unit {
        printStackTrace(this, writer)
        let causedBy = unsafe { "Caused by: ".rawData() }
        if (let Some(c) <- caused) {
            writer.write(causedBy)
            if (let Some(cp) <- c as BaseException) {
                cp.printStackTrace(writer)
            } else {
                printStackTrace(c, writer)
            }
        }
        if (!suppressed.isEmpty()) {
            writer.write("Suppressed: \n".toArray())
        }
        for (s in suppressed) {
            if (let Some(se) <- s as BaseException) {
                se.printStackTrace(writer)
            } else {
                printStackTrace(s, writer)
            }
        }
    }
    private func printStackTrace(
        exception: Exception,
        output: OutputStream
    ): Unit {
        let writer = StringWriter(output)
        writer.write("An exception has occured: ")
        writer.write(exception.toString())
        writer.write('\n')
        let stacks = exception.getStackTrace()
        var i = 0
        let size = stacks.size
        while (i < size) {
            let stack = stacks[i]
            writer.write("         at ")
            writer.write(stack.declaringClass)
            writer.write(".")
            writer.write(stack.methodName)
            writer.write("(")
            writer.write(stack.fileName)
            writer.write(": ")
            writer.write(stack.lineNumber)
            writer.write(")\n")
            i++
        }
        writer.flush()
    }
}