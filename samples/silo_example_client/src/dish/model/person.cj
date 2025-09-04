package silo_demo_2024.dish.model

internal import std.collection.*
import commons_validation.commons.validation.macros.*
import derive.serify.*
import rest_openapi.rest.openapi.macros.*

@OpenAPISchema
@BeanValidate
@JsonSerify
public open class Person {
    @Attr[rename = "id"]
    @Validate[maxLength = 10, minLength = 2, pattern="\\D*"]
    public var name: String = ""

    @Validate[min = 15, max = 1000, multipleOf = 5]
    public var age: Int64 = 0

    @Validate[defaultValue = 10, max = 2147483647, min = - 100]
    public var pos_x: Option<Int64> = 0

    @Validate[max = 1000, min = 15]
    public var optionAge: Option<Int64> = Option<Int64>.None

    @Validate[minItems = 1, maxItems = 3, uniqueItems = true]
    public var locations: ArrayList<Location> = ArrayList()

    @Attr[rename = "arrLocations"]
    public var locations2: Array<Option<Location>> = Array<Option<Location>>()

    public var numberList: Array<Int64> = Array<Int64>()

    var loc: Option<Location> = Option<Location>.None

    @Validate[format ="date"]
    public var date: String = "2024-04-08"

    public var mixCollectionOpj2: Option<Array<Option<HashMap<String, ArrayList<Location>>>>> =
        Array<Option<HashMap<String, ArrayList<Location>>>>()

}
