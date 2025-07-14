package test_macro
import test_macro.macros.*

@Item[AccountType](
    | PHONE(1)
    | EMAIL(2)
    | QQ(3)
    | WEIXIN(4)

    AccountType(public let value: Int64){}
)