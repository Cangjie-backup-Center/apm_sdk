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

package apm_sdk.sdk.trace.samplers

import std.collection.HashMap

public class SamplingResult {
    private let decision: SamplingDecision
    private let attributes: HashMap<String, String>

    private static let EMPTY_RECORDED_AND_SAMPLED_SAMPLING_RESULT: SamplingResult
    private static let EMPTY_NOT_SAMPLED_OR_RECORDED_SAMPLING_RESULT: SamplingResult
    private static let EMPTY_RECORDED_SAMPLING_RESULT: SamplingResult
    static init() {
        EMPTY_RECORDED_AND_SAMPLED_SAMPLING_RESULT = createWithoutAttributes(SamplingDecision.RECORD_AND_SAMPLE)
        EMPTY_NOT_SAMPLED_OR_RECORDED_SAMPLING_RESULT = createWithoutAttributes(SamplingDecision.DROP)
        EMPTY_RECORDED_SAMPLING_RESULT = createWithoutAttributes(SamplingDecision.RECORD_ONLY)
    }
    public init(decision: SamplingDecision, attributes: HashMap<String, String>) {
        this.decision = decision
        this.attributes = attributes
    }

    public static func create(decision: SamplingDecision) {
        match (decision) {
            case RECORD_AND_SAMPLE => return EMPTY_RECORDED_AND_SAMPLED_SAMPLING_RESULT;
            case RECORD_ONLY => return EMPTY_RECORDED_SAMPLING_RESULT;
            case DROP => return EMPTY_NOT_SAMPLED_OR_RECORDED_SAMPLING_RESULT;
        }
    }
    public static func create(decision: SamplingDecision, attributes: HashMap<String, String>) {
        if (attributes.isEmpty()) {
            return create(decision)
        } else {
            return createSamplingResult(decision, attributes)
        }
    }
    public static func recordAndSample() {
        return EMPTY_RECORDED_AND_SAMPLED_SAMPLING_RESULT
    }
    public static func recordOnly() {
        return EMPTY_RECORDED_SAMPLING_RESULT
    }
    public static func drop() {
        return EMPTY_NOT_SAMPLED_OR_RECORDED_SAMPLING_RESULT
    }
    public func getDecision() {
        return this.decision
    }
    public func getAttributes() {
        return this.attributes
    }
    private static func createSamplingResult(decision: SamplingDecision, attributes: HashMap<String, String>): SamplingResult {
        return SamplingResult(decision, attributes)
    }
    private static func createWithoutAttributes(decision: SamplingDecision) {
        return SamplingResult(decision, HashMap<String, String>())
    }
}

public enum SamplingDecision {
    DROP | RECORD_ONLY | RECORD_AND_SAMPLE

    public func value(): String {
        match (this) {
            case DROP => return "DROP"
            case RECORD_ONLY => return "RECORD_ONLY"
            case RECORD_AND_SAMPLE => return "RECORD_AND_SAMPLE"
        }
    }
    public func equals(decision: SamplingDecision) {
        this.value() == decision.value()
    }
}
