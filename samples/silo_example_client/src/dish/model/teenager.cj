package silo_demo_2024.dish.model

import commons_validation.commons.validation.macros.*
import derive.serify.*

@JsonSerify
@BeanValidate
public open class Teenager <: Person {
    @Validate[maxLength = 10, minLength = 2]
    public var major: String = ""

    @Attr[rename(deserialize="身高")]
    public var height: Int64 = 0

    public init() {}

    public init(major: String, height: Int64) {
        this.major = major
        this.height = height
    }

    public open func toString() {
        "major:${this.major}, interest:${this.height}"
    }

}
