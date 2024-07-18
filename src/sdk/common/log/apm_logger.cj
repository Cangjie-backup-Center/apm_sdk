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

package sdk.common.log

from std import log.*
from std import console.Console
from std import format.Formatter
from std import io.{OutputStream, StringWriter}
from std import time.{DateTime, TimeZone}
from std import sync.*
from std import fs.*
from std import os.getEnv
import sdk.common.util.{FileUtils, FileType}
from std import unicode.UnicodeExtension

public class LoggerFactory {
    public static func instance(name!: String = "LOGGER") {
        return ApmLogger(name)
    }
}
public class ApmLogger <: Logger {
    private static let LOG_LEVEL: String = "LOG_LEVEL"
    private static let LOG_TYPE: String = "LOG_TYPE"
    private let formatter: ApmLoggerRecordFormatter = ApmLoggerRecordFormatter()
    private var writter: StringWriter<OutputStream>
    private let mtx = ReentrantMutex()
    public init(name: String) {
        this.writter = StringWriter<OutputStream>(Console.stdOut)
        this.name = name
        this.name = name
        if (let Some(x) <- getEnv(this.name)) {
            setLevel(x)
        } else if (let Some(x) <- getEnv(LOG_LEVEL)) {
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
    public override func debug(msg: String): Unit {
        this.log(LogLevel.DEBUG, msg)
    }
    public override func info(msg: String): Unit {
        this.log(LogLevel.INFO, msg)
    }
    public override func trace(msg: String): Unit {
        this.log(LogLevel.TRACE, msg)
    }
    public override func error(msg: String): Unit {
        this.log(LogLevel.ERROR, msg)
    }
    public func error(msg: String, exception: Exception): Unit {
        this.level = LogLevel.ERROR
        this.log(LogLevel.ERROR, msg, exception)
    }
    public override func warn(msg: String): Unit {
        this.log(LogLevel.WARN, msg)
    }
    public override func log(level: LogLevel, msg: String): Unit {
        if (this.level.level() >= level.level()) {
            let record = ApmLoggerRecord(this.name, level, DateTime.now().inLocal(), msg)
            this.write(record)
        }
    }
    public func log(level: LogLevel, msg: String, exception: Exception): Unit {
        if (this.level.level() >= level.level()) {
            let record = ApmLoggerRecord(this.name, this.level, DateTime.now().inLocal(), msg, exception)
            this.write(record)
        }
    }
    public func write(record: ApmLoggerRecord) {
        synchronized(mtx) {
            if (let Some(x) <- getEnv(LOG_TYPE)) {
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
    public override func setOutput(out: OutputStream): Unit {
        this.writter = StringWriter<OutputStream>(out)
    }
    public mut override prop level: LogLevel {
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
        let build = StringBuilder()
        build.append("thread_id=")
        build.append(thread.id)
        if (!thread.name.isEmpty()) {
            build.append("; ")
            build.append("thread_name=")
            build.append(thread.name)
        }
        return build.toString()
    }
}
public class ApmLoggerRecordFormatter {
    private static let FIELD_SEPARATOR = '|'
    protected static let LINE_SEPARATOR = '\n'
    private static let INDENT_STEP = "\t"
    private static let MAX_CAUSE_DEPTH = 3

    public func format(record: ApmLoggerRecord): String {
        let build = StringBuilder()
        build.append(this.formateDatetime(record.time))
        build.append(FIELD_SEPARATOR)
        build.append(record.level.toString())
        build.append(FIELD_SEPARATOR)
        build.append(record.name.toString())
        build.append(FIELD_SEPARATOR)
        build.append(record.threadName)
        build.append(FIELD_SEPARATOR)
        build.append(record.message)
        if (let Some(ex) <- record.exception) {
            formatException(build, ex)
        }
        build.append(LINE_SEPARATOR)
        return build.toString()
    }
    public func formateDatetime(time: DateTime): String {
        let milliseconds = time.nanosecond / (1000 * 1000)
        return time.year.format("04") + "-" + time.monthValue.format("02") + "-" + time.dayOfMonth.format("02") + " " +
            time.hour.format("02") + ":" + time.minute.format("02") + ":" + time.second.format("02") + "." +
            milliseconds.format("03")
    }
    public func formatException(builder: StringBuilder, exception: Exception) {
        builder.append(exception.toString())
        builder.append(LINE_SEPARATOR)
        builder.append(" detail stack traces: ")
        builder.append(LINE_SEPARATOR)
        let stacks = exception.getStackTrace()
        for (stack in stacks) {
            builder.append(INDENT_STEP)
            builder.append("at ")
            builder.append(stack.declaringClass)
            builder.append(".")
            builder.append(stack.methodName)
            builder.append("(")
            builder.append(stack.fileName)
            builder.append(":")
            builder.append(stack.lineNumber)
            builder.append(")")
            builder.append(LINE_SEPARATOR)
        }
        if (let Some(causeEmbbed) <- exception as CauseEmbedded) {
            if (let Some(innerCause) <- causeEmbbed.getCause()) {
                if (refEq(innerCause, exception)) {
                    return
                }

                let depth = AtomicInt64(0)
                appendCause(builder, INDENT_STEP, depth, causeEmbbed)
            }
        }
    }
    public static func appendCause(
        builder: StringBuilder,
        indent: String,
        depth: AtomicInt64,
        causeEmbbed: CauseEmbedded
    ): Unit {
        if (let Some(cause) <- causeEmbbed.getCause()) {
            depth.fetchAdd(1)
            if (depth.load() > MAX_CAUSE_DEPTH) {
                // 避免无限循环
                return
            }

            builder.append(LINE_SEPARATOR)
            builder.append(indent + "Cause: " + cause.toString())
            builder.append(LINE_SEPARATOR)
            builder.append("${indent}Detail stack traces:")
            builder.append(LINE_SEPARATOR)

            let traces = cause.getStackTrace()
            for (trace in traces) {
                builder.append(indent + INDENT_STEP)
                builder.append(
                    "at " + trace.declaringClass + "." + trace.methodName + "(" + trace.fileName + ":" +
                        "${trace.lineNumber}" + ")"
                )
                builder.append(LINE_SEPARATOR)
            }

            if (let Some(causeEmbbed) <- cause as CauseEmbedded) {
                if (let Some(innerCause) <- causeEmbbed.getCause()) {
                    if (refEq(innerCause, cause)) {
                        return
                    }

                    appendCause(builder, indent + INDENT_STEP, depth, causeEmbbed)
                }
            }
        }
    }
}
public interface CauseEmbedded {
    func getCause(): ?Exception
}
