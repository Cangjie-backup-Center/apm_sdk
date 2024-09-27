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

package sdk.common.config

from std import collection.*
from std import sync.AtomicOptionReference

public class CommonConfig <: ToString {
    private static let INSTANCE = AtomicOptionReference<CommonConfig>()
    public static func getInstance(): CommonConfig {
        var config: ?CommonConfig = INSTANCE.load()
        if (let Some(v) <- config) {
            return v
        }
        config = CommonConfig()
        if (INSTANCE.compareAndSwap(None, config)) {
            return config.getOrThrow()
        }
        throw UnsupportedException("get instance error.")
    }
    private var rate: Bool = true
    //30天
    private var maxDirectory: Int64 = 30
    private var stackPeriod: Int64 = 1000
    private var filePrefix: String = "./apm/"
    //10MB
    private var maxFileLength: Int64 = 10 * 1024 * 1024
    private var maxFiles: Int64 = 1
    private var maxStack: Int64 = 0
    private var spanLimit: Int64 = 300
    private var stackTimeout: Int64 = 5000
    public override func toString() {
        return "rate=${rateProp},maxDirectory=${maxDirectoryProp},stackPeriod=${stackPeriodProp},filePrefix=${filePrefixProp},maxFileLength=${maxFileLength}"
    }
    public mut prop spanLimitProp: Int64 {
        get() {
            spanLimit
        }
        set(v) {
            spanLimit = v
        }
    }
    public mut prop maxStackProp: Int64 {
        get() {
            maxStack
        }
        set(v) {
            maxStack = v
        }
    }
    public mut prop stackTimeoutProp: Int64 {
        get() {
            stackTimeout
        }
        set(v) {
            stackTimeout = v
        }
    }
    public mut prop maxDirectoryProp: Int64 {
        get() {
            maxDirectory
        }
        set(v) {
            maxDirectory = v
        }
    }
    public mut prop filePrefixProp: String {
        get() {
            filePrefix
        }
        set(v) {
            filePrefix = v
        }
    }
    public mut prop maxFileLengthProp: Int64 {
        get() {
            maxFileLength
        }
        set(v) {
            maxFileLength = v
        }
    }
    public mut prop maxFilesProp: Int64 {
        get() {
            maxFiles
        }
        set(v) {
            maxFiles = v
        }
    }
    protected mut prop rateProp: Bool {
        get() {
            rate
        }
        set(v) {
            rate = v
        }
    }
    public mut prop stackPeriodProp: Int64 {
        get() {
            stackPeriod
        }
        set(v) {
            stackPeriod = v
        }
    }
    public func getRate() {
        if (this.rateProp) {
            return "01"
        }
        return "00"
    }
    public static func builder(): TraceConfigBuilder {
        return TraceConfigBuilder()
    }
}
public sealed class TraceConfigBuilder {
    let config: CommonConfig
    public init() {
        config = CommonConfig.getInstance()
    }

    public func rate(rate: Bool) {
        config.rateProp = rate
        return this;
    }
    public func maxFileLength(maxFileLength: Int64) {
        config.maxFileLengthProp = maxFileLength
        return this;
    }
    public func stackTimeout(stackTimeout: Int64) {
        config.stackTimeoutProp = stackTimeout
        return this;
    }
    public func maxStack(maxStack: Int64) {
        config.maxStackProp = maxStack
        return this;
    }
    public func filePrefix(filePrefix: String) {
        config.filePrefixProp = filePrefix
        return this;
    }
    public func maxDirectory(maxDirectory: Int64) {
        config.maxDirectoryProp = maxDirectory
        return this;
    }
    public func maxFiles(maxFiles: Int64) {
        config.maxFilesProp = maxFiles
        return this;
    }
    public func spanLimit(spanLimit: Int64) {
        config.spanLimitProp = spanLimit
        return this;
    }
    public func build() {
        return config
    }
}
