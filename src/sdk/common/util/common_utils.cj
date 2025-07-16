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

package sdk.common.util

from std import sync.*
from std import convert.*
from std import collection.*
from encoding import hex.toHexString
from std import time.*
from std import os.posix.getpid
from std import log.LogLevel
from std import os.getEnv
from crypto import crypto.SecureRandom
from std import fs.*
from std import io.{OutputStream, StringWriter}
from std import collection.concurrent.ConcurrentHashMap
import sdk.common.exception.CauseEmbedded

public open class CommonUtils {
    public static let FIELD_SEPARATOR = ' '
    public static let LINE_SEPARATOR = '\n'
    public static let INDENT_STEP = "\t"
    public static let MAX_CAUSE_DEPTH = 3
    private static let START: Int32 = 100000
    private static let RANDOM_LENGTH: Int64 = 10
    private static let RANDOM_MAX: UInt64 = 9999999999
    private static let END: Int32 = 999999
    private static let TRACE_ATOMIC: AtomicInt32
    private static let SPAN_ATOMIC: AtomicInt32
    private static let RANDOM: SecureRandom
    private static let IP_ADDRESS: String
    private static let ADDRESS_ENV: String = "IP_ADDRESS"
    public static let SPAN_INCETMENT: ThreadLocal<AtomicInt64> = ThreadLocal<AtomicInt64>()
    static init() {
        RANDOM = SecureRandom()
        IP_ADDRESS = systemIp()
        TRACE_ATOMIC = AtomicInt32(START)
        SPAN_ATOMIC = AtomicInt32(START)
    }
    /*
     * 获取32位ID
       @param ip IP 地址
     */
    public static func globale32Id(): String {
        if (IP_ADDRESS.size <= 0) {
            return Option<String>.None.getOrThrow()
        }
        let builder: StringBuilder = StringBuilder(4)
        let ips: Array<String> = IP_ADDRESS.split(".")
        let byteIp: ArrayList<Byte> = ArrayList<Byte>()
        for (ip in ips) {
            byteIp.append(UInt8.parse(ip))
        }
        //ip16进制值,8位
        builder.append(toHexString(byteIp.toArray()));
        //13位
        builder.append(timestamp());
        //6位
        builder.append(nextNumber(TRACE_ATOMIC, START, END));
        //5位
        var pid: String = processId();
        if (pid.size < 5) {
            for (i in (0..(5 - pid.size))) {
                pid += "x"
            }
        } else if (pid.size > 5) {
            pid = pid[0..5]
        }

        builder.append(pid);
        return builder.toString()
    }

    public static func emptyId(): String {
        return "0000000000000000";
    }

    public static func empty16Id(): String {
        return "${emptyId()}_${globale16Id(true)}"
    }

    private static func globale16Id(empty: Bool): String {
        if (empty) {
            return "-1"
        }
        return SPAN_INCETMENT.get().getOrThrow().fetchAdd(1).toString()
    }
    /*
     * 获取16位ID
     */
    public static func globale16Id(): String {
        let builder: StringBuilder = StringBuilder(2)
        var value = RANDOM.nextUInt64(RANDOM_MAX).toString()
        if (value.size < RANDOM_LENGTH) {
            var suffix = ""
            for (i in 0..RANDOM_LENGTH - value.size) {
                suffix += "0"
            }
            value = value + suffix
        }
        //10位
        builder.append(value)
        //6位
        builder.append(nextNumber(SPAN_ATOMIC, START, END))
        builder.append("_")
        builder.append(globale16Id(false))
        return builder.toString()
    }
    /* 
       进程ID
     */
    public static func processId(): String {
        return getpid().toString();
    }
    /* 
       下一个自增编号
     */
    public static func nextNumber(atomic: AtomicInt32, start: Int32, end: Int32): Int32 {
        atomic.compareAndSwap(end + 1, start);
        return atomic.fetchAdd(1);
    }
    /* 
       纳秒时间字符串
     */
    public static func nano(duration: Duration): String {
        var format = "yyyy-MM-dd HH:mm:ss.SSS"
        return DateTime.fromUnixTimeStamp(duration).inTimeZone(TimeZone.Local).toString(format)
    }
    /* 
       纳秒时间字符串
     */
    public static func nanoString(duration: Duration): String {
        var format = "yyyy-MM-dd HH:mm:ss.SSS"
        return DateTime.fromUnixTimeStamp(duration).inTimeZone(TimeZone.Local).toUnixTimeStamp().toNanoseconds().
            toString()
    }
    /* 
       当前时间字符串
     */
    public static func date(format: String): String {
        let duration = DateTime.now().toUnixTimeStamp()
        return DateTime.fromUnixTimeStamp(duration).inTimeZone(TimeZone.Local).toString(format)
    }
    /* 
       当前时间戳
     */
    public static func unixTimeStamp(): Duration {
        return DateTime.now().toUnixTimeStamp()
    }

    public static func now(): DateTime {
        return DateTime.now()
    }

    public static func subtraction(milliseconds: Int64, time: DateTime): Int64 {
        return time.addNanoseconds(-RANDOM.nextInt64(milliseconds) * 1000000).toUnixTimeStamp().toMilliseconds()
    }

    /* 
       当前时间戳(秒)
     */
    public static func timestampSeconds(): Int64 {
        return DateTime.now().toUnixTimeStamp().toSeconds()
    }
    /* 
       当前时间戳(豪秒)
     */
    public static func timestamp(): Int64 {
        return DateTime.now().toUnixTimeStamp().toMilliseconds()
    }
    /* 
       当前时间戳(纳秒)
     */
    public static func nano(): Int64 {
        return DateTime.now().toUnixTimeStamp().toNanoseconds()
    }

    public static func join(array: Array<String>, split!: String = "-"): String {
        let builder = StringBuilder()
        for (x in (0..array.size)) {
            builder.append(array[x])
            if (x != array.size - 1) {
                builder.append(split)
            }
        }
        return builder.toString()
    }

    public static func join(map: HashMap<String, String>, split!: String = ","): String {
        let builder = StringBuilder()
        var len = 0
        for ((k, v) in map) {
            len++
            builder.append(k)
            builder.append("=")
            builder.append(v)
            if (len < map.size) {
                builder.append(split)
            }
        }
        return builder.toString()
    }

    public static func generateTraceKey(traces: Array<StackTraceElement>, index: Int64): String {
        return "${traces[index].declaringClass}.${traces[index].methodName}"
    }

    public static func max(v: ArrayList<Int32>): Int32 {
        if (v.size <= 0) {
            return 0
        }
        var max = v[0]
        for (i in 0..v.size) {
            if (v[i] > max) {
                max = v[i]
            }
        }
        return max
    }
    public static func systemIp() {
        if (let Some(v) <- getEnv(ADDRESS_ENV)) {
            return v
        }
        let builder: StringBuilder = StringBuilder(4)
        for (x in 0..4) {
            builder.append(RANDOM.nextUInt16(256))
            if (x < 3) {
                builder.append(".")
            }
        }
        return builder.toString()
    }
    public static func toJson(json: String): Option<JsonValue> {
        try {
            return JsonValue.fromStr(json)
        } catch (e: JsonException) {
            return None
        }
    }
    public static func getStackTraces(exception: Exception, build!: ?StringBuilder = None): String {
        var builder: StringBuilder
        if (let Some(v) <- build) {
            builder = v
        } else {
            builder = StringBuilder()
        }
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
                    return builder.toString()
                }
                let depth = AtomicInt64(0)
                appendCause(builder, INDENT_STEP, depth, causeEmbbed)
            }
        }
        return builder.toString()
    }

    private static func appendCause(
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
            builder.append(indent + "cause: " + cause.toString())
            builder.append(LINE_SEPARATOR)
            builder.append("${indent}detail stack traces:")
            builder.append(LINE_SEPARATOR)

            let traces = cause.getStackTrace()
            for (trace in traces) {
                builder.append(indent)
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

                    appendCause(builder, indent, depth, causeEmbbed)
                }
            }
        }
    }

    public static func getStackTrace(exception: Exception): String {
        var builder = StringBuilder()
        let separator = "+::"
        let stacks = exception.getStackTrace()
        var num = 0
        for (stack in stacks) {
            num++
            builder.append("at ")
            builder.append(stack.declaringClass)
            builder.append(".")
            builder.append(stack.methodName)
            builder.append("(")
            builder.append(stack.fileName)
            builder.append(":")
            builder.append(stack.lineNumber)
            builder.append(")")
            if (num < stacks.size) {
                builder.append(separator)
            }
        }
        if (let Some(causeEmbbed) <- exception as CauseEmbedded) {
            if (let Some(innerCause) <- causeEmbbed.getCause()) {
                if (refEq(innerCause, exception)) {
                    return builder.toString()
                }
                let depth = AtomicInt64(0)
                appendCause(builder, depth, separator, causeEmbbed)
            }
        }
        return builder.toString()
    }

    private static func appendCause(
        builder: StringBuilder,
        depth: AtomicInt64,
        separator: String,
        causeEmbbed: CauseEmbedded
    ): Unit {
        if (let Some(cause) <- causeEmbbed.getCause()) {
            depth.fetchAdd(1)
            if (depth.load() > MAX_CAUSE_DEPTH) {
                // 避免无限循环
                return
            }
            let traces = cause.getStackTrace()
            var num = 0
            for (trace in traces) {
                num++
                builder.append(
                    "at " + trace.declaringClass + "." + trace.methodName + "(" + trace.fileName + ":" +
                        "${trace.lineNumber}" + ")"
                )
                if (num < traces.size) {
                    builder.append(separator)
                }
            }

            if (let Some(causeEmbbed) <- cause as CauseEmbedded) {
                if (let Some(innerCause) <- causeEmbbed.getCause()) {
                    if (refEq(innerCause, cause)) {
                        return
                    }
                    appendCause(builder, depth, separator, causeEmbbed)
                }
            }
        }
    }
}
