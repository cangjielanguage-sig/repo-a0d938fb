package snow_white

public enum Color {
    | White
    | Black
    | Red
    | Gold
    | Blue
    | Brown
}

public enum Identity {
    | Civilian
    | Princess
    | Prince
    | Queen
    | King
}

public enum Gender {
    | Female
    | Male
}

sealed interface CommonCharacter <: ToString {
    func say(content: String): Unit {
        println(content)
    }
    prop name: String
    func toString(): String {
        name
    }
}

public enum CharacterStatus {
    | Calm
    | Glad
    | Nervous
    | Worry
    | Angry
    | Hungry
    | Sick
    | Poisoning
    | Death
}

abstract sealed class Character <: CommonCharacter {
    public Character(
        //故事里有些角色连个名字都没有，不过我们最好还是把名字保留在Character里，以便把故事讲下去。
        private let firstName_!: String = "",
        private let lastName_!: String = "",
        private let gender_!: Gender,
        private let identity_!: Identity //身份
    ) {}
    public prop firstName: String {
        get() {
            firstName_
        }
    }
    public prop lastName: String {
        get() {
            lastName_
        }
    }
    public prop name: String {
        get() {
            //有些角色没有姓，比如七个小矮人
            if (lastName.isEmpty()) {
                firstName
            } else {
                "${firstName} ${lastName}"
            }
        }
    }
    public prop gender: Gender {
        get() {
            gender_
        }
    }
    public prop identity: Identity {
        get() {
            identity_
        }
    }
    private func doAction(action: String, thing!: String = String.empty): Unit {
        println("${name} is ${action} ${thing}")
    }
    public func eat(): Unit {
        doAction("eating")
    }
    public func drink(): Unit {
        doAction("drinking")
    }
    public func sleep(): Unit {
        doAction("sleeping")
    }
    public func walk(): Unit {
        doAction("walking")
    }
    public func run(): Unit {
        doAction("running")
    }
    public open func dig(): This {
        doAction("digging")
        this
    }
    public func throwing(thing: String): Unit {
        doAction("throwing", thing: thing)
    }
    public func ask(character: CommonCharacter, question: String): Unit {
        println('${name} ask ${character.name}: "${question}"')
    }
    private var status_ = CharacterStatus.Calm
    public prop status: CharacterStatus {
        get() {
            status_
        }
    }
    public func eat(food: Food): Unit {
        println("${name} is eating")
        match (food.status) {
            case Delicious => status_ = Glad
            case Unplalatable | Stale =>
                println("vomit")
                this.say("${food.name} is so bad.")
            case Nocuous => status_ = Death
        }
    }
    public func talk<T>(to: T): Unit where T <: Character {
      println("${this.name} talks with ${to.name}")
    }
}
//公主什么也不用会，只需要美美哒^_^
public class Princess <: Character {
    static let snow = Princess(
        //这样我们就定义了白雪公主这个角色的描述，
        //可以认为这是文字版的白雪公主人物卡
        firstName: "Snow",
        lastName: "White",
        skin: White,
        hair: Black,
        pupil: Brown,
        dressing: "golden skirt"
    )
    public Princess(
        firstName!: String,
        lastName!: String,
        public let skin!: ?Color, //肤色
        public let hair!: ?Color, //发色
        public let pupil!: ?Color, //瞳色
        public let dressing!: ?String //服饰
    ) { //公主的身份就决定了性别，这个大家都没有疑义吧。
        super(firstName_: firstName, lastName_: lastName, gender_: Female, identity_: Identity.Princess)
    }
    //仓颉规定被覆盖的函数可以使用override修饰，用来表示这是个被覆盖的实例成员函数，不过这个关键词可以省略
    //被覆盖的静态成员函数使用redef修饰，也可以省略
    public override func dig(): This {
        println("I do not do this!")
        this
    }
}

public class Hunter <: Character {
    public static let hunter = Hunter(firstName: "Hunt", lastName: "Hunter", gender: Male)
    private var prey: ?String = None //猎物
    private init(firstName!: String, lastName!: String, gender!: Gender) {
        super(firstName_: firstName, lastName_: lastName, gender_: gender, identity_: Civilian)
    }
    private func doMakeTrap(): Unit {
        println("${name} dug a hole and made a trap.")
    }
    //制作陷阱
    public func makeTrap(): Unit {
        dig().doMakeTrap() //doMakeTrap是Hunter的私有函数，可以直接这样调用
    }
    public func get(prey: String) {
        this.prey = prey
    }
}
//这是七个小矮人的角色
public class Miner <: Character {
    public static let grumpy = Miner("Grumpy", "", Male)
    public static let bashful = Miner("Bashful", "", Male)
    public static let sleepy = Miner("Sleepy", "", Male)
    public static let sneezy = Miner("Sneezy", "", Male)
    public static let happy = Miner("Happy", "", Male)
    public static let doc = Miner("Doc", "", Male)
    public static let dopey = Miner("Dopey", "", Male)
    private init(firstName: String, lastName: String, gender: Gender) {
        //矿工肯定是平民这个没有疑问吧？
        super(firstName_: firstName, lastName_: lastName, gender_: gender, identity_: Civilian)
    }

    // public func betterDig(): This{
    //     println("I'm digging faster and better.")
    //     this
    // }
    public override func dig(): This {
        // super.dig().betterDig()
        println("I'm digging faster and better.")
        this
    }
}

public class King <: Character {
    public static let king = King("King", "White")
    private init(firstName: String, lastName: String) {
        super(firstName_: firstName, lastName_: lastName, gender_: Male, identity_: Identity.King)
    }
    public func dig(): This {
        println("I will make somebody to do it.")
        this
    }
    public func dominate(): Unit {
        println("${name} dominate a country.")
    }
}

public enum FoodStatus {
    | Delicious
    | Unplalatable
    | Stale
    | Nocuous
}
//食物的声明可以改成下面的样子
abstract sealed class Food {
    //食物状态的改变是不可逆的，一旦状态变化了就不能变回去了
    private var changed = false
    private var status_ = FoodStatus.Delicious
    public Food(public let name: String) {}
    public mut prop status: FoodStatus {
        get() {
            status_
        }
        set(value) {
            if (changed) {
                return
            }
            status_ = value
            changed = true
        }
    }
}

public class Apple <: Food {
    public init() {
        super("apple")
        println("There is an apple, it looks delicious.")
    }
}

sealed interface Injectable<T> where T <: Food {
    //我们并不能预设注射到食物里的是什么，因此这里不能提供默认实现
    func into(food: T): Unit
}

public class Poison<T> <: Makable<Poison<T>> & Injectable<T> where T <: Food {
    private init() {
        println("Poison is made.")
    }
    public static func make(): Poison<T> {
        Poison<T>()
    }
    public func into(food: T): Unit {
        food.status = Nocuous
        println("posion was injected into ${food.name}.")
    }
}

public interface Makable<T> {
    static func make(): T
}
//女巫就是王后，在此先不为女巫添加能力，为了尽量保持风格统一，我们把女巫的能力放到后面的章节
public class Witch <: Character {
    public static let queen = Witch("Witch")
    private init(firstName: String) {
        super(firstName_: firstName, lastName_: "", gender_: Female, identity_: Queen)
    }
    public func make<T>(): T where T <: Makable<T> {
        //Hunter的makeTrap也可以这么重写
        T.make()
    }
    public func inject<T>(injectable: Injectable<T>): Injectable<T> where T <: Food {
        injectable
    }
}
//下面是镜子的的声明
public class MagicMirror <: CommonCharacter {
    public static let mirror = MagicMirror()
    private init() {}
    public prop name: String {
        get() {
            "Mirror"
        }
    }
    //魔镜的主人是王后
    public prop owner: Character {
        get() {
            Witch.queen
        }
    }
}

main(): Unit {
    let mirror = MagicMirror.mirror
    Witch.queen.ask(mirror, "${mirror.name}, ${mirror.name}, tell me who is the most beautiful woman in the country?")
    MagicMirror.mirror.say(
        "Your Majesty, my master, you are a so beautiful woman, But ${Princess.snow.name} is more beautiful than you in this country."
    )
}
