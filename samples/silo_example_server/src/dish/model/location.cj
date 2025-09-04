package silo_demo_2024.dish.model

internal import std.collection.*
import commons_validation.commons.validation.macros.*
import derive.serify.*
import rest_openapi.rest.openapi.macros.*

@OpenAPISchema
@BeanValidate
@JsonSerify
public class Location {

    @Attr[rename = "country"]
    @Validate[maxLength = 10, minLength = 2]
    public var country: String = ""
     
    @Attr[rename = "province"]
    @Validate[maxLength = 20, minLength = 2, pattern ="\\D*"]
    public var province: String = ""
}
