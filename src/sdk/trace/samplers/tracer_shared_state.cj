package sdk.trace.samplers

import api.resource.IResource
import api.trace.IProcessor
from std import collection.ArrayList

public class TracerSharedState {
    //采样器
    private var sampler: ISampler
    private var resource: IResource
    //执行器
    private var processors: ArrayList<IProcessor>

    public init(sampler: ISampler, resource: IResource, processors: ArrayList<IProcessor>) {
        this.sampler = sampler
        this.resource = resource
        this.processors = processors
    }
    public func getSampler() {
        return this.sampler
    }
    public func getResource() {
        return this.resource
    }
    public func getProcessors() {
        return this.processors
    }
}
