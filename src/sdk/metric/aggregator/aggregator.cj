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

package apm_sdk.sdk.metric.aggregator

import apm_sdk.api.resource.Attributes
import apm_sdk.api.metric.*
import std.convert.*
import std.collection.ArrayList
import std.math.*
import std.sync.*

public abstract class AggregatorHandle<T> where T <: PointData {
    public func aggregateThenMaybeReset(startEpochNanos: Int64, epochNanos: Int64, attributes: Attributes, reset: Bool): T {
        return doAggregateThenMaybeReset(startEpochNanos, epochNanos, attributes, reset)
    }
    protected func doAggregateThenMaybeReset(
        startEpochNanos: Int64,
        epochNanos: Int64,
        attributes: Attributes,
        reset: Bool
    ): T

    public func recordLong(value: Int64): Unit {
        doRecordLong(value)
    }
    protected open func doRecordLong(value: Int64): Unit {
        throw UnsupportedException("This aggregator does not support recording long values.")
    }
    public func recordDouble(value: Float64): Unit {
        doRecordDouble(value)
    }
    protected open func doRecordDouble(value: Float64): Unit {
        throw UnsupportedException("This aggregator does not support recording double values.")
    }
}

public interface Aggregator<T> where T <: PointData {
    func createHandle(): AggregatorHandle<T>
    func createHandle(calculateType: CalculateType): AggregatorHandle<T> {
        throw UnsupportedException("this aggregator not support calculate")
    }
    func createHandle(interval: Int64): AggregatorHandle<T> {
        throw UnsupportedException("this aggregator not support calculate")
    }
}

public class LongSumAggregator <: Aggregator<CounterPointData<Int64>> {
    public override func createHandle(): AggregatorHandle<CounterPointData<Int64>> {
        return LongSumHandler()
    }
}

public class DoubleSumAggregator <: Aggregator<CounterPointData<Float64>> {
    public override func createHandle(): AggregatorHandle<CounterPointData<Float64>> {
        return DoubleSumHandler()
    }
    public override func createHandle(calculateType: CalculateType): AggregatorHandle<CounterPointData<Float64>> {
        match (calculateType) {
            case MAX => return DoubleMaxHandler()
            case MIN => return DoubleMinHandler()
            case AVG => return DoubleAvgHandler()
        }
    }
    public func createHandle(interval: Int64): AggregatorHandle<CounterPointData<Float64>> {
        return DoubleSumRpsHandler(interval)
    }
}

public class LongLastValueAggregator <: Aggregator<CounterPointData<Int64>> {
    public override func createHandle(): AggregatorHandle<CounterPointData<Int64>> {
        return LongLastValueHandler()
    }
}

public class DoubleLastValueAggregator <: Aggregator<CounterPointData<Float64>> {
    public override func createHandle(): AggregatorHandle<CounterPointData<Float64>> {
        return DoubleLastValueHandler()
    }
}

public class DoubleExplicitBucketHistogramAggregator <: Aggregator<HistogramPointData> {
    //直方图边界,默认与OT一致
    private var boundaries: Array<Float64>
    //不可修改变更
    private let boundaryList: ArrayList<Float64>
    public init(boundaries: Array<Float64>) {
        this.boundaries = boundaries
        boundaryList = ArrayList<Float64>(this.boundaries.size)
        for (x in this.boundaries) {
            boundaryList.add(x)
        }
    }
    public override func createHandle(): AggregatorHandle<HistogramPointData> {
        return DoubleExplicitBucketHistogramHandler(boundaries, boundaryList)
    }
}

public class DoubleExplicitBucketHistogramHandler <: AggregatorHandle<HistogramPointData> {
    private let boundaries: Array<Float64>
    private let boundaryList: ArrayList<Float64>
    private var sum: Float64
    private var minValue: Float64
    private var maxValue: Float64
    private var count: Int64
    private let counts: Array<Int64>
    private let mtx = Mutex()
    public init(boundaries: Array<Float64>, boundaryList: ArrayList<Float64>) {
        this.boundaries = boundaries
        this.boundaryList = boundaryList
        this.sum = 0.0
        this.minValue = Float64.Max
        this.maxValue = -1.0
        this.count = 0
        this.counts = Array<Int64>(this.boundaries.size + 1, repeat: 0)
    }
    protected override func doAggregateThenMaybeReset(
        startEpochNanos: Int64,
        epochNanos: Int64,
        attributes: Attributes,
        reset: Bool
    ): HistogramPointData {
        synchronized(this.mtx) {
            let point = HistogramPointData(
                startEpochNanos,
                epochNanos,
                attributes,
                sum,
                minValue,
                maxValue,
                count,
                boundaryList,
                //copy新对象
                counts.clone()
            )
            if (reset) {
                this.sum = 0.0
                this.minValue = Float64.Max
                this.maxValue = -1.0
                this.count = 0
                for (x in 0..this.counts.size) {
                    this.counts[x] = 0
                }
            }
            return point
        }
    }
    protected override func doRecordDouble(value: Float64): Unit {
        let bucketIndex = AdderUtil.findBucketIndex(this.boundaries, value)
        synchronized(this.mtx) {
            this.sum += value
            this.maxValue = max(this.maxValue, value)
            this.minValue = min(this.minValue, value)
            this.count++
            //this.counts[bucketIndex]++ 仓颉不支持
            var v = this.counts[bucketIndex]
            v++
            this.counts[bucketIndex] = v
        }
    }
    protected override func doRecordLong(value: Int64): Unit {
        this.doRecordDouble(Float64.parse(value.toString()))
    }
}

public class DoubleLastValueHandler <: AggregatorHandle<CounterPointData<Float64>> {
    private let current = AtomicReference<Bigdecimal>(Bigdecimal(0.0))
    protected override func doAggregateThenMaybeReset(
        startEpochNanos: Int64,
        epochNanos: Int64,
        attributes: Attributes,
        reset: Bool
    ): CounterPointData<Float64> {
        let value: Float64
        if (reset) {
            //交换操作，采用默认内存排序方式，将参数 val 指定的值写入原子类型，并返回写入前的值。
            value = current.swap(Bigdecimal(0.0)).getValue()
        } else {
            value = current.load().getValue()
        }
        return CounterPointData<Float64>(startEpochNanos, epochNanos, attributes, value)
    }
    protected override func doRecordDouble(value: Float64): Unit {
        current.store(Bigdecimal(value))
    }
}

public class LongLastValueHandler <: AggregatorHandle<CounterPointData<Int64>> {
    private let current = AtomicReference<Long>(Long.instance())
    protected override func doAggregateThenMaybeReset(
        startEpochNanos: Int64,
        epochNanos: Int64,
        attributes: Attributes,
        reset: Bool
    ): CounterPointData<Int64> {
        let value: Int64
        if (reset) {
            //交换操作，采用默认内存排序方式，将参数 val 指定的值写入原子类型，并返回写入前的值。
            value = current.swap(Long.instance()).getValue()
        } else {
            value = current.load().getValue()
        }
        return CounterPointData<Int64>(startEpochNanos, epochNanos, attributes, value)
    }
    protected override func doRecordLong(value: Int64): Unit {
        current.store(Long(value))
    }
}

public class LongSumHandler <: AggregatorHandle<CounterPointData<Int64>> {
    let current = AdderUtil.createLongLongAdder();
    protected override func doAggregateThenMaybeReset(
        startEpochNanos: Int64,
        epochNanos: Int64,
        attributes: Attributes,
        reset: Bool
    ): CounterPointData<Int64> {
        let value: Int64
        if (reset) {
            value = current.sumThenReset()
        } else {
            value = current.sum()
        }
        return CounterPointData<Int64>(startEpochNanos, epochNanos, attributes, value)
    }
    protected override func doRecordLong(value: Int64): Unit {
        current.add(value)
    }
}

public class DoubleSumRpsHandler <: AggregatorHandle<CounterPointData<Float64>> {
    let interval: Int64
    public init(interval: Int64) {
        this.interval = interval
    }
    let current = AdderUtil.createDoubleLongAdder();
    protected override func doAggregateThenMaybeReset(
        startEpochNanos: Int64,
        epochNanos: Int64,
        attributes: Attributes,
        reset: Bool
    ): CounterPointData<Float64> {
        let value: Float64
        if (reset) {
            value = current.sumThenReset()
        } else {
            value = Bigdecimal(current.sum() / Float64(this.interval)).getValue()
        }
        return CounterPointData<Float64>(startEpochNanos, epochNanos, attributes, value)
    }
    protected override func doRecordDouble(value: Float64): Unit {
        current.add(value)
    }
}

public class DoubleSumHandler <: AggregatorHandle<CounterPointData<Float64>> {
    let current = AdderUtil.createDoubleLongAdder()
    protected override func doAggregateThenMaybeReset(
        startEpochNanos: Int64,
        epochNanos: Int64,
        attributes: Attributes,
        reset: Bool
    ): CounterPointData<Float64> {
        let value: Float64
        if (reset) {
            value = current.sumThenReset()
        } else {
            value = current.sum()
        }
        return CounterPointData<Float64>(startEpochNanos, epochNanos, attributes, value)
    }
    protected override func doRecordDouble(value: Float64): Unit {
        current.add(value)
    }
}

public class DoubleMaxHandler <: AggregatorHandle<CounterPointData<Float64>> {
    private var maxValue = AtomicReference<Bigdecimal>(Bigdecimal(-1.0))
    protected override func doAggregateThenMaybeReset(
        startEpochNanos: Int64,
        epochNanos: Int64,
        attributes: Attributes,
        reset: Bool
    ): CounterPointData<Float64> {
        let value: Float64
        if (reset) {
            value = maxValue.swap(Bigdecimal(-1.0)).getValue()
        } else {
            value = maxValue.load().getValue()
        }
        return CounterPointData<Float64>(startEpochNanos, epochNanos, attributes, value)
    }
    protected override func doRecordDouble(value: Float64): Unit {
        this.maxValue.store(Bigdecimal(max(this.maxValue.load().getValue(), value)))
    }
}

public class DoubleMinHandler <: AggregatorHandle<CounterPointData<Float64>> {
    private var minValue = AtomicReference<Bigdecimal>(Bigdecimal(Float64.Max))
    protected override func doAggregateThenMaybeReset(
        startEpochNanos: Int64,
        epochNanos: Int64,
        attributes: Attributes,
        reset: Bool
    ): CounterPointData<Float64> {
        let value: Float64
        if (reset) {
            value = minValue.swap(Bigdecimal(Float64.Max)).getValue()
        } else {
            value = minValue.load().getValue()
        }
        return CounterPointData<Float64>(startEpochNanos, epochNanos, attributes, value)
    }
    protected override func doRecordDouble(value: Float64): Unit {
        this.minValue.store(Bigdecimal(min(this.minValue.load().getValue(), value)))
    }
}

public class DoubleAvgHandler <: AggregatorHandle<CounterPointData<Float64>> {
    private let mtx = Mutex()
    private var arrays = ArrayList<Float64>()
    private var avgValue = AtomicReference<Bigdecimal>(Bigdecimal(-1.0))
    protected override func doAggregateThenMaybeReset(
        startEpochNanos: Int64,
        epochNanos: Int64,
        attributes: Attributes,
        reset: Bool
    ): CounterPointData<Float64> {
        let value: Float64
        var sum: Float64 = 0.0
        synchronized(mtx) {
            let cloneArray = arrays.clone()
            for (x in cloneArray) {
                sum += x
            }
            arrays.clear()
            avgValue.store(Bigdecimal(sum / Float64(cloneArray.size)))
            cloneArray.clear()
            if (reset) {
                value = avgValue.swap(Bigdecimal(-1.0)).getValue()
            } else {
                value = avgValue.load().getValue()
            }
            return CounterPointData<Float64>(startEpochNanos, epochNanos, attributes, value)
        }
    }
    protected override func doRecordDouble(value: Float64): Unit {
        synchronized(mtx) {
            arrays.add(value)
        }
    }
}
