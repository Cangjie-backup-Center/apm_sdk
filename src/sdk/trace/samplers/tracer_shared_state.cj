package sdk.trace.samplers

import api.resource.IResource
import api.trace.IProcessor
from std import collection.ArrayList

public class TracerSharedState {
    //采样器
    private var sampler: ISampler
    //执行器
    private var processors: ArrayList<IProcessor>

    public init(sampler: ISampler,processors: ArrayList<IProcessor>) {
        this.sampler = sampler
        this.processors = processors
    }
    public func getSampler() {
        return this.sampler
    }
    public func getProcessors() {
        return this.processors
    }
}
