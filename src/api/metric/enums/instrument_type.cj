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

package apm_sdk.api.metric.enums

public enum InstrumentType {
    | COUNTER
    | UP_DOWN_COUNTER
    | HISTOGRAM
    | GAUGE

    public func value(): String {
        match (this) {
            case COUNTER => return "COUNTER"
            case UP_DOWN_COUNTER => return "UP_DOWN_COUNTER"
            case HISTOGRAM => return "HISTOGRAM"
            case GAUGE => return "GAUGE"
        }
    }
}
public enum InstrumentValueType {
    | LONG
    | DOUBLE

    public func value(): String {
        match (this) {
            case LONG => return "LONG"
            case DOUBLE => return "DOUBLE"
        }
    }
}

//聚合计算方式
public enum AggregationTemporality {
    UNSPECIFIED | DELTA | CUMULATIVE

    public static func selector(v: InstrumentType): AggregationTemporality {
        match (v) {
            case UP_DOWN_COUNTER => return CUMULATIVE
            case COUNTER => return DELTA
            case HISTOGRAM => return DELTA
            case GAUGE => return DELTA
        }
    }
    public func value(): Int64 {
        match (this) {
            case UNSPECIFIED => return 0
            case DELTA => return 1
            case CUMULATIVE => return 2
        }
    }
}
