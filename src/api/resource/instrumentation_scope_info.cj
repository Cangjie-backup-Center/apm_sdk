package apm_sdk.api.resource

import stdx.serialization.serialization.*
import stdx.encoding.json.*

public class InstrumentationScopeInfo <: Serializable<InstrumentationScopeInfo> {
    private let name: String
    private var version: String = "1.0.0"
    private var schemaUrl: ?String = None
    private let attributes: Attributes
    public init(name: String) {
        this.name = name
        this.attributes = Attributes.default()
    }
    public func setVersion(version: String) {
        this.version = version
    }
    public func setSchemaUrl(schemaUrl: String) {
        this.schemaUrl = schemaUrl
    }
    public func getSchemaUrl(): ?String {
        return this.schemaUrl
    }
    public func getAttributes(): Attributes {
        return this.attributes
    }
    public override func serialize(): DataModel {
        let data = JsonObject()
        data.put("name", JsonString(this.name))
        data.put("version", JsonString(version))
        if (this.attributes.otSerialize().size() > 0) {
            data.put("attributes", this.attributes.otSerialize())
        }
        return DataModel.fromJson(data)
    }
    public static func deserialize(dm: DataModel): InstrumentationScopeInfo {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }

        //todo：从dms内解析数值并赋值
        return Option<InstrumentationScopeInfo>.None.getOrThrow()
    }
}
