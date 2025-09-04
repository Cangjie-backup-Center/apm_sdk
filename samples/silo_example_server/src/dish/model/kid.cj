package silo_demo_2024.dish.model

import commons_validation.commons.validation.macros.*
import derive.serify.*

@JsonSerify
@BeanValidate
public class Kid <: Teenager {
    @Validate[maxLength = 10, minLength = 2]
    @Attr[prop_name="nickName"]
    private var _nickName: String = ""

    @Attr[prop_name(serialize="getAge", deserialize="myAge"), rename(serialize="age", deserialize="年龄")]
    private var _age: Int64 = 0

    public mut prop nickName: String {
        get() {
            this._nickName
        }
        set(value) {
            this._nickName = value
        }
    }

    public mut prop myAge: Int64 {
        get() {
            this._age + 1
        }
        set(value) {
            this._age = value + 1
        }
    }

    public prop getAge: Int64 {
        get() {
            this._age
        }
    }

    public init() {}

    public init(nickName: String, age: Int64) {
        this.nickName = nickName
        this.age = age
    }

    public func toString() {
        "name:${this.name}, nickName:${this.nickName}, age:${this.age}, height:${this.height}, major:${this.major}"
    }

}
