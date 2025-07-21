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

package apm_sdk.sdk.metric

import apm_sdk.api.metric.*
import apm_sdk.api.metric.enums.*
import std.collection.{HashMap, ArrayList}
import std.sync.{AtomicInt64}
import apm_sdk.sdk.common.log.ApmLogger
import stdx.log.LogLevel
import std.sync.*
import std.math.*
import apm_sdk.api.resource.Attributes
import apm_sdk.sdk.metric.aggregator.*
import apm_sdk.api.metric.state.MeterProviderSharedState

public class Meter <: IMeter {
    public init(sharedState: MeterProviderSharedState) {
        sharedStateGlobal = sharedState
    }
    /*
       counter累加
     */
    public override func counterBuilder(name: String): ILongCounterBuilder {
        if (matches(name)) {
            throw UnsupportedException("instrument name [${name}] not valid")
        }
        return LongCounter.builder(name)
    }
    /*
       up down 计数
     */
    public override func upDownCounterBuilder(name: String): ILongUpDownCounterBuilder {
        if (matches(name)) {
            throw UnsupportedException("instrument name [${name}] not valid")
        }
        return LongUpDownCounter.builder(name)
    }
    /*
       gauge瞬时
     */
    public override func gaugeBuilder(name: String): IDoubleGaugeBuilder {
        if (matches(name)) {
            throw UnsupportedException("instrument name [${name}] not valid")
        }
        return DoubleGaugeBuilder(name)
    }

    /*
       histogram直方图
     */
    public override func histogramBuilder(name: String): IDoubleHistogramBuilder {
        if (matches(name)) {
            throw UnsupportedException("instrument name [${name}] not valid")
        }
        return DoubleHistogram.builder(name)
    }
}

public class DoubleUpDownCounterBuilder <: AbstractInstrumentBuilder<IDoubleUpDownCounterBuilder> & IDoubleUpDownCounterBuilder {
    private let name: String
    public init(name: String) {
        super(InstrumentType.UP_DOWN_COUNTER)
        this.name = name
    }
    protected override func getThis(): IDoubleUpDownCounterBuilder {
        return this
    }
    public override func build(): IDoubleUpDownCounter {
        return DoubleUpDownCounter(
            super.description,
            super.unit,
            this.name,
            AggregationTemporality.selector(super.instrumentType)
        )
    }
}

public class DoubleUpDownCounter <: AbstractInstrument<CounterPointData<Float64>> & IDoubleUpDownCounter {
    private static let logger = ApmLogger("sdk.metric.LongUpDownCounter")
    public init(
        description: String,
        unit: String,
        name: String,
        temporality: AggregationTemporality
    ) {
        super(name, description, unit, MetricDataType.DOUBLE_SUM, this, temporality, DoubleSumAggregator(), false)
    }
    public override func add(increment: Float64): Unit {
        this.add(increment, Attributes.default())
    }
    public override func add(increment: Float64, tags: Attributes): Unit {
        super.handler(tags).recordDouble(increment)
    }
}

public class LongUpDownCounterBuilder <: AbstractInstrumentBuilder<ILongUpDownCounterBuilder> & ILongUpDownCounterBuilder {
    private let name: String
    public init(name: String) {
        super(InstrumentType.UP_DOWN_COUNTER)
        this.name = name
    }
    protected override func getThis(): ILongUpDownCounterBuilder {
        return this
    }
    public override func ofDoubles(): IDoubleUpDownCounterBuilder {
        return DoubleUpDownCounterBuilder(name)
    }

    public override func build(): ILongUpDownCounter {
        return LongUpDownCounter(
            super.description,
            super.unit,
            this.name,
            AggregationTemporality.selector(super.instrumentType)
        )
    }
}

public class LongUpDownCounter <: AbstractInstrument<CounterPointData<Int64>> & ILongUpDownCounter {
    private static let logger = ApmLogger("sdk.metric.LongUpDownCounter")
    public init(
        description: String,
        unit: String,
        name: String,
        temporality: AggregationTemporality
    ) {
        super(name, description, unit, MetricDataType.LONG_SUM, this, temporality, LongSumAggregator(), false)
    }
    public override func add(increment: Int64): Unit {
        this.add(increment, Attributes.default())
    }
    public override func add(increment: Int64, tags: Attributes): Unit {
        super.handler(tags).recordLong(increment)
    }
    public static func builder(name: String): LongUpDownCounterBuilder {
        return LongUpDownCounterBuilder(name)
    }
}

public class DoubleHistogramBuilder <: AbstractInstrumentBuilder<IDoubleHistogramBuilder> & IDoubleHistogramBuilder {
    private let name: String
    public init(name: String) {
        super(InstrumentType.HISTOGRAM)
        this.name = name
    }
    protected override func getThis(): IDoubleHistogramBuilder {
        return this
    }
    public override func setBoundaries(boundaries: Array<Float64>): IDoubleHistogramBuilder {
        super.boundaries = boundaries
        return this
    }
    public override func build(): IDoubleHistogram {
        return DoubleHistogram(
            super.description,
            super.unit,
            this.name,
            AggregationTemporality.selector(super.instrumentType),
            super.boundaries
        )
    }
    public override func ofLongs() {
        return LongHistogramBuilder(name)
    }
}

public class LongHistogramBuilder <: AbstractInstrumentBuilder<ILongHistogramBuilder> & ILongHistogramBuilder {
    private let name: String
    public init(name: String) {
        super(InstrumentType.HISTOGRAM)
        this.name = name
    }
    protected override func getThis(): ILongHistogramBuilder {
        return this
    }
    public override func setBoundaries(boundaries: Array<Float64>): ILongHistogramBuilder {
        super.boundaries = boundaries
        return this
    }
    public override func build(): ILongHistogram {
        return LongHistogram(
            super.description,
            super.unit,
            this.name,
            AggregationTemporality.selector(super.instrumentType),
            super.boundaries
        )
    }
}

public class LongHistogram <: AbstractInstrument<HistogramPointData> & ILongHistogram {
    private static let logger = ApmLogger("sdk.metric.DoubleHistogram")
    public init(
        description: String,
        unit: String,
        name: String,
        temporality: AggregationTemporality,
        boundaries: Array<Float64>
    ) {
        super(
            name,
            description,
            unit,
            MetricDataType.HISTOGRAM,
            this,
            temporality,
            DoubleExplicitBucketHistogramAggregator(boundaries),
            false
        )
    }
    public override func record(value: Int64): Unit {
        this.record(value, Attributes.default())
    }
    public override func record(value: Int64, tags: Attributes): Unit {
        if (value < 0) {
            logger.error(
                "Histograms can only non-negative values. Instrument LongHistogram has recorded a negative value.")
            return
        }
        super.handler(tags).recordLong(value)
    }
}

public class DoubleHistogram <: AbstractInstrument<HistogramPointData> & IDoubleHistogram {
    private static let logger = ApmLogger("sdk.metric.DoubleHistogram")
    public init(
        description: String,
        unit: String,
        name: String,
        temporality: AggregationTemporality,
        boundaries: Array<Float64>
    ) {
        super(
            name,
            description,
            unit,
            MetricDataType.HISTOGRAM,
            this,
            temporality,
            DoubleExplicitBucketHistogramAggregator(boundaries),
            false
        )
    }
    public override func record(value: Float64): Unit {
        this.record(value, Attributes.default())
    }
    public override func record(value: Float64, tags: Attributes): Unit {
        if (value < 0.0) {
            logger.error(
                "Histograms can only non-negative values. Instrument DoubleHistogram has recorded a negative value.")
            return
        }
        super.handler(tags).recordDouble(value)
    }
    public static func builder(name: String): DoubleHistogramBuilder {
        return DoubleHistogramBuilder(name)
    }
}

public class LongCounterBuilder <: AbstractInstrumentBuilder<ILongCounterBuilder> & ILongCounterBuilder {
    private let name: String
    public init(name: String) {
        super(InstrumentType.COUNTER)
        this.name = name
    }
    protected override func getThis(): ILongCounterBuilder {
        return this
    }

    public override func ofDoubles(): IDoubleCounterBuilder {
        return DoubleCounterBuilder(name)
    }

    public override func build(): ILongCounter {
        return LongCounter(
            super.description,
            super.unit,
            this.name,
            AggregationTemporality.selector(super.instrumentType)
        )
    }
}

public class LongCounter <: AbstractInstrument<CounterPointData<Int64>> & ILongCounter {
    private static let logger = ApmLogger("sdk.metric.LongCounter")
    public init(
        description: String,
        unit: String,
        name: String,
        temporality: AggregationTemporality
    ) {
        super(name, description, unit, MetricDataType.LONG_SUM, this, temporality, LongSumAggregator(), true)
    }

    public override func add(increment: Int64): Unit {
        this.add(increment, Attributes.default())
    }
    public override func add(increment: Int64, tags: Attributes): Unit {
        if (increment < 0) {
            logger.warn("Counters can only increase. Instrument LongCounter has recorded a negative value.")
            return
        }
        super.handler(tags).recordLong(increment)
    }
    public static func builder(name: String): LongCounterBuilder {
        return LongCounterBuilder(name)
    }
}

public class DoubleCounter <: AbstractInstrument<CounterPointData<Float64>> & IDoubleCounter {
    private static let logger = ApmLogger("sdk.metric.DoubleCounter")
    public init(
        description: String,
        unit: String,
        name: String,
        temporality: AggregationTemporality
    ) {
        super(name, description, unit, MetricDataType.DOUBLE_SUM, this, temporality, DoubleSumAggregator(), true)
    }

    public override func add(increment: Float64): Unit {
        this.add(increment, Attributes.default())
    }
    public override func add(increment: Float64, tags: Attributes): Unit {
        if (increment < 0.0) {
            logger.error("Counters can only increase. Instrument DoubleCounter has recorded a negative value.")
            return
        }
        super.handler(tags).recordDouble(increment)
    }
    public override func add(increment: Float64, interval: Int64): Unit {
        this.add(increment, Attributes.default(), interval)
    }
    public override func add(increment: Float64, tags: Attributes, interval: Int64): Unit {
        if (increment < 0.0) {
            logger.error("Counters can only increase. Instrument DoubleCounter has recorded a negative value.")
            return
        }
        super.handler(tags, interval: interval).recordDouble(increment)
    }
    public override func calculate(increment: Float64, calculateType: CalculateType): Unit {
        if (increment < 0.0) {
            logger.error("Counters can only increase. Instrument DoubleCounter has recorded a negative value.")
            return
        }
        super.handler(Attributes.default(), calculateType: calculateType).recordDouble(increment)
    }

    public override func calculate(increment: Float64, tags: Attributes, calculateType: CalculateType): Unit {
        if (increment < 0.0) {
            logger.error("Counters can only increase. Instrument DoubleCounter has recorded a negative value.")
            return
        }
        super.handler(tags, calculateType: calculateType).recordDouble(increment)
    }
}

public class DoubleCounterBuilder <: AbstractInstrumentBuilder<IDoubleCounterBuilder> & IDoubleCounterBuilder {
    private let name: String
    public init(name: String) {
        super(InstrumentType.COUNTER)
        this.name = name
    }
    protected override func getThis(): IDoubleCounterBuilder {
        return this
    }
    public override func build(): IDoubleCounter {
        return DoubleCounter(
            super.description,
            super.unit,
            this.name,
            AggregationTemporality.selector(super.instrumentType)
        )
    }
}

public class DoubleGaugeBuilder <: AbstractInstrumentBuilder<IDoubleGaugeBuilder> & IDoubleGaugeBuilder {
    private let name: String
    public init(name: String) {
        super(InstrumentType.GAUGE)
        this.name = name
    }
    protected override func getThis(): IDoubleGaugeBuilder {
        return this
    }
    public override func ofLongs(): ILongGaugeBuilder {
        return LongGaugeBuilder(this.name)
    }
    public override func callback(measurement: (IAsyncLongMeasurement<Float64>) -> Unit): Unit {
        AsyncDoubleMeasurement(
            super.description,
            super.unit,
            name,
            measurement,
            AggregationTemporality.selector(super.instrumentType)
        )
    }
}

public class LongGaugeBuilder <: AbstractInstrumentBuilder<ILongGaugeBuilder> & ILongGaugeBuilder {
    private let name: String
    public init(name: String) {
        super(InstrumentType.GAUGE)
        this.name = name
    }
    protected override func getThis(): ILongGaugeBuilder {
        return this
    }

    public func callback(measurement: (IAsyncLongMeasurement<Int64>) -> Unit): Unit {
        AsyncLongMeasurement(
            super.description,
            super.unit,
            this.name,
            measurement,
            AggregationTemporality.selector(super.instrumentType)
        )
    }
}

public class AsyncLongMeasurement <: LastValueInstrument<CounterPointData<Int64>, Int64> & IAsyncLongMeasurement<Int64> {
    public init(
        description: String,
        unit: String,
        name: String,
        measurement: (IAsyncLongMeasurement<Int64>) -> Unit,
        temporality: AggregationTemporality
    ) {
        super(
            name,
            description,
            unit,
            MetricDataType.LONG_GAUGE,
            this,
            temporality,
            LongLastValueAggregator()
        )
        super.callback(measurement, this)
    }
    public func record(value: Int64): Unit {
        this.record(value, Attributes.default())
    }
    public func record(value: Int64, tags: Attributes): Unit {
        super.handler(tags).recordLong(value)
    }
}

public class AsyncDoubleMeasurement <: LastValueInstrument<CounterPointData<Float64>, Float64> & IAsyncLongMeasurement<Float64> {
    public init(
        description: String,
        unit: String,
        name: String,
        measurement: (IAsyncLongMeasurement<Float64>) -> Unit,
        temporality: AggregationTemporality
    ) {
        super(
            name,
            description,
            unit,
            MetricDataType.DOUBLE_GAUGE,
            this,
            temporality,
            DoubleLastValueAggregator()
        )
        super.callback(measurement, this)
    }

    public func record(value: Float64): Unit {
        this.record(value, Attributes.default())
    }
    public func record(value: Float64, tags: Attributes): Unit {
        super.handler(tags).recordDouble(value)
    }
}
