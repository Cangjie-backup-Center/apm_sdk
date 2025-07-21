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

package apm_sdk.api

import apm_sdk.api.trace.{ITracerProvider, ITracerBuilder, ISpan, IContextPropagators}
import apm_sdk.api.metric.{AbstractMeterProvider, IMeter}

public abstract class AbstractOpenTelemetry {
    //指标
    public mut prop meterProvider: AbstractMeterProvider
    //链路
    public mut prop tracerProvider: ITracerProvider

    public func shutdown(): Unit
    public func getPropagators(): IContextPropagators
    public func getTracer(scopeName: String): ITracerBuilder {
        return this.tracerProvider.get(scopeName)
    }
    public func getTracer(span: ISpan): ITracerBuilder {
        return this.tracerProvider.get(span)
    }
    public func getMeter(scopeName: String): IMeter {
        return this.meterProvider.get(scopeName)
    }
}
