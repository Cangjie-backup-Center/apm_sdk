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

package apm_sdk.exporter.metric

import apm_sdk.api.metric.*
import apm_sdk.api.metric.MetricData
import apm_sdk.exporter.IWorker
import std.sync.AtomicBool
import std.sync.*
import std.time.*
import apm_sdk.sdk.common.log.ApmLogger
import stdx.log.LogLevel
import std.collection.concurrent.ConcurrentHashMap
import apm_sdk.sdk.common.consts.Consts
import apm_sdk.exporter.AbstractWorkerBase
import std.math.numeric.Decimal
import std.math.ceil

public class MetricReader <: AbstractMetricReader {
    private let worker: IWorker
    private let exporter: IMetricExporter
    private let interval: Int64
    private static let PROCESSED = AtomicBool(false)
    private static let logger = ApmLogger("exporter.metric.MetricReader")
    public init(exporter: IMetricExporter, interval: Int64) {
        this.exporter = exporter
        this.interval = interval
        this.worker = Worker(MERTRICS, exporter, interval)
    }
    public func process(): Bool {
        if (PROCESSED.compareAndSwap(false, true)) {
            worker.run()
            return true
        }
        return false
    }
    public func shutdown(): Bool {
        return worker.shutdown()
    }
    public static func builder(exporter: IMetricExporter): MetricReaderBuilder {
        return MetricReaderBuilder(exporter)
    }
}

public class Worker <: IWorker {
    private static let logger = ApmLogger("exporter.metric.Worker")
    private let exportAvailable: AtomicBool
    private let exporter: IMetricExporter
    private let interval: Int64
    private let map: ConcurrentHashMap<String, MetricData>
    public init(map: ConcurrentHashMap<String, MetricData>, exporter: IMetricExporter, interval: Int64) {
        exportAvailable = AtomicBool(true)
        this.map = map
        this.interval = interval
        this.exporter = exporter
    }
    private var future: ?Future<Unit> = None
    public override func run(): Unit {
        let f = spawn {
            =>
            Thread.currentThread.name = "metricReader_worker_thread"
            logger.info("metric [MetricReader] start.")
            while (true) {
                if (exportAvailable.compareAndSwap(true, false)) {
                    try {
                        if (Thread.currentThread.hasPendingCancellation) {
                            logger.warn("woker cancelled.")
                            return
                        }
                        if (map.isEmpty()) {
                            logger.debug("metric reader start export. metric is empty.")
                            this.exportAvailable.store(true);
                        } else {
                            logger.debug("metric reader start export. metric size =${map.size}")
                            requestCalculate(interval)
                            if (exporter.export(map)) {
                                this.exportAvailable.store(true);
                            }
                        }
                    } catch (ex: Exception) {
                        //todo:记录异常信息
                        logger.error("metric reader worker error.", ex)
                        this.exportAvailable.store(true);
                    } finally {
                        sleep(interval * Duration.millisecond)
                    }
                } else {
                    sleep(interval * Duration.millisecond)
                    //上报超时忽略上报
                    logger.debug("the previous reader not over ignore.")
                }
            }
        }
        future = f
    }

    private func requestCalculate(interval: Int64) {
        let rps = ceil(Decimal(AbstractWorkerBase.RPS.sumThenReset()).toFloat64() / Decimal(interval / 1000).toFloat64())

        AbstractWorkerBase.RPS_PER_SECOND.add(Decimal(rps).toInt64())

        let tps = ceil(Decimal(AbstractWorkerBase.TPS.sumThenReset()).toFloat64() / Decimal(interval / 1000).toFloat64())

        AbstractWorkerBase.TSP_PER_SECOND.add(Decimal(tps).toInt64())
    }

    public override func shutdown(): Bool {
        if (let Some(v) <- future) {
            v.cancel()
            logger.info("metric reader worker shutdown success.")
        }
        exporter.shutdown()
    }
}

public class MetricReaderBuilder {
    private var interval: Int64 = 2000
    private let exporter: IMetricExporter
    public init(exporter: IMetricExporter) {
        this.exporter = exporter
    }
    public func setInterval(interval: Int64) {
        this.interval = interval
        return this
    }
    public func build() {
        return MetricReader(exporter, interval)
    }
}
