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

import std.sync.*
import apm_sdk.api.metric.Bigdecimal

public class AtomicLongLongAdder <: ToString {
    private let atomicLong = AtomicInt64(0)
    public func add(x: Int64): Unit {
        while (true) {
            let current = atomicLong.load();
            let next = current + x;
            if (atomicLong.compareAndSwap(current, next)) {
                return;
            }
        }
    }
    public func sum() {
        return atomicLong.load()
    }

    public func reset() {
        atomicLong.store(0)
    }

    public func sumThenReset(): Int64 {
        var prev: Int64
        do {
            prev = atomicLong.load()
        } while (!atomicLong.compareAndSwap(prev, 0))
        return prev
    }
    public override func toString() {
        return sum().toString()
    }
}

public class AtomicDoubleLongAdder <: ToString {
    private let atomicBigdecimal = AtomicReference<Bigdecimal>(Bigdecimal(0.0))
    public func add(x: Float64): Unit {
        while (true) {
            let currentBigdecimal = atomicBigdecimal.load()
            let currentDouble = currentBigdecimal.getValue()
            let nextDouble = currentDouble + x
            let nextBigdecimal = Bigdecimal(nextDouble)
            if (atomicBigdecimal.compareAndSwap(currentBigdecimal, nextBigdecimal)) {
                return;
            }
        }
    }
    public func sum(): Float64 {
        return atomicBigdecimal.load().getValue()
    }

    public func reset() {
        atomicBigdecimal.store(Bigdecimal(0.0))
    }

    public func sumThenReset(): Float64 {
        var prev: Bigdecimal
        do {
            prev = atomicBigdecimal.load()
        } while (!atomicBigdecimal.compareAndSwap(prev, Bigdecimal(0.0)))
        return prev.getValue()
    }
    public override func toString() {
        return sum().toString()
    }
}

public class AdderUtil {
    public static let DEFAULT_HISTOGRAM_BUCKET_BOUNDARIES = [0.0, 5.0, 10.0, 25.0, 50.0, 75.0, 100.0, 250.0, 500.0,
        750.0, 1_000.0, 2_500.0, 5_000.0, 7_500.0, 10_000.0]
    public static func createLongLongAdder(): AtomicLongLongAdder {
        return AtomicLongLongAdder()
    }
    public static func createDoubleLongAdder(): AtomicDoubleLongAdder {
        return AtomicDoubleLongAdder()
    }
    public static func findBucketIndex(boundaries: Array<Float64>, value: Float64) {
        for (i in 0..boundaries.size) {
            if (value <= boundaries[i]) {
                return i
            }
        }
        return boundaries.size
    }
}
