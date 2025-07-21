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

package apm_sdk.api.metric

import std.collection.concurrent.ConcurrentHashMap
import apm_sdk.sdk.common.log.ApmLogger

public abstract class AbstractMetricReader {
    private static let logger = ApmLogger("api.metric.AbstractMetricReader")
    public static var MERTRICS = ConcurrentHashMap<String, MetricData>()
    public static func put(k: String, v: MetricData): Unit {
        if (!MERTRICS.get(k).isNone()) {
            logger.error("metric name [${k}] is repeat,ignore duplicate data.")
        }
        MERTRICS.addIfAbsent(k, v)
    }
    public func process(): Bool
    public func shutdown(): Bool
}
