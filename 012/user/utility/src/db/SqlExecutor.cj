/*
    Copyright (c) [2022] [WuJingrun（吴京润）]
    utility is licensed under Mulan PSL v2.
    You can use this software according to the terms and conditions of the Mulan PSL v2.
    You may obtain a copy of Mulan PSL v2 at:
            http://license.coscl.org.cn/MulanPSL2
    THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT, MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
    See the Mulan PSL v2 for more details.
 */
package utility.db

import std.collection.ArrayList
import std.database.sql.*
import std.io.InputStream
import std.math.numeric.Decimal
import std.process.Process
import std.reflect.TypeInfo
import std.regex.Regex
import std.time.DateTime
import utility.db.exception.DBException

public class SqlExecutor <: Resource & RootDAO {
    private static var datasource_: Datasource = NoneDatasource.instance
    public mut static prop datasource: Datasource {//从外部接收Datasource实例
        get() {
            datasource_
        }
        set(value) {
            if (datasource_ is NoneDatasource) {
                datasource_ = value
                Process.current.atExit{
                    value.close()
                }
            } else {
                throw DBException('datasource has be specified for utility.db.SqlExecutor')
            }
        }
    }
    private static let blankRegex = Regex(#'\s{2, }'#)//用于删除sql串内多余的空白符
    private static let current = ThreadLocal<SqlExecutor>()//确保当前事务内多次获取的SqlExecutor实例是同一个

    private var sql_ = String.empty//sql串
    private let args = ArrayList<SqlDbType>()//sql参数
    private var _connection_: Connection = newConnection()//获取连接
    private var tx = None<Transaction>//事务实例

    private init() {}
    //sql
    private mut prop sql: String {
        get() {
            sql_
        }
        set(value) {
            sql_ = blankRegex.matcher(value).replaceAll(' ')
        }
    }
    //获取SqlExecutor
    public static func getInstance(): SqlExecutor {
        let exe = if (let Some(x) <- current/*: ThreadLocal<SqlExecutor>*/.get()) {
            x
        } else {
            let e = SqlExecutor()
            current.set(e)
            e
        }
        if (!(exe._connection_ is NoneConnection)) {//检查连接状态
            match (exe._connection_.state) {
                case Closed => exe._connection_ = NoneConnection.instance
                case Broken =>
                    try {
                        exe._connection_.close()
                    } catch (_) {}
                    exe._connection_ = NoneConnection.instance
                case _ => ()
            }
        }
        exe
    }
    //返回自身
    public prop executor: SqlExecutor {
        get() {
            this
        }
    }
    //创建数据库连接
    private static func newConnection(): Connection {
        datasource_.connect()
    }
    public func isClosed(): Bool {
        _connection_.isClosed()
    }
    public func close(): Unit {
        if (let None <- this.tx) {
            current.set(None)
            _connection_.close()
            _connection_ = NoneConnection.instance
        }
    }
    //创建事务
    private func createTransaction(): Transaction {
        let tx = connection.createTransaction()
        this.tx = tx
        tx
    }
    //创建并启动事务
    public func newTxAndBegin(): SqlExecutor {
        createTransaction().begin()
        this
    }
    //提交
    public func commit() {
        finishTransaction {tx => tx.commit()}
    }
    //回滚
    public func rollback() {
        finishTransaction {tx => tx.rollback()}
    }
    private func finishTransaction(callback: (Transaction) -> Unit) {
        try {
            if (let Some(tx) <- this.tx) {
                callback(tx)
            }
        } finally {
            if (!isClosed()) {
                close()
            }
        }
    }
    //获取当前实例维持的数据库连接
    private prop connection: Connection {
        get() {
            while (!(this._connection_ is NoneConnection)) {//当前连接不是NoneConnection才进入循环
            //NoneConnection是本包的Connection实现，这个实例不做任何事
                match (this._connection_.state) {
                    case Connecting => //一直循环直到不再是Connecting
                        continue
                    case Connected => //状态是已连接立即返回这个连接
                        return this._connection_
                    case Closed => //连接已关闭，抛出异常
                        throw DBException('connection is closed')
                    case Broken => //连接断开，关闭连接并抛出异常
                        try {
                            this._connection_.close()
                        } catch (_) {}
                        throw DBException('connection is broken')
                }
            }
            this._connection_ = newConnection()
            this.connection
        }
    }
    //创建Statement实例
    private prop statement: Statement {
        get() {
            connection.prepareStatement(sql)
        }
    }
    //执行update或delete，返回受影响的行数，通常是DAO调用，不启动事务
    private prop updateOrDelete: Int64 {
        get() {
            execute<Int64> {r: UpdateResult => r.rowCount}
        }
    }
    //仅调用updateOrDelete，通常是DAO调用，不启动事务
    public prop update: Int64 {
        get() {
            updateOrDelete
        }
    }
    //仅调用updateOrDelete，通常是DAO调用，不启动事务
    public prop delete: Int64 {
        get() {
            updateOrDelete
        }
    }
    //执行insert，通常是DAO调用，不启动事务
    public prop insert: InsertResult {
        get() {
            execute<InsertResult> {r: UpdateResult => InsertResult(r)}
        }
    }
    //执行select，通常是DAO调用，不启动事务
    public prop query: QueryResult {
        get() {
            execute<QueryResult>(false) {statement.query(args.toArray())}
        }
    }
    //将sql填到当前实例
    public func setSql(sql: String): SqlExecutor {
        this.sql = sql
        this
    }
    //将sql参数填到当前实例
    public func setArgs(args: Iterable<Any>): SqlExecutor {
        for (arg in args) {
            setArg(arg)
        }
        this
    }
    //将sql参数填到当前实例
    public func setArgs(args: Array<Any>): SqlExecutor {
        setArgs(args.iterator())
    }
    //将sql参数填到当前实例
    public func setArg(arg: Any): SqlExecutor {
        let sqlArg: SqlDbType = match (arg) {
            case x: Int64 => SqlBigInt(x)
            case x: Int32 => SqlInteger(x)
            case x: Int16 => SqlSmallInt(x)
            case x: Int8 => SqlByte(x)
            case x: Float32 => SqlReal(x)
            case x: Float64 => SqlDouble(x)
            case x: Decimal => SqlDecimal(x)
            case x: String => SqlVarchar(x)
            case x: Bool => SqlBool(x)
            case x: Rune => SqlVarchar(x.toString())
            case x: Duration => SqlInterval(x)
            case x: DateTime => SqlTimestamp(x)
            case x: Array<Byte> => SqlBinary(x)
            case x: InputStream => SqlBlob(x)
            case x: SqlDbType => x

            case x: ?Int64 => SqlNullableBigInt(x)
            case x: ?Int32 => SqlNullableInteger(x)
            case x: ?Int16 => SqlNullableSmallInt(x)
            case x: ?Int8 => SqlNullableByte(x)
            case x: ?Float32 => SqlNullableReal(x)
            case x: ?Float64 => SqlNullableDouble(x)
            case x: ?Decimal => SqlNullableDecimal(x)
            case x: ?String => SqlNullableVarchar(x)
            case x: ?Bool => SqlNullableBool(x)
            case x: ?Rune => SqlNullableVarchar(x.toString())
            case x: ?Duration => SqlNullableInterval(x)
            case x: ?DateTime => SqlNullableTimestamp(x)
            case x: ?Array<Byte> => SqlNullableBinary(x)
            case x: ?InputStream => SqlNullableBlob(x)
            case x => throw DBException('illegal arg type ${TypeInfo.of(x)}')
        }
        this.args.append(sqlArg)
        this
    }
    //执行update delete insert
    private func execute<T>(extract: (UpdateResult) -> T): T {
        execute<T>(false) {//仅执行一条sql，通常是DAO调用
            let result = statement.update(args.toArray())
            extract(result)
        }
    }
    public func execute<T>(tx: Bool, executor: () -> T): T {
        try {
            if (tx) {//要启动事务，通常是Service会执行此分支
                try {
                    newTxAndBegin()//启动事务
                    let r = executor()//执行逻辑
                    commit()//提交
                    r
                } catch (e1: Exception) {
                    try {
                        e1.printStackTrace()
                        rollback()//回滚
                    } catch (e2: Exception) {
                        let e = DBException(e2)
                        e.addSuppressed(e1)
                        throw e
                    }
                    if (e1 is DBException) {
                        throw e1
                    }
                    throw DBException(e1)
                }
            } else {//不启动事务，通常是DAO会执行此分支
                executor()
            }
        } finally {
            args.clear()
            sql = String.empty
        }
    }
}
