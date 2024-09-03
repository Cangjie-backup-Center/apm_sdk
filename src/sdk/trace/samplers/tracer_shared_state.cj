package sdk.trace.samplers

import api.resource.{IResource, InstrumentationScopeInfo}
import api.trace.IProcessor
from std import collection.ArrayList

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
