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

package apm_sdk.api.resource.enums

public enum ResourceAttributes {
    BROWSER_BRANDS
    | BROWSER_PLATFORM
    | SERVICE
    | SERVICE_VERSION
    | SERVICE_INSTANCE
    | HOST_NAME
    | PROCESS_PID
    | AGENT_PID
    | TELEMETRY_SDK_LANGUAGE
    | TELEMETRY_SDK_NAME
    | TELEMETRY_SDK_VERSION
    | SOURCE

    public func value(): String {
        match (this) {
            case BROWSER_BRANDS => return "browser.brands"
            case BROWSER_PLATFORM => return "browser.platform"
            case SERVICE => return "service"
            case SERVICE_VERSION => return "service.version"
            case SERVICE_INSTANCE => return "service.instance"
            case HOST_NAME => return "host.name"
            case PROCESS_PID => return "process.pid"
            case AGENT_PID => return "agent.pid"
            case TELEMETRY_SDK_LANGUAGE => return "language"
            case TELEMETRY_SDK_NAME => return "agentName"
            case TELEMETRY_SDK_VERSION => return "agent.version"
            case SOURCE => return "source"
        }
    }
}
