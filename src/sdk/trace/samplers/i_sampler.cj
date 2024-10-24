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

package sdk.trace.samplers

from std import format.*
from std import convert.*
from std import sync.AtomicInt64
from std import sync.*
/*
   采样器接口
   采样原理：头部采样
 */
public interface ISampler {
    func shouldSample(): SamplingResult
    func getDescription(): String
    func new() {
        return this
    }
    static func recording(decision: SamplingDecision): Bool {
        SamplingDecision.RECORD_ONLY.equals(decision) || SamplingDecision.RECORD_AND_SAMPLE.equals(decision)
    }
    static func convert(recording: Bool): Int64 {
        if (recording) {
            return 1
        }
        return 0
    }
}

public enum AlwaysOffSampler <: ISampler {
    INSTANCE

    public override func shouldSample(): SamplingResult {
        SamplingResult.drop()
    }
    public override func getDescription(): String {
        "AlwaysOffSampler"
    }
}

public enum AlwaysOnSampler <: ISampler {
    INSTANCE

    public override func shouldSample(): SamplingResult {
        SamplingResult.recordAndSample()
    }
    public override func getDescription(): String {
        "AlwaysOnSampler"
    }
}
/*
   根据trace生成的百分比来采样
 */
public class GloabalRatioBasedSampler <: ISampler {
    private let ratio: Int64
    private let description: String
    private var scope = AtomicInt64(0)
    private var base = 100
    private var left: Int64 = 0
    private var ratioFloat: Float64
    private let mtx = ReentrantMutex()
    //采样率精度1/10000检测，最大支持小数点后4
    public init(ratioFloat: Float64) {
        this.ratioFloat = ratioFloat
        if (ratioFloat < 0.01) {
            base *= 10
        }
        if (ratioFloat < 0.001) {
            base *= 100
        }
        this.ratio = Int64.parse((ratioFloat * Float64.parse(base.toString())).format("0.0"))
        this.left = base - ratio
        this.description = "GloabalRatioBased{" + ratio.toString() + "}"
    }
    public static func create(ratio: Float64): GloabalRatioBasedSampler {
        if (!(ratio < 0.0) && !(ratio > 1.0)) {
            return GloabalRatioBasedSampler(ratio)
        }
        throw Exception("ratio must be in range [0.0, 1.0]")
    }
    public override func shouldSample(): SamplingResult {
        synchronized(mtx) {
            if (scope.load() <= 0 && ratio != 0) {
                scope.fetchAdd(left)
                return SamplingResult.recordAndSample()
            } else {
                scope.fetchSub(ratio)
                return SamplingResult.drop()
            }
        }
    }
    public override func getDescription(): String {
        this.description
    }
    public override func new(): ISampler {
        return GloabalRatioBasedSampler(this.ratioFloat)
    }
}
