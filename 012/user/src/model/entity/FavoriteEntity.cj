package user.model.entity

import std.crypto.digest.digest
import encoding.base64.*
import encoding.json.*
import crypto.digest.MD5

public class FavoriteEntity {
    private let md5: String
    public FavoriteEntity(
        private let userId: Int64,
        private let url: String
    ){
        md5 = toBase64String(digest(MD5(), unsafe{url.rawData()}))
    }
    private var doesExist = false
    public func exists(checker: (Int64, String)-> Bool): FavoriteEntity {
        doesExist = checker(userId, md5)
        this
    }
    public func save(saver: (Int64, String, String)-> Int64){
        let json = JsonObject()
        if(doesExist){
            json.put('status', JsonInt(0))
            json.put('msg', JsonString('url ${url} has been saved.'))
        }else{
            let id = saver(userId, md5, url)
            json.put('status', JsonInt(1))
            let fields = JsonObject()
            json.put('fields', fields)
            fields.put('id', JsonInt(id))
        }
        json
    }
}