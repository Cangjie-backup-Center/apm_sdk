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

package apm_sdk.api.trace

import apm_sdk.api.trace.enums.*
import apm_sdk.api.resource.Attributes

public interface ISpanBuilder {
    /*
       添加link-必须在span start之前添加
     */
    func addLink(context: SpanContext, attributes: Attributes, refType: RefType): ISpanBuilder
    func addLink(context: SpanContext): ISpanBuilder
    func addLink(context: SpanContext, attributes: Attributes): ISpanBuilder
    func addAttribute(key: String, value: String): ISpanBuilder
    func addAttribute(key: String, value: Float64): ISpanBuilder {
        return this
    }
    func addAttribute(key: String, value: Int64): ISpanBuilder {
        return this
    }
    func addAttribute(key: String, value: Bool): ISpanBuilder {
        return this
    }
    func addAttribute(key: SemanticAttributes, value: String): ISpanBuilder
    func setSpanKind(kind: SpanKind): ISpanBuilder
    /*
       启动span
     */
    func startSpan(): ISpan
}
