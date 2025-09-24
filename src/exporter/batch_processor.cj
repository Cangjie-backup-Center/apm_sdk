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

import apm_sdk.api.trace.IProcessor
import apm_sdk.api.trace.IExporter
import std.collection.concurrent.{ArrayBlockingQueue, LinkedBlockingQueue}
import std.sync.{AtomicInt64, AtomicBool, AtomicOptionReference}
import std.collection.ArrayList
import apm_sdk.sdk.common.util.CommonUtils
import std.time.*
import apm_sdk.api.metric.*
import apm_sdk.api.trace.*
import std.math.*
import apm_sdk.sdk.common.log.LoggerFactory
import stdx.log.LogLevel
import apm_sdk.api.resource.Attributes

public class BatchProcessor <: IProcessor {
    private static let logger = LoggerFactory.instance(name: "exporter.FileExporter")
    private let worker: IWorker
    public init(
        exporter: IExporter,
        meterProvider: AbstractMeterProvider,
        scheduleDelayNanos: Int64,
        maxQueueSize: Int64,
        maxExportBatchSize: Int64,
        exporterTimeoutNanos: Int64
    ) {
        this.worker = Worker(
            meterProvider,
            exporter,
            scheduleDelayNanos,
            maxExportBatchSize,
            exporterTimeoutNanos,
            ArrayBlockingQueue<ITracer>(maxQueueSize)
        )
        //初始化启动消费线程
        this.worker.run()
    }
    public override func process(trace: ITracer): Bool {
        return this.worker.addTrace(trace)
    }

    public override func shutdown(): Bool {
        return worker.shutdown()
    }
    public override func forceFlush(): Bool {
        return worker.forceFlush()
    }
    public override func toString(): String {
        "BatchProcessor"
    }
    public static func builder(exporter: IExporter, meterProvider: AbstractMeterProvider): BatchProcessorBuilder {
        return BatchProcessorBuilder(exporter, meterProvider)
    }
}

public class Worker <: AbstractWorkerBase {
    private let droppedAttrs = Attributes.of("processorType", "BatchProcessor").addBool("dropped", true)
    private let exportedAttrs = Attributes.of("processorType", "BatchProcessor").addBool("dropped", false)
    private var processedCounter: ILongCounter
    private let exporter: IExporter
    private let scheduleDelayNanos: Int64
    private let exporterTimeoutNanos: Int64
    private let queue: ArrayBlockingQueue<ITracer>
    private let signal: LinkedBlockingQueue<Bool>
    private let needed: AtomicInt64
    private let batch: ArrayList<ITracer>
    private let continueWork: AtomicBool
    private var nextExportTime: Int64 = 0
    private let maxExportBatchSize: Int64
    private let flushRequested: AtomicOptionReference<Worker>
    private static let logger = LoggerFactory.instance(name: "exporter.BatchProcessor.Worker")
    public init(
        meterProvider: AbstractMeterProvider,
        exporter: IExporter,
        scheduleDelayNanos: Int64,
        maxExportBatchSize: Int64,
        exporterTimeoutNanos: Int64,
        queue: ArrayBlockingQueue<ITracer>
    ) {
        super(meterProvider)
        this.exporter = exporter
        this.scheduleDelayNanos = scheduleDelayNanos
        this.exporterTimeoutNanos = exporterTimeoutNanos
        this.queue = queue
        this.signal = LinkedBlockingQueue<Bool>(1)
        this.needed = AtomicInt64(Int64.Max)
        this.batch = ArrayList<ITracer>(maxExportBatchSize)
        this.continueWork = AtomicBool(true)
        this.flushRequested = AtomicOptionReference<Worker>()
        this.maxExportBatchSize = maxExportBatchSize
        super
            .meter
            .gaugeBuilder(MetricConst.TRACE_QUEUE_SIZE.key)
            .ofLongs()
            .setDescription(MetricConst.TRACE_QUEUE_SIZE.desc)
            .setUnit(MetricConst.TRACE_QUEUE_SIZE.unit)
            .callback({
                measurement => measurement.record(
                    queue.size,
                    Attributes.of("processorType", "BatchProcessor")
                )
            })
        this.processedCounter = super
            .meter
            .counterBuilder(MetricConst.TRACE_PROCESSED_SEGMENT.key)
            .setUnit(MetricConst.TRACE_PROCESSED_SEGMENT.unit)
            .setDescription(MetricConst.TRACE_PROCESSED_SEGMENT.desc)
            .build()
    }
    public override func shutdown(): Bool {
        if (let Some(v) <- future) {
            v.cancel()
        }
        this.forceFlush()
        this.continueWork.store(false)
        return exporter.shutdown()
    }

    public override func forceFlush(): Bool {
        if (this.flushRequested.compareAndSwap(None, this)) {
            this.signal.add(true);
        }
        return true
    }
    public override func addTrace(tracer: ITracer): Bool {
        if (!this.queue.tryAdd(tracer)) {
            //上报失败入队次数指标
            logger.warn("trace enqueue fail. size=${this.queue.size}")
            this.processedCounter.add(1, this.droppedAttrs);
        } else if (this.queue.size >= this.needed.load()) {
            this.signal.add(true)
        }
        return true
    }
    private var future: ?Future<Unit> = None
    public override func run(): Unit {
        let f = spawn {
            =>
            Thread.currentThread.name = "batchProcessor_worker_thread"
            logger.info("trace [BatchProcessor] start.")
            this.nextExportTime = CommonUtils.nano() + this.scheduleDelayNanos
            while (this.continueWork.load()) {
                if (!flushRequested.load().isNone()) {
                    logger.info("trace flush start.")
                    this.flush()
                }
                let limit = this.maxExportBatchSize - this.batch.size
                for (x in (0..limit)) {
                    if (let Some(v) <- this.queue.tryRemove()) {
                        this.batch.add(v)
                        logger.debug("batch append start data size=${batch.size}")
                    }
                }
                //批量提交数量达到最大值 或 下一次提交时间到期
                if (this.batch.size >= this.maxExportBatchSize || CommonUtils.nano() >= this.nextExportTime) {
                    this.exportCurrentBatch()
                    this.nextExportTime = CommonUtils.nano() + this.scheduleDelayNanos
                }
                if (this.queue.size == 0) {
                    try {
                        let pollWaitTime = this.nextExportTime - CommonUtils.nano()
                        if (pollWaitTime > 0) {
                            this.needed.store(this.maxExportBatchSize - this.batch.size)
                            //线程等待下一次
                            this.signal.remove(pollWaitTime * Duration.nanosecond)
                            this.needed.store(Int64.Max)
                        }
                    } catch (ex: Exception) {
                        //todo:记录异常信息
                        logger.error("worker process error.", ex)
                        return
                    }
                }
            }
        }
        future = f
    }
    private func flush() {
        var toFlush = this.queue.size
        while (toFlush > 0) {
            let tracer = queue.remove()
            this.batch.add(tracer)
            toFlush--
            if (this.batch.size >= this.maxExportBatchSize) {
                this.exportCurrentBatch()
            }
        }
        this.exportCurrentBatch()
        let request = flushRequested.load()
        if (!request.isNone()) {
            flushRequested.store(None)
        }
    }

    private func exportCurrentBatch() {
        if (!this.batch.isEmpty()) {
            try {
                logger.debug("batch data start export.")
                this.exporter.export(batch)
                this.processedCounter.add(this.batch.size, this.exportedAttrs);
            } finally {
                batch.clear()
            }
        }
    }
}

public class BatchProcessorBuilder {
    private var meterProvider: AbstractMeterProvider
    private var exporter: IExporter
    private var scheduleDelayNanos: Int64 = 5000
    private var maxQueueSize: Int64 = 2048
    private var maxExportBatchSize: Int64 = 1
    private var exporterTimeoutNanos: Int64 = 30000

    public init(exporter: IExporter, meterProvider: AbstractMeterProvider) {
        this.exporter = exporter
        this.meterProvider = meterProvider
    }
    public func setMaxQueueSize(maxQueueSize: Int64) {
        this.maxQueueSize = maxQueueSize
        return this;
    }
    public func setMaxExportBatchSize(maxExportBatchSize: Int64) {
        this.maxExportBatchSize = maxExportBatchSize
        return this;
    }
    public func setScheduleDelayNanos(scheduleDelayNanos: Int64) {
        this.scheduleDelayNanos = scheduleDelayNanos
        return this;
    }
    public func setExporterTimeoutNanos(exporterTimeoutNanos: Int64) {
        this.exporterTimeoutNanos = exporterTimeoutNanos
        return this;
    }
    public func build() {
        return BatchProcessor(
            this.exporter,
            this.meterProvider,
            this.scheduleDelayNanos,
            this.maxQueueSize,
            this.maxExportBatchSize,
            this.exporterTimeoutNanos
        )
    }
}
