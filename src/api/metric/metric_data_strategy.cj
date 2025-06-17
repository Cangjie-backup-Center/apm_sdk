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

from std import math.*

public class MetricContext<T> {
    private let strategy: MetricStrategy<T>
    private static let INSTANCE = AtomicOptionReference<MetricContext<T>>()
    public static func getInstance(): MetricContext<T> {
        var context: ?MetricContext<T> = INSTANCE.load()
        if (let Some(v) <- context) {
            return v
        }
        context = MetricContext<T>()
        if (INSTANCE.compareAndSwap(None, context)) {
            return context.getOrThrow()
        }
        throw UnsupportedException("get instance error.")
    }
    private init() {
        if (Consts.OT_METRIC_EXPOTOR) {
            this.strategy = OtMetricStrategy<T>()
            return
        }
        this.strategy = WgMetricStrategy<T>()
    }
    public func counterPointData(data: CounterPointData<T>): DataModel {
        return strategy.counterPointData(data)
    }
    public func histogramPointData(data: HistogramPointData): DataModel {
        return strategy.histogramPointData(data)
    }
    public func metricData(data: MetricData): DataModel {
        return strategy.metricData(data)
    }
}

public abstract class MetricStrategy<T> {
    public func counterPointData(data: CounterPointData<T>): DataModel
    public func histogramPointData(data: HistogramPointData): DataModel
    public func metricData(data: MetricData): DataModel
}

public class OtMetricStrategy<T> <: MetricStrategy<T> {
    private static let logger = ApmLogger("api.metric.OtMetric")
    public func counterPointData(data: CounterPointData<T>): DataModel {
        let stuct = DataModelStruct()
        let value = data.value
        if (value is Int64) {
            stuct.add(field<Int64>("asInt", (value as Int64).getOrThrow()))
        } else if (value is Float64) {
            stuct.add(field<Float64>("asDouble", (value as Float64).getOrThrow()))
        }

        let dm = stuct.add(field<String>("startTimeUnixNano", data.startEpochNanos.toString())).add(
            field<String>("timeUnixNano", data.epochNanos.toString())).toJson().asObject()
        dm.put("attributes", data.attributes.otSerialize())
        return DataModel.fromJson(dm);
    }
    public func histogramPointData(data: HistogramPointData): DataModel {
        let stuct = DataModelStruct().add(field<Float64>("sum", data.sum)).add(field<Float64>("max", data.maxValue)).add(
            field<Float64>("min", data.minValue)).add(field<Int64>("count", data.count)).add(
            field<Array<Int64>>("counts", data.counts)).add(field<ArrayList<Float64>>("boundaries", data.boundaries))
        let json = stuct.add(field<Int64>("startTimeUnixNano", data.startEpochNanos)).add(
            field<Int64>("timeUnixNano", data.epochNanos)).toJson().asObject()
        json.put("attributes", data.attributes.otSerialize())
        return DataModel.fromJson(json);
    }

    public func metricData(metricData: MetricData): DataModel {
        let dms = DataModelStruct()
        let data = metricData.collect()
        var object = JsonObject()
        if (!data.isEmpty()) {
            dms.add(field<String>("name", metricData.name)).add(field<String>("unit", metricData.unit)).add(
                field<String>("description", metricData.description))
            object = dms.toJson().asObject()
            match (metricData.dataType) {
                case LONG_GAUGE | DOUBLE_GAUGE => object.put("gauge", data.serialize().toJson())
                case HISTOGRAM =>
                    let histogram = data.serialize().toJson().asObject()
                    histogram.put("aggregationTemporality", JsonInt(metricData.temporality.value()))
                    object.put("histogram", histogram)
                case LONG_SUM | DOUBLE_SUM =>
                    let sum = data.serialize().toJson().asObject()
                    sum.put("aggregationTemporality", JsonInt(metricData.temporality.value()))
                    sum.put("isMonotonic", JsonBool(metricData.monotonic))
                    object.put("sum", sum)
                case _ => logger.warn("not support data type.")
            }
        }
        return return DataModel.fromJson(object)
    }
}

public class WgMetricStrategy<T> <: MetricStrategy<T> {
    public func counterPointData(data: CounterPointData<T>): DataModel {
        let stuct = DataModelStruct()
        let value = data.value
        if (value is Int64) {
            stuct.add(field<Int64>("value", (value as Int64).getOrThrow()))
        } else if (value is Float64) {
            stuct.add(field<Float64>("value", (value as Float64).getOrThrow()))
        }
        stuct.add(field<Int64>("timestamp", data.startEpochNanos / 1000000)).add(
            field<Attributes>("tags", data.attributes))
        return stuct
    }
    public func histogramPointData(data: HistogramPointData): DataModel {
        let stuct = DataModelStruct().add(field<Float64>("sum", data.sum)).add(field<Float64>("max", data.maxValue)).add(
            field<Float64>("min", data.minValue)).add(field<Int64>("count", data.count)).add(
            field<Array<Int64>>("counts", data.counts)).add(field<ArrayList<Float64>>("boundaries", data.boundaries))
        stuct.add(field<Int64>("timestamp", data.startEpochNanos / 1000000)).add(
            field<Attributes>("tags", data.attributes))
        return stuct
    }
    public func metricData(metricData: MetricData): DataModel {
        let dms = DataModelStruct()
        let data = metricData.collect()
        if (let Some(y) <- data.serialize().toJson().asObject().get("dataPoints")) {
            let array = y.asArray().getItems()
            for (x in array) {
                x.asObject().put("metric", JsonString(metricData.name))
                let tags = x.asObject().get("tags")
                var tagValue = JsonObject()
                if (let Some(v) <- tags) {
                    tagValue = v.asObject()
                }
                tagValue.put("unit", JsonString(metricData.unit))
                tagValue.put("metric_type", JsonString(metricData.dataType.value()))
                tagValue.put("description", JsonString(metricData.description))
                x.asObject().put("tags", tagValue)
            }
            return DataModel.fromJson(JsonArray(array))
        }
        return DataModel.fromJson(JsonArray())
    }
}
