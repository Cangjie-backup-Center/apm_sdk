/**
 * Copyright 2024 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */

package api.metric

from serialization import serialization.*
from encoding import json.*
import sdk.common.log.ApmLogger
from std import log.LogLevel
from std import format.*
from std import math.*
from std import collection.ArrayList
import api.resource.*
from std import time.{Duration, DurationExtension}
import sdk.common.util.CommonUtils
import sdk.resource.*
import sdk.common.consts.Consts
from std import collection.ArrayList
import api.metric.enums.*

public class Data <: Serializable<Data> {
    protected let points: Object
    public init(points: Object) {
        this.points = points
    }
    public func isEmpty() {
        if (points is ArrayList<HistogramPointData>) {
            return (points as ArrayList<HistogramPointData>).getOrThrow().isEmpty()
        } else if (points is ArrayList<CounterPointData<Int64>>) {
            return (points as ArrayList<CounterPointData<Int64>>).getOrThrow().isEmpty()
        } else if (points is ArrayList<CounterPointData<Float64>>) {
            return (points as ArrayList<CounterPointData<Float64>>).getOrThrow().isEmpty()
        }
        return false
    }
    public override func serialize(): DataModel {
        let dms = DataModelStruct()
        if ( points is ArrayList<HistogramPointData>) {
            dms.add(
                field<ArrayList<HistogramPointData>>(
                    "dataPoints",
                    (points as ArrayList<HistogramPointData>).getOrThrow()
                )
            )
        } else if (points is ArrayList<CounterPointData<Int64>>) {
            dms.add(
                field<ArrayList<CounterPointData<Int64>>>(
                    "dataPoints",
                    (points as ArrayList<CounterPointData<Int64>>).getOrThrow()
                )
            )
        } else if (points is ArrayList<CounterPointData<Float64>>) {
            dms.add(
                field<ArrayList<CounterPointData<Float64>>>(
                    "dataPoints",
                    (points as ArrayList<CounterPointData<Float64>>).getOrThrow()
                )
            )
        }
        return dms
    }
    public static func deserialize(dm: DataModel): Data {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }

        //todo：从dms内解析数值并赋值
        return Option<Data>.None.getOrThrow()
    }
}
public abstract class PointData {
    protected var startEpochNanos: Int64
    protected var epochNanos: Int64
    protected let attributes: Attributes
    public init(startEpochNanos: Int64, epochNanos: Int64, attributes: Attributes) {
        this.startEpochNanos = startEpochNanos
        this.epochNanos = epochNanos
        this.attributes = attributes
    }
}
public open class CounterPointData<T> <: PointData & Serializable<CounterPointData<T>> {
    private let value: T
    public init(startEpochNanos: Int64, epochNanos: Int64, attributes: Attributes, value: T) {
        super(startEpochNanos, epochNanos, attributes)
        this.value = value
    }
    public override func serialize(): DataModel {
        let stuct = DataModelStruct()
        if (value is Int64) {
            stuct.add(field<Int64>("asInt", (value as Int64).getOrThrow()))
        } else if (value is Float64) {
            stuct.add(field<Float64>("asDouble", (value as Float64).getOrThrow()))
        }
        if (!Consts.OT_EXPOTOR.get().getOrThrow()) {
            stuct.add(field<Int64>("timestap", super.startEpochNanos)).add(field<Attributes>("tags", this.attributes))
            return stuct
        }
        let dm = stuct.add(field<String>("startTimeUnixNano", super.startEpochNanos.toString())).add(
            field<String>("timeUnixNano", super.epochNanos.toString())).toJson().asObject()
        dm.put("attributes", this.attributes.otSerialize())
        return DataModel.fromJson(dm);
    }
    public static func deserialize(dm: DataModel): CounterPointData<T> {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }

        //todo：从dms内解析数值并赋值
        return Option<CounterPointData<T>>.None.getOrThrow()
    }
    public func toJson(): JsonValue {
        return this.serialize().toJson()
    }
}
public class HistogramPointData <: PointData & Serializable<HistogramPointData> {
    protected var sum: Float64
    protected var minValue: Float64
    protected var maxValue: Float64
    protected var count: Int64 = 0
    //直方图边界,默认与OT一致
    protected var boundaries: ArrayList<Float64>
    protected var counts: Array<Int64>

    public init(
        startEpochNanos: Int64,
        epochNanos: Int64,
        attributes: Attributes,
        sum: Float64,
        minValue: Float64,
        maxValue: Float64,
        count: Int64,
        boundaries: ArrayList<Float64>,
        counts: Array<Int64>
    ) {
        super(startEpochNanos, epochNanos, attributes)
        this.sum = sum
        this.minValue = minValue
        this.maxValue = maxValue
        this.count = count
        this.boundaries = boundaries
        this.counts = counts
    }
    public override func serialize(): DataModel {
        let stuct = DataModelStruct().add(field<Float64>("sum", this.sum)).add(field<Float64>("max", this.maxValue)).add(
            field<Float64>("min", this.minValue)).add(field<Int64>("count", this.count)).add(
            field<Array<Int64>>("counts", this.counts)).add(field<ArrayList<Float64>>("boundaries", this.boundaries))
        if (!Consts.OT_EXPOTOR.get().getOrThrow()) {
            stuct.add(field<Int64>("timestap", super.startEpochNanos)).add(field<Attributes>("tags", this.attributes))
            return stuct
        }
        let json = stuct.add(field<Int64>("startTimeUnixNano", super.startEpochNanos)).add(
            field<Int64>("timeUnixNano", super.epochNanos)).toJson().asObject()
        json.put("attributes", this.attributes.otSerialize())
        return DataModel.fromJson(json);
    }
    public static func deserialize(dm: DataModel): HistogramPointData {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }

        //todo：从dms内解析数值并赋值
        return Option<HistogramPointData>.None.getOrThrow()
    }
    public func toJson(): JsonValue {
        return this.serialize().toJson()
    }
}

public abstract class MetricData <: Serializable<MetricData> {
    private static let logger = ApmLogger("api.metric.MetricData")
    public var name: String
    private let description: String
    private let unit: String
    private let dataType: MetricDataType
    protected let DEFAULT_MAX_CARDINALITY = 2000
    protected let monotonic: Bool
    protected let temporality: AggregationTemporality
    public init(
        name: String,
        description: String,
        unit: String,
        dataType: MetricDataType,
        monotonic: Bool,
        temporality: AggregationTemporality
    ) {
        this.name = name
        this.description = description
        this.unit = unit
        this.dataType = dataType
        this.monotonic = monotonic
        this.temporality = temporality
    }
    //采集指标数据
    protected open func collect(): Data
    public override func serialize(): DataModel {
        let dms = DataModelStruct()
        let data = this.collect()
        if (!Consts.OT_EXPOTOR.get().getOrThrow()) {
            return wgDataModel(data, this.name)
        }
        var object = JsonObject()
        if (!data.isEmpty()) {
            dms.add(field<String>("name", this.name)).add(field<String>("unit", this.unit)).add(
                field<String>("description", this.description))
            object = dms.toJson().asObject()
            match (this.dataType) {
                case LONG_GAUGE | DOUBLE_GAUGE => object.put("gauge", data.serialize().toJson())
                case HISTOGRAM =>
                    let histogram = data.serialize().toJson().asObject()
                    histogram.put("aggregationTemporality", JsonInt(temporality.value()))
                    object.put("histogram", histogram)
                case LONG_SUM | DOUBLE_SUM =>
                    let sum = data.serialize().toJson().asObject()
                    sum.put("aggregationTemporality", JsonInt(temporality.value()))
                    sum.put("isMonotonic", JsonBool(monotonic))
                    object.put("sum", sum)
                case _ => logger.warn("not support data type.")
            }
        }
        return return DataModel.fromJson(object)
    }
    private func wgDataModel(data: Data, name: String): DataModel {
        if (let Some(y) <- data.serialize().toJson().asObject().get("dataPoints")) {
            let array = y.asArray().getItems()
            for (x in array) {
                x.asObject().put("name", JsonString(name))
                let tags = x.asObject().get("tags")
                var tagValue = JsonObject()
                if (let Some(v) <- tags) {
                    tagValue = v.asObject()
                }
                tagValue.put("unit", JsonString(this.unit))
                tagValue.put("metric_type", JsonString(this.dataType.value()))
                tagValue.put("description", JsonString(this.description))
                x.asObject().put("tags", tagValue)
            }
            return DataModel.fromJson(JsonArray(array))
        }
        return DataModel.fromJson(JsonArray())
    }
    public static func deserialize(dm: DataModel): MetricData {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }

        //todo：从dms内解析数值并赋值
        return Option<MetricData>.None.getOrThrow()
    }
    public func toJson(): JsonValue {
        return this.serialize().toJson()
    }
}

public enum MetricDataType {
    LONG_GAUGE
    | DOUBLE_GAUGE
    | LONG_SUM
    | DOUBLE_SUM
    | SUMMARY
    | HISTOGRAM
    | EXPONENTIAL_HISTOGRAM

    public func value(): String {
        match (this) {
            case LONG_GAUGE => return "long_guage"
            case DOUBLE_GAUGE => return "double_guage"
            case LONG_SUM => return "long_sum"
            case DOUBLE_SUM => return "double_sum"
            //已废弃
            case SUMMARY => return "summary"
            case HISTOGRAM => return "histogary"
            //暂不支持
            case EXPONENTIAL_HISTOGRAM => return "exponential_histogram"
        }
    }
}
