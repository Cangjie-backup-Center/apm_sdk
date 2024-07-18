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

package sdk.metric

import api.metric.*
import sdk.common.config.CommonConfig
import api.resource.IResource
import sdk.resource.SdkResource
import exporter.metric.{MetricReader, MetricExporter}
import sdk.common.IClock
import sdk.metric.state.MeterProviderSharedState

public class MeterProvider <: AbstractMeterProvider {
    private let config: CommonConfig
    private let resource: IResource
    private let reader: AbstractMetricReader
    private let clock: IClock
    private let meterProviderSharedState: MeterProviderSharedState
    public init(resource: IResource, config: CommonConfig, reader: AbstractMetricReader, clock: IClock) {
        this.resource = resource
        this.config = config
        this.reader = reader
        this.clock = clock
        let startEpochNanos = clock.now();
        this.meterProviderSharedState = MeterProviderSharedState.create(resource, startEpochNanos, clock)
    }
    public override func meterBuilder(scopeName: String): IMeterBuilder {
        return MeterBuilder(scopeName, this.reader, this.meterProviderSharedState)
    }
    public static func builder(): MeterProviderBuilder {
        return MeterProviderBuilder()
    }
}
public sealed class MeterProviderBuilder {
    private var clock = IClock.getDefault()
    private var config = CommonConfig()
    //设定默认resource
    private var resource = SdkResource.create()
    private var reader: AbstractMetricReader = MetricReader.builder(MetricExporter.create()).build()

    public func setResource(resource: IResource) {
        this.resource = resource
        return this;
    }
    public func setConfig(config: CommonConfig) {
        this.config = config
        return this;
    }
    public func setClock(clock: IClock) {
        this.clock = clock
        return this;
    }
    public func setReader(reader: AbstractMetricReader) {
        this.reader = reader
        return this;
    }
    
    public func build() {
        
        return MeterProvider(resource, config, reader, clock)
    }
}
