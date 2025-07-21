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

package apm_sdk.api.metric.state

import apm_sdk.sdk.common.IClock
import apm_sdk.api.resource.{IResource, InstrumentationScopeInfo}

public abstract class MeterProviderSharedState {
    public static func create(startEpochNanos: Int64, clock: IClock): MeterProviderSharedState {
        return AutoValue_MeterProviderSharedState(startEpochNanos, clock)
    }
    public func getScopeInfo(): InstrumentationScopeInfo
    public func setScopeInfo(instrumentationScopeInfoGlobal: InstrumentationScopeInfo): Unit
    public func getClock(): IClock
    public func getStartEpochNanos(): Int64
}

public class AutoValue_MeterProviderSharedState <: MeterProviderSharedState {
    private let startEpochNanos: Int64
    private let clock: IClock
    public var instrumentationScopeInfoGlobal: ?InstrumentationScopeInfo = None
    public init(startEpochNanos: Int64, clock: IClock) {
        this.startEpochNanos = startEpochNanos
        this.clock = clock
    }
    public func getScopeInfo(): InstrumentationScopeInfo {
        return instrumentationScopeInfoGlobal.getOrThrow()
    }
    public func setScopeInfo(instrumentationScopeInfoGlobal: InstrumentationScopeInfo): Unit {
        this.instrumentationScopeInfoGlobal = instrumentationScopeInfoGlobal
    }
    public override func getClock(): IClock {
        return this.clock
    }

    public override func getStartEpochNanos(): Int64 {
        return this.startEpochNanos
    }
}
