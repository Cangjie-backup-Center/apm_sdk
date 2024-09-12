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

package api.trace.enums

public enum RefType {
    // Map to the reference targeting the segment in another OS process.
    CrossProcess
    |
    // Map to the reference targeting the segment in the same process of the current one, just across thread.
    // This is only used when the coding language has the thread concept.
    CrossThread

    public func value(): String {
        match (this) {
            case CrossProcess => return "CrossProcess"
            case CrossThread => return "CrossThread"
        }
    }
}

public enum SpanLayer {
    // Unknown layer. Could be anything.
    Unknown
    |
    // A database layer, used in tracing the database client component.
    Database
    |
    // A RPC layer, used in both client and server sides of RPC component.
    RPCFramework
    |
    // HTTP is a more specific RPCFramework.
    Http
    |
    // A MQ layer, used in both producer and consuer sides of the MQ component.
    MQ
    |
    // A cache layer, used in tracing the cache client component.
    Cache

    public func value(): String {
        match (this) {
            case Unknown => return "PROCESS"
            case Database => return "Database"
            case RPCFramework => return "RPCFramework"
            case Http => return "Http"
            case MQ => return "MQ"
            case Cache => return "Cache"
        }
    }
}
