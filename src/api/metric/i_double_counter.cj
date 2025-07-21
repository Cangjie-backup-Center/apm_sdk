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

import apm_sdk.api.resource.Attributes

public interface IDoubleCounter {
    //monotonic 只允许正值
    func add(increment: Float64): Unit
    //monotonic 只允许正值
    func add(increment: Float64, tags: Attributes): Unit

    //monotonic 只允许正值,interval 指的是计算每间隔interval时间的平均值=rps
    func add(increment: Float64, interval: Int64): Unit
    //monotonic 只允许正值
    func add(increment: Float64, tags: Attributes, interval: Int64): Unit

    //扩展功能，额外计算最大值/最小值/平均值
    func calculate(increment: Float64, calculateType: CalculateType): Unit
    //monotonic 只允许正值
    func calculate(increment: Float64, tags: Attributes, calculateType: CalculateType): Unit
}
public enum CalculateType {
    MAX | MIN | AVG
}
