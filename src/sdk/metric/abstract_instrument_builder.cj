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

package sdk.metric

import sdk.metric.enums.*
import sdk.common.util.CommonUtils
import api.resource.Attributes
from std import collection.concurrent.{ConcurrentHashMap, NonBlockingQueue}
import sdk.metric.aggregator.AggregatorHandle
import sdk.common.consts.Consts

public abstract class AbstractInstrumentBuilder<BuilderT> {
    protected let instrumentType: InstrumentType
    protected var description: String = ""
    protected var unit: String = ""
    protected var sharedState: ?MeterProviderSharedState = None
    protected var boundaries: Array<Float64> = AdderUtil.DEFAULT_HISTOGRAM_BUCKET_BOUNDARIES
    public init(instrumentType: InstrumentType) {
        this.instrumentType = instrumentType
    }
    protected func getThis(): BuilderT

    func setSharedState(sharedState: MeterProviderSharedState): BuilderT {
        this.sharedState = sharedState
        return this.getThis()
    }
    public func setDescription(description: String): BuilderT {
        this.description = description
        return this.getThis()
    }
    public func setUnit(unit: String): BuilderT {
        this.unit = unit
        return this.getThis()
    }
}
public open class LastValueInstrument<BuilderT, T> <: AbstractInstrument<BuilderT> where BuilderT <: PointData {
    protected let callbackList = ArrayList<((IAsyncLongMeasurement<T>) -> Unit, IAsyncLongMeasurement<T>)>()

    public init(
        name: String,
        description: String,
        unit: String,
        dataType: MetricDataType,
        metric: MetricData,
        temporality: AggregationTemporality,
        aggregator: Aggregator<BuilderT>,
        sharedState: MeterProviderSharedState
    ) {
        super(name, description, unit, dataType, metric, temporality, aggregator, sharedState)
    }
    protected override func collect(): Data {
        //执行异步回调，二次给handler赋值
        for (callback in callbackList) {
            callback[0](callback[1])
        }
        return super.collect()
    }
    public func callback(k: (IAsyncLongMeasurement<T>) -> Unit, v: IAsyncLongMeasurement<T>) {
        callbackList.append((k, v))
    }
}
public open class AbstractInstrument<BuilderT> <: MetricData where BuilderT <: PointData {
    private let temporality: AggregationTemporality
    protected let aggregator: Aggregator<BuilderT>
    protected let handlers: ConcurrentHashMap<Attributes, AggregatorHandle<BuilderT>>
    private let aggregatorHandlePool: NonBlockingQueue<AggregatorHandle<BuilderT>>
    private static let logger = ApmLogger("sdk.metric.AbstractInstrument")
    //每个Attributes分组内最大存储handler数量
    public let maxCardinality: Int64
    private let sharedState: MeterProviderSharedState
    public init(
        name: String,
        description: String,
        unit: String,
        dataType: MetricDataType,
        metric: MetricData,
        temporality: AggregationTemporality,
        aggregator: Aggregator<BuilderT>,
        sharedState: MeterProviderSharedState
    ) {
        super(name, description, unit, dataType)
        this.temporality = temporality
        this.aggregator = aggregator
        this.handlers = ConcurrentHashMap<Attributes, AggregatorHandle<BuilderT>>()
        this.aggregatorHandlePool = NonBlockingQueue<AggregatorHandle<BuilderT>>()
        this.maxCardinality = super.DEFAULT_MAX_CARDINALITY - 1
        this.sharedState = sharedState
        AbstractMetricReader.put(name, metric)
    }
    protected func handler(tags: Attributes, calculateType!: ?CalculateType = None): AggregatorHandle<BuilderT> {
        var attributes = tags
        if (let Some(v) <- handlers.get(attributes)) {
            return v
        }
        if (handlers.size >= this.maxCardinality) {
            logger.warn("instrument has exceeded the maximum allowed cardinality (${this.maxCardinality})")
            // Return handle for overflow series, first checking if a handle already exists for it
            attributes = Attributes.of("otel.metric.overflow", true).addAll(Consts.PRODUCT)
            if (let Some(v) <- handlers.get(attributes)) {
                return v
            }
        }
        // Get handle from pool if available, else create a new one.
        var newHandle = aggregatorHandlePool.dequeue()
        if (newHandle.isNone()) {
            if (let Some(v) <- calculateType) {
                newHandle = aggregator.createHandle(v)
            } else {
                newHandle = aggregator.createHandle()
            }
        }
        let putOption = handlers.putIfAbsent(attributes, newHandle.getOrThrow())
        if (let Some(v) <- putOption) {
            return v
        }
        return newHandle.getOrThrow()
    }
    protected open override func collect(): Data {
        // Grab aggregated points.
        let points = ArrayList<BuilderT>(handlers.size)
        let reset = this.temporality.value() == AggregationTemporality.DELTA.value()
        var start = sharedState.getStartEpochNanos()
        //最后采集采集时间
        let lastCollectEpochNanos = sharedState.getClock().now()
        if (reset) {
            start = lastCollectEpochNanos
        }
        for ((key, handler) in handlers) {
            let point = handler.aggregateThenMaybeReset(start, lastCollectEpochNanos, key, reset)
            if (reset) {
                //只有需要reset的handler才会从map移除
                handlers.remove(key)
                //handler缓存进入队列，避免新创建大量handler对象影响GC效率, Return the aggregator to the pool.
                aggregatorHandlePool.enqueue(handler)
            }
            points.append(point)
        }
        // Trim pool down if needed. pool.size() will only exceed maxCardinality if new handles are
        // created during collection.
        let toDelete = aggregatorHandlePool.size - (this.maxCardinality + 1);
        for (x in 0..toDelete) {
            aggregatorHandlePool.dequeue();
        }
        return Data(points)
    }
}
