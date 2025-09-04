package silo_demo_2024.dish.controller

internal import apm_sdk.api.trace.{IScope, ITracer, TraceHolder}
internal import apm_sdk.api.trace.enums.*
internal import silo_demo_2024.config.TelemetryConfig
internal import apm_sdk.api.trace.{Context as TraceContext}
internal import stdx.net.http.HttpHeaders
internal import apm_sdk.sdk.OpenTelemetry