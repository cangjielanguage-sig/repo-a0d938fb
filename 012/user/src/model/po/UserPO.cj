package user.model.po
import utility.base.macros.Data

@Data
public class UserPO {
    public UserPO(
        private var id!: Int64 = 0,
        private var name!: String = '',
        private var password!: String = ''
    ) {}
}
