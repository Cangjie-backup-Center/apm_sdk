/*
 * 宏采集trace需要引入该文件
 */
package basic_example.trace

import basic_example.config.TelemetryConfig
import apm_sdk.sdk.OpenTelemetry
import apm_sdk.sdk.trace.*
import apm_sdk.api.trace.enums.*
import apm_sdk.api.trace.IScope
import apm_sdk.macros.*
//避免与宏@Context冲突
import apm_sdk.api.trace.{TraceHolder, ITracer, Context as TraceContext}
