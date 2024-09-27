/*
 * 宏采集trace需要引入该文件
 */
package trace

import config.TelemetryConfig
from apm_sdk import sdk.OpenTelemetry
from apm_sdk import sdk.trace.*
from apm_sdk import api.trace.enums.*
from apm_sdk import api.trace.IScope
from apm_sdk import macros.*
//避免与宏@Context冲突
from apm_sdk import api.trace.{TraceHolder, ITracer, Context as TraceContext}
