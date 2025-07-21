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

package apm_sdk.exporter

import apm_sdk.api.resource.enums.ResourceAttributes
import apm_sdk.sdk.common.log.*
import apm_sdk.sdk.common.consts.Consts
import apm_sdk.sdk.common.util.*
import std.sync.*

public open class WgExporter {
    private static let logger = LoggerFactory.instance(name: "exporter.WgExporter")
    private let webgate: String
    protected let startTime: String
    protected var optionInstanceId: ?String = None
    private static let REGISTERED = AtomicBool(false)
    private static let UNREGISTERED = AtomicBool(false)
    private static let INSTANCE = AtomicOptionReference<WgExporter>()
    public static func getInstance(webgate: String): WgExporter {
        var wgExporter = INSTANCE.load()
        if (let Some(v) <- wgExporter) {
            return v
        }
        wgExporter = WgExporter(webgate)
        if (INSTANCE.compareAndSwap(None, wgExporter)) {
            return wgExporter.getOrThrow()
        }
        throw UnsupportedException("get instance error.")
    }
    private init(webgate: String) {
        let resource = Consts.getResource()
        resource.getAttributes().addString(
            ResourceAttributes.AGENT_PID.value(),
            CommonUtils.processId()
        )
        this.webgate = webgate
        this.startTime = CommonUtils.timestamp().toString()
        if (!REGISTERED.compareAndSwap(false, true)) {
            return
        }
        let common = Consts.PRODUCT.addString(Consts.START_TIME, this.startTime).addString(Consts.WAS_TYPE, "silo")
        let instance = common
            .addString(Consts.AGENT_PATH, "/")
            .addString(Consts.VERSION, "0.45.2")
            .addAll(resource.getAttributes())
            .toString()
        logger.info("webgate ${instance} start register.")
        let id = FileUtils.readOrWrite(
            FileType.RESOURCE,
            {
                instanceId =>
                HttpClient.post(
                    "${webgate}/instances/register/${instanceId}",
                    body: instance
                )
                logger.info("webgate instance ${instanceId}  online success.")
            },
            {
                =>
                var register = HttpClient.post("${webgate}/instances/register", body: instance)
                var data = register.get("data")
                if ("Some(null)" != data.toString()) {
                    var instanceId = data
                        .getOrThrow()
                        .asObject()
                        .get(Consts.INSTNACE_ID)
                        .getOrThrow()
                        .asString()
                        .getValue()
                    logger.info("webgate instance ${instanceId}  register success.")
                    return instanceId
                }
                throw Exception(
                    "webgate instance register error  ${register.get("error").getOrThrow().asString().getValue()}")
            }
        )
        this.optionInstanceId = id
        //异步任务定期上报心跳 /instances/heartbeat/{instanceId}
        spawn {
            => while (true) {
                Thread.currentThread.name = "http_heartbeat_thread"
                let heart = common.toString()
                try {
                    //心跳上报 
                    var heartbeat = HttpClient.post("${webgate}/instances/heartbeat/${id}", body: heart)
                    logger.info(
                        "webgate instance ${id} heartbeat ${heartbeat.get("status").getOrThrow().asString().getValue()}.")
                } catch (e: Exception) {
                    logger.error("webgate instance ${id} heartbeat error.", e)
                    sleep(3 * Duration.second)
                } finally {
                    sleep(5 * Duration.second)
                }
            }
        }
    }
    public prop instanceId: ?String {
        get() {
            return this.optionInstanceId;
        }
    }
    public prop apiHost: String {
        get() {
            return this.webgate
        }
    }
    protected func unregister(): Bool {
        if (!UNREGISTERED.compareAndSwap(false, true)) {
            return false
        }
        logger.info("webgate instance ${instanceId} start unregister.")
        let common = Consts.PRODUCT.addString(Consts.START_TIME, this.startTime)
        FileUtils.read(
            FileType.RESOURCE,
            {
                instanceId =>
                var unregister = HttpClient.put(
                    "${webgate}/instances/unregister/${instanceId}",
                    body: common.toString()
                )
                logger.info("webgate instance ${instanceId} unregister complate ${unregister}.")
            }
        )
        return true
    }
}
