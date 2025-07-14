import std.fs.*

import std.fs.*
import std.posix.getcwd
main(){
 println(canonicalize('../010') == Path(getcwd()))
 println(canonicalize('./') == Path(getcwd()))
}
