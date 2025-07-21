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

import apm_sdk.api.resource.{IResource, InstrumentationScopeInfo}
import apm_sdk.api.trace.IProcessor
import std.collection.ArrayList

public class TracerSharedState {
    //采样器
    private var sampler: ISampler
    //执行器
    private var processors: ArrayList<IProcessor>
    //oltp数据格式需要
    private var instrumentationScopeInfo: ?InstrumentationScopeInfo = None
    public init(sampler: ISampler, processors: ArrayList<IProcessor>) {
        this.sampler = sampler
        this.processors = processors
    }
    public func getSampler() {
        return this.sampler
    }
    public func getProcessors() {
        return this.processors
    }
    public func getInstrumentationScopeInfo() {
        return this.instrumentationScopeInfo.getOrThrow()
    }
    public func setInstrumentationScopeInfo(instrumentationScopeInfo: InstrumentationScopeInfo) {
        return this.instrumentationScopeInfo = instrumentationScopeInfo
    }
}
