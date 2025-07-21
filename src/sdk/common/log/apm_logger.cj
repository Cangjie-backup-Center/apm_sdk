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

package apm_sdk.sdk.common.log

import stdx.log.LogLevel
import std.console.Console
import std.convert.*
import std.io.{OutputStream, StringWriter}
import std.time.{DateTime, TimeZone}
import std.sync.*
import std.fs.*
import std.env.*
import apm_sdk.sdk.common.util.{FileUtils, FileType, CommonUtils}
import std.unicode.*

public class LoggerFactory {
    public static func instance(name!: String = "LOGGER") {
        return ApmLogger(name)
    }
}

public class ApmLogger {
    private static let LOG_LEVEL: String = "LOG_LEVEL"
    private static let LOG_TYPE: String = "LOG_TYPE"
    private let formatter: ApmLoggerRecordFormatter = ApmLoggerRecordFormatter()
    private var writter: StringWriter<OutputStream>
    private let mtx = Mutex()
    public init(name: String) {
        this.writter = StringWriter<OutputStream>(getStdOut())
        this.name = name
        if (let Some(x) <- getVariable(LOG_LEVEL)) {
            setLevel(x)
        }
    }
    private func setLevel(x: String) {
        if (x.toUpper() == "ALL") {
            this.v = LogLevel.ALL
        } else if (x.toUpper() == "ERROR") {
            this.v = LogLevel.ERROR
        } else if (x.toUpper() == "TRACE") {
            this.v = LogLevel.TRACE
        } else if (x.toUpper() == "OFF") {
            this.v = LogLevel.OFF
        } else if (x.toUpper() == "ERROR") {
            this.v = LogLevel.ERROR
        } else if (x.toUpper() == "INFO") {
            this.v = LogLevel.INFO
        } else if (x.toUpper() == "DEBUG") {
            this.v = LogLevel.DEBUG
        }
    }
    private var v: LogLevel = LogLevel.INFO
    private var logName: String = "LOGGER"
    public func debug(msg: String): Unit {
        this.log(LogLevel.DEBUG, msg)
    }
    public func info(msg: String): Unit {
        this.log(LogLevel.INFO, msg)
    }
    public func trace(msg: String): Unit {
        this.log(LogLevel.TRACE, msg)
    }
    public func error(msg: String): Unit {
        this.log(LogLevel.ERROR, msg)
    }
    public func error(msg: String, exception: Exception): Unit {
        this.level = LogLevel.ERROR
        this.log(LogLevel.ERROR, msg, exception)
    }
    public func warn(msg: String): Unit {
        this.log(LogLevel.WARN, msg)
    }
    public func log(level: LogLevel, msg: String): Unit {
        if (this.level.value <= level.value) {
            let record = ApmLoggerRecord(this.name, level, DateTime.now().inLocal(), msg)
            this.write(record)
        }
    }
    public func log(level: LogLevel, msg: String, exception: Exception): Unit {
        if (this.level.value <= level.value) {
            let record = ApmLoggerRecord(this.name, this.level, DateTime.now().inLocal(), msg, exception)
            this.write(record)
        }
    }
    public func write(record: ApmLoggerRecord) {
        synchronized(mtx) {
            if (let Some(x) <- getVariable(LOG_TYPE)) {
                if (x.toUpper() == "FILE") {
                    FileUtils.rorate(
                        FileType.LOG,
                        callback: {
                            writter =>
                            writter.write(formatter.format(record))
                            writter.flush()
                        }
                    )
                }
                return
            }
            this.writter.write(formatter.format(record))
            this.writter.flush()
        }
    }

    public mut prop level: LogLevel {
        get() {
            v
        }
        set(value) {
            v = value
        }
    }
    public mut prop name: String {
        get() {
            logName
        }
        set(value) {
            logName = value
        }
    }
}

public class ApmLoggerRecord {
    protected let name: String
    private var logLevel: LogLevel = LogLevel.INFO
    protected mut prop level: LogLevel {
        get() {
            logLevel
        }
        set(value) {
            logLevel = value
        }
    }
    protected let threadName: String
    protected let time: DateTime
    protected let message: String
    protected var exception: ?Exception = None
    public init(name: String, level: LogLevel, time: DateTime, message: String) {
        this(name, level, time, message, Option<Exception>.None)
    }
    public init(name: String, level: LogLevel, time: DateTime, message: String, exception: ?Exception) {
        this.name = name
        this.threadName = getThreadName()
        this.time = time
        this.message = message
        this.exception = exception
        this.level = level
    }

    private static func getThreadName() {
        let thread = Thread.currentThread
        if (thread.name.isEmpty()) {
            thread.name = "cangjie-worker-thread"
        }
        return "[${thread.name}-${thread.id}]"
    }
}

public class ApmLoggerRecordFormatter {
    public func format(record: ApmLoggerRecord): String {
        let build = StringBuilder()
        build.append(this.formateDatetime(record.time))
        build.append(CommonUtils.FIELD_SEPARATOR)
        build.append(record.level.toString())
        build.append(CommonUtils.FIELD_SEPARATOR)
        build.append(record.threadName)
        build.append(CommonUtils.FIELD_SEPARATOR)
        build.append(record.name.toString())
        build.append(CommonUtils.FIELD_SEPARATOR)
        build.append(record.message)
        if (let Some(ex) <- record.exception) {
            CommonUtils.getStackTraces(ex, build: build)
        }
        build.append(CommonUtils.LINE_SEPARATOR)
        return build.toString()
    }
    public func formateDatetime(time: DateTime): String {
        let milliseconds = time.nanosecond / (1000 * 1000)

        return time.year.format("04") + "-" + time.month.toInteger().format("02") + "-" + time.dayOfMonth.format("02") +
            " " + time.hour.format("02") + ":" + time.minute.format("02") + ":" + time.second.format("02") + "." +
            milliseconds.format("03")
    }
}
