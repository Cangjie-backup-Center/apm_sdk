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

package apm_sdk.sdk.trace

import std.sync.AtomicOptionReference
import std.collection.HashSet
import apm_sdk.sdk.common.consts.Consts
import apm_sdk.api.trace.*
import apm_sdk.sdk.common.log.LoggerFactory

public class Scope <: IScope {
    private init() {
    }
    public static let META_SPAN = ThreadLocal<ISpan>()
    protected static let SAMPLER_FLAG = ThreadLocal<Bool>()
    protected static let SAMPLER_DATA_FLAG = ThreadLocal<Bool>()
    private static let INSTANCE = AtomicOptionReference<Scope>()
    private static let logger = LoggerFactory.instance(name: "sdk.trace.Scope")
    public static func getInstance(): IScope {
        var scope: ?Scope = INSTANCE.load()
        if (let Some(v) <- scope) {
            return v
        }
        scope = Scope()
        if (INSTANCE.compareAndSwap(None, scope)) {
            return scope.getOrThrow()
        }
        throw UnsupportedException("get instance error.")
    }
    public func fetchSequence(segmentId: String): Int32 {
        if (let Some(v) <- Consts.SEQUENCE.get(segmentId)) {
            return v.fetchAdd(1)
        }
        throw UnsupportedException("not supported multiple span [same name] is root.")
    }

    public func fetchIndent(segmentId: String): Unit {
        Consts.INDENT.get(segmentId).getOrThrow().fetchAdd(1)
    }
    public static func getIndent(segmentId: String): Int32 {
        if (let Some(value) <- Consts.INDENT.get(segmentId)) {
            value.compareAndSwap(-1, 0)
            return value.fetchSub(1)
        }
        throw UnsupportedException("not supported multiple span is root.")
    }
    public override func getMetaSpan(): Option<ISpan> {
        return META_SPAN.get()
    }
    public override func setMetaSpan(span: ISpan): Unit {
        META_SPAN.set(span)
    }
    public override func isClosed(): Bool {
        return true
    }

    public static func finish(segmentId: String) {
        //清理对象
        SAMPLER_DATA_FLAG.set(None)
        SAMPLER_FLAG.set(None)
        Consts.SEQUENCE.remove(segmentId)
        Consts.EXCEPTION_CACHE.set(None)
        Consts.INDENT.remove(segmentId)
        Tracer.current().finish()
        Consts.SPAN_TIMESTAMP.remove(segmentId)
        META_SPAN.set(None)
    }

    public override func close(): Unit {
        logger.debug("scope is closed.")
    }
}
