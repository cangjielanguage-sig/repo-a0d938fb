package user.model.po

import std.time.DateTime
import utility.base.macros.Data

@Data
public class FavoritePO{
    public FavoritePO(
        private let userId: Int64,
        private let url: String,
        private let saveTime: DateTime
    ){}
}