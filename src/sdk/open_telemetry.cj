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

package apm_sdk.sdk

import apm_sdk.sdk.common.config.*
import apm_sdk.sdk.common.log.LoggerFactory
import apm_sdk.api.AbstractOpenTelemetry
import apm_sdk.api.metric.{AbstractMeterProvider, IMeter}
import apm_sdk.api.trace.ITracerProvider
import apm_sdk.api.trace.IContextPropagators
import apm_sdk.sdk.metric.MeterProvider
import apm_sdk.sdk.trace.TracerProvider
import apm_sdk.sdk.trace.W3CTraceContextPropagator

public open class OpenTelemetry <: AbstractOpenTelemetry {
    private static let logger = LoggerFactory.instance(name: "sdk.OpenTelemetry")
    private var tracerProviderValue: ITracerProvider = TracerProvider.builder().build()
    private var meterProviderValue: AbstractMeterProvider = MeterProvider.builder().build()
    private let propagators: IContextPropagators
    public init(propagators: IContextPropagators) {
        this.propagators = propagators
    }
    public mut override prop tracerProvider: ITracerProvider {
        get() {
            return tracerProviderValue
        }
        set(value) {
            tracerProviderValue = value
        }
    }
    public mut override prop meterProvider: AbstractMeterProvider {
        get() {
            return meterProviderValue
        }
        set(value) {
            meterProviderValue = value
        }
    }
    public override func getPropagators(): IContextPropagators {
        return this.propagators
    }
    public static func builder(): OpenTelemetryBuilder {
        return OpenTelemetryBuilder()
    }
    public override func shutdown(): Unit {
        tracerProvider.shutdown()
        meterProvider.shutdown()
        logger.info("ot agent shutdown succcess.")
    }
}

public class OpenTelemetryBuilder {
    private let telemetry: OpenTelemetry
    private var propagators = IContextPropagators.create(W3CTraceContextPropagator.getInstance())
    public init() {
        telemetry = OpenTelemetry(this.propagators)
    }
    public func tracerProvider(tracerProvider: ITracerProvider) {
        telemetry.tracerProvider = tracerProvider
        return this
    }
    public func meterProvider(meterProvider: AbstractMeterProvider) {
        telemetry.meterProvider = meterProvider
        return this
    }
    public func setPropagators(propagators: IContextPropagators) {
        this.propagators = propagators
        return this
    }
    public func build() {
        return telemetry
    }
}
