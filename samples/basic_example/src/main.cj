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

import metric.Metric
import trace.TraceMacros
from std import sync.sleep
from std import time.{Duration, DurationExtension}
from apm_sdk import sdk.trace.samplers.*
from std import os.*
from apm_sdk import sdk.common.consts.Consts
from apm_sdk import sdk.common.log.ApmLogger
from std import os.getEnv

main(): Unit {
    //metric
    //Metric().start()
    //trace
     for (x in 0..1) {
        //默认调用宏实现，可选普通实现
        TraceMacros().start()
        println("=======================================${x}")
    } 
    sleep(30 * Duration.second)
}
