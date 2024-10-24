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

package exporter

public open class WgExporter {
    private static let logger = LoggerFactory.instance(name: "exporter.BaseExporter")
    private let schemaUrl: String
    protected let startTime: Int64
    protected var optionInstanceId: ?String = None
    private static let REGISTERED = AtomicBool(false)
    private static let UNREGISTERED = AtomicBool(false)
    private static let INSTANCE = AtomicOptionReference<WgExporter>()
    public static func getInstance(): WgExporter {
        var wgExporter = INSTANCE.load()
        if (let Some(v) <- wgExporter) {
            return v
        }
        wgExporter = WgExporter()
        if (INSTANCE.compareAndSwap(None, wgExporter)) {
            return wgExporter.getOrThrow()
        }
        throw UnsupportedException("get instance error.")
    }
    private init() {
        let resource = Consts.getResource()
        this.schemaUrl = resource.getAttributes().get(Consts.WEBGATE_HOST, "http://127.0.0.1:6109")
        this.startTime = CommonUtils.timestamp()
        if (!REGISTERED.compareAndSwap(false, true)) {
            return
        }
        let common = Consts.PRODUCT.addString(Consts.WAS_TYPE, "silo").addInt(
            Consts.START_TIME,
            startTime
        )
        let instance = common.addString(Consts.AGENT_NAME, "${CommonUtils.systemIp()}_silo").addString(
            Consts.AGENT_PATH, "/").addString(Consts.AGENT_VERSION, "1.0.0").addAll(resource.getAttributes()).toString()
        let id = FileUtils.readOrWrite(
            FileType.RESOURCE,
            {
                instanceId => HttpClient.post(
                    "${schemaUrl}/instances/register/${instanceId}",
                    body: instance
                )
            },
            {
                 => HttpClient.post("${schemaUrl}/instances/register", body: instance).get("data").getOrThrow().asObject(
                    ).get(Consts.INSTNACE_ID).getOrThrow().asString().toString()
            }
        )
        this.optionInstanceId = id
        //异步任务定期上报心跳 /instances/heartbeat/{instanceId}
        spawn {
             => while (true) {
                Thread.currentThread.name = "http_heartbeat_thread"
                logger.info("instance [heartbeat] start.")
                let heart = common.toString()
                try {
                    //心跳上报 
                    HttpClient.post("${schemaUrl}/instances/heartbeat/${id}", body: heart)
                } catch (e: Exception) {
                    logger.error("instance ${id} heartbeat error.", e)
                    sleep(4 * Duration.millisecond)
                } finally {
                    sleep(1 * Duration.millisecond)
                }
            }
        }
    }
    public prop instanceId: String {
        get() {
            return this.optionInstanceId.getOrThrow()
        }
    }
    public prop host: String {
        get() {
            return this.schemaUrl
        }
    }
    protected func unregister(): Bool {
        if (!UNREGISTERED.compareAndSwap(false, true)) {
            return false
        }
        let common = Consts.PRODUCT.addInt(Consts.START_TIME, this.startTime).addInt(
            Consts.END_TIME,
            CommonUtils.timestamp()
        )
        FileUtils.read(
            FileType.RESOURCE,
            {
                instanceId => HttpClient.put("${schemaUrl}/instances/unregister/${instanceId}", body: common.toString())
            }
        )
        return true
    }
}
