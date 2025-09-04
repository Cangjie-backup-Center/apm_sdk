/**
 * @Description:
 * @author: zanwang
 * @Date: 2023-05-06
 */
package silo_demo_2024.dish.entity
import crystal.annotation.*
@reflection
public class UserInfo <: ToString {
    var user_id: Int64 = 0
    var user_name: String = ""
    var user_sex: Int64 = 0

    public func getUserId(): Int64 {
        return this.user_id
    }

    public func setUserId(userId: Int64) {
        this.user_id = userId
    }

    public func getUserName(): String {
        return this.user_name
    }

    public func setUserName(userName: String) {
        this.user_name = userName
    }

    public func getUserSex(): Int64 {
        return this.user_sex
    }

    public func setUserSex(userSex: Int64) {
        this.user_sex = userSex
    }

    public func toString(): String {
        return "{user_id:${user_id}, user_name:${user_name}, user_sex:${user_sex}}"
    }
}
