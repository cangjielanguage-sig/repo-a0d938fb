package user.model.entity

import std.crypto.digest.digest
import encoding.base64.*
import encoding.json.*
import crypto.digest.MD5
import user.model.po.UserPO
import user.util.UserSession

public class UserSessionEntity {
    public UserSessionEntity(
        private let name: String,
        private let password: String
    ){}
    private let json = JsonObject()
    public func checkRegistry(userQuerier: (String)-> UserPO){
        if(userQuerier(name).id > 0){
            json.put('status', JsonInt(0))
            json.put('msg', JsonString('user has registered'))   
        }
        this
    }
    public func register(saver: (UserPO)->Unit){
        if(json.size() == 0){
            let passmd = doDigest()
            saver(UserPO(name: name, password: passmd))
            json.put('status', JsonInt(1))
        }
        json
    }
    private func doDigest(){
        toBase64String(digest(MD5(), unsafe{password.rawData()}))
    }
    public func login(userQuerier: (String)-> UserPO){
        let user = userQuerier(name)
        if (user.id > 0){
            let passmd = doDigest()
            if(passmd == user.password){
                json.put('status', JsonInt(1))
                let fields = JsonObject()
                json.put('fields', fields)
                let jwt = UserSession.set(user.id)
                fields.put('jwt', JsonString(jwt))
            }else{
                json.put('status', JsonInt(0))
                json.put('msg', JsonString('password error'))
            }
        }else{
            json.put('status', JsonInt(0))
            json.put('msg', JsonString('user is not found'))
        }
        json
    }
}
