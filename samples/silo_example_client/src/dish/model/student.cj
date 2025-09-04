package silo_demo_2024.dish.model

import commons_validation.commons.validation.macros.*
import derive.serify.*
internal import std.collection.ArrayList
internal import std.collection.HashMap

@BeanValidate
@JsonSerify
public class Student<T, V> {
    @Validate[maxLength = 10, minLength = 2]
    public var name: String = ""

    @Validate[min = 15, max = 1000, multipleOf = 5]
    public var id: Int64 = 0

    public var elem: Option<T> = None 

    public var list: ArrayList<T> = ArrayList<T>()

    public var map: HashMap<String, V> = HashMap<String, V>()

    public init(name:String, id:Int64) {
        this.name = name
        this.id = id
    }

    public func doSomething<Q>(someThing: Q): Q { 
        println("${this.name} do someThing") 
        return someThing 
    }

    public func toString(): String {
        return name + id.toString()
    }
}
