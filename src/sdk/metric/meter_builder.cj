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

import apm_sdk.api.resource.InstrumentationScopeInfo
import apm_sdk.api.metric.*
import apm_sdk.api.metric.state.MeterProviderSharedState

public class MeterBuilder <: IMeterBuilder {
    private let meterProviderSharedState: MeterProviderSharedState
    private let instrumentationScopeInfo: InstrumentationScopeInfo
    public init(scopeName: String, reader: AbstractMetricReader, meterProviderSharedState: MeterProviderSharedState) {
        this.meterProviderSharedState = meterProviderSharedState
        this.instrumentationScopeInfo = InstrumentationScopeInfo(scopeName)
        reader.process()
    }
    public override func setScopeVersion(scopeVersion: String) {
        this.instrumentationScopeInfo.setVersion(scopeVersion)
    }
    public override func setSchemaUrl(schemaUrl: String) {
        this.instrumentationScopeInfo.setSchemaUrl(schemaUrl)
    }
    public func build(): IMeter {
        this.meterProviderSharedState.setScopeInfo(this.instrumentationScopeInfo)
        return Meter(this.meterProviderSharedState)
    }
}
