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

package sdk.common.util

import sdk.common.config.CommonConfig
from compress import zlib.*
from std import sort.*
from std import regex.*

public class FileUtils {
    private static let FORMAT = "yyyy-MM-dd"
    private static let COMPRESS_SUBFIX = "gz"
    private static let MTX: ReentrantMutex
    private static var LAST_DATE = CommonUtils.date(FORMAT)
    private static let GROUP_NUM: ConcurrentHashMap<String, Int64>
    static init() {
        GROUP_NUM = ConcurrentHashMap<String, Int64>()
        MTX = ReentrantMutex()
    }
    public static func read(fileType: FileType, callback: (String) -> Unit): Unit {
        let config = CommonConfig.getInstance()
        let rootPath = Path(config.filePrefixProp)
        let filePath = rootPath.join("${fileType.value}.${fileType.suffix}")
        let instanceId = String.fromUtf8(File.readFrom(filePath))
        callback(instanceId)
    }

    public static func readOrWrite(fileType: FileType, upperCallback: (String) -> Unit, registerCallback: () -> String): Int64 {
        let config = CommonConfig.getInstance()
        let rootPath = Path(config.filePrefixProp)
        if (!Directory.exists(rootPath)) {
            Directory.create(rootPath, recursive: true)
        }
        let filePath = rootPath.join("${fileType.value}.${fileType.suffix}")
        synchronized(MTX) {
            if (File.exists(filePath)) {
                //返回文件内容
                let instanceId = String.fromUtf8(File.readFrom(filePath))
                //上线回调
                upperCallback(instanceId)
                return Int64.parse(instanceId)
            } else {
                //注册回调
                let instanceId = registerCallback()
                var v = Int64.parse(instanceId)
                var file = File(filePath, OpenOption.Create(true))
                try (writter = StringWriter<File>(file)) {
                    if (!writter.isClosed()) {
                        writter.write(v)
                        writter.flush()
                    }
                }
                return v
            }
        }
    }
    public static func rorate(fileType: FileType, callback!: ?(StringWriter<File>) -> Unit = None): File {
        let config = CommonConfig.getInstance()
        let prefixPath = Path(config.filePrefixProp)
        var rootPath = prefixPath.join(Path("${CommonUtils.date(FORMAT)}"))
        synchronized(MTX) {
            if (!Directory.exists(rootPath)) {
                Directory.create(rootPath, recursive: true)
            }
            let directories = Directory(prefixPath).directoryList()
            if (directories.size > config.maxDirectoryProp) {
                //最多保留文件夹数量限制
                let deletePath = directories.get(0).getOrThrow().path
                if (Directory.exists(deletePath)) {
                    //压缩可选
                    Directory.delete(deletePath, recursive: true)
                }
            }
        }
        let rootFiles = Directory(rootPath).fileList()
        let newArray = ArrayList<Int64>()
        for (x in rootFiles) {
            let regex = Regex("^${fileType.value}.*")
            if (x.path.extensionName != COMPRESS_SUBFIX &&
                !regex.matches(x.path.fileNameWithoutExtension.getOrThrow()).isNone()) {
                if (let Some(ext) <- x.path.fileNameWithoutExtension) {
                    newArray.append(Int64.parse(ext[ext.lastIndexOf("-").getOrThrow() + 1..ext.size]))
                }
            }
        }
        newArray.sort(stable: true)
        if (GROUP_NUM.get(fileType.value).isNone()) {
            var newNum: Int64 = 0
            if (!newArray.isEmpty()) {
                newNum = newArray[newArray.size - 1]
            }
            GROUP_NUM.putIfAbsent(fileType.value, newNum)
        }
        if (newArray.size >= config.maxFilesProp) {
            synchronized(MTX) {
                for (x in 0..newArray.size - config.maxFilesProp) {
                    //压缩文件
                    let dic = rootFiles.get(x).getOrThrow().path.directoryName.getOrThrow().toString()
                    let _path = Path("${dic}/${fileType.value}-${newArray[x]}.${fileType.suffix}")
                    compressFile(_path, _path.toString())
                    //删除文件
                    File.delete(_path)
                }
            }
        }

        if (CommonUtils.date(FORMAT) != LAST_DATE) {
            GROUP_NUM.put(fileType.value, 0)
        }
        //此处在大并发场景下rootPath还拼接的前一天，执行到此处日期已变为第二天，会导致把第二天的一次数据刷到前一天序号为0的文件内
        let fileName = rootPath.toString()
        let first = fileName.lastIndexOf("/").getOrThrow() + 1
        let newDate = fileName[first..first + LAST_DATE.size]
        if (CommonUtils.date(FORMAT) != newDate) {
            //二次刷新rootPath
            rootPath = prefixPath.join(Path("${CommonUtils.date(FORMAT)}"))
        }
        let filePath = rootPath.join(
            "${fileType.value}-${GROUP_NUM.get(fileType.value).getOrThrow()}.${fileType.suffix}")

        var file = File(filePath, OpenOption.CreateOrAppend)
        if (file.length >= config.maxFileLengthProp) {
            let path = file.info.path.fileNameWithoutExtension.getOrThrow()
            let option = path.lastIndexOf("-")
            var prefix = path
            if (let Some(start) <- option) {
                prefix = path[0..start]
                let subfix = path[start + 1..path.size]
                GROUP_NUM.put(fileType.value, Int64.parse(subfix) + 1)
            }
            let newfilePath = rootPath.join(
                Path("${prefix}-${GROUP_NUM.get(fileType.value).getOrThrow()}.${fileType.suffix}"))

            let fileName = rootPath.toString()
            let first = fileName.lastIndexOf("/").getOrThrow() + 1
            //创建新文件前赋值当前时间为上一个日期
            LAST_DATE = fileName[first..first + LAST_DATE.size]
            file.close()
            file = File(newfilePath, OpenOption.CreateOrAppend)
        }

        if (let Some(call) <- callback) {
            try (writter = StringWriter<File>(file)) {
                if (!writter.isClosed()) {
                    call(writter)
                }
            }
        }
        return file
    }

    public static func compressFile(srcPath: Path, destFileName: String): Int64 {
        var dest: String = destFileName
        if (!destFileName.endsWith(COMPRESS_SUBFIX)) {
            dest = destFileName + "." + COMPRESS_SUBFIX
        }
        var count: Int64 = 0
        var srcFile: File = File(srcPath, OpenOption.Open(true, false))
        //已经压缩过，忽略直接返回
        if (File.exists(dest)) {
            return -1;
        }
        var destFile: File = File(dest, OpenOption.Create(false))
        var tempBuf: Array<UInt8> = Array<UInt8>(1024, item: 0)
        var compressOutputStream: CompressOutputStream = CompressOutputStream(
            destFile,
            //gzip压缩
            wrap: GzipFormat,
            //压缩率高
            compressLevel: CompressLevel.BestCompression,
            bufLen: 10000
        )
        while (true) {
            var readNum = srcFile.read(tempBuf)
            if (readNum > 0) {
                compressOutputStream.write(tempBuf.slice(0, readNum).toArray())
                count += readNum
            } else {
                break
            }
        }
        compressOutputStream.flush()
        compressOutputStream.close()
        srcFile.close()
        destFile.close()
        return count
    }
}
public enum FileType {
    TRACE | METRIC | LOG | RESOURCE

    public prop value: String {
        get() {
            match (this) {
                case TRACE => return "trace"
                case METRIC => return "metric"
                case LOG => return "log"
                case RESOURCE => return "resource"
            }
        }
    }
    public prop suffix: String {
        get() {
            match (this) {
                case TRACE => return "json"
                case METRIC => return "json"
                case LOG => return "log"
                case RESOURCE => return "instance"
            }
        }
    }
}
