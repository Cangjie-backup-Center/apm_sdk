package silo_demo_2024.booter
import stdx.encoding.json.*
import silo_boot_api.SiloBootConfig
import silo_boot_api.stereotype.*
import silo_boot_core.env.*
import silo_boot_api.macros.*
import silo_framework.silo.seeds.stereotype.*
import wucailog.logger.SimpleLogger
import wucailog.rotate.*
import std.io.OutputStream
import stdx.log.*
import std.convert.*

@SiloBoot
public open class WucaiLogBooter {
    @Config["wucai"]
    var config: WucaiLogConfig

    @Seed
    public func getLogger(): SiloLogger {
        var fooOpt = RotateOption(config.path) // 构建绕接选项
        fooOpt.backupNum = config.backupNum // 备份文件数量
        fooOpt.backupTime = config.backupTime // 备份文件保留时间
        fooOpt.rotateTime = config.rotateTime // 绕接时间，每天
        fooOpt.compress = config.compress //是否压缩
        let o1: OutputStream = RotateFileWriter(fooOpt)
        let sl = SimpleLogger(o1)
        sl.level = config.level
        setGlobalLogger(sl)
        return SiloLogger(sl)
    }
}

public class SiloLogger {
    let logger: Logger

    public init(logger: Logger) {
        this.logger = logger
    }
}

class WucaiLogConfig <: SiloBootConfig<WucaiLogConfig> {
    let path: String
    let backupNum: UInt64
    let backupTime: UInt64
    let compress: Bool
    let rotateTime: RotateTime
    let level: LogLevel

    public init(path: String, backupNum: UInt64, backupTime: UInt64, rotateTime: RotateTime, compress: Bool, level: LogLevel) {
        this.path = path
        this.backupNum = backupNum
        this.backupTime = backupTime
        this.rotateTime = rotateTime
        this.compress = compress
        this.level = level
    }

    public static func fromJSONObject(obj: JsonObject): WucaiLogConfig {
        let path = (obj.get("path").getOrDefault {JsonString("")}).asString().getValue()
        let backupNum = UInt64.parse(obj.get("backupNum").getOrDefault {JsonString("")}.asString().getValue())
        let backupTime = UInt64.parse(obj.get("backupTime").getOrDefault {JsonString("")}.asString().getValue())
        let rotateTime = RotateTime.fromStr(obj.get("rotateTime").getOrDefault {JsonString("")}.asString().getValue())
        let compress = obj.get("compress").getOrDefault {JsonBool(false).asBool()}.asBool().getValue()
        let level = LogLevel.fromStr(obj.get("level").getOrDefault {JsonString("")}.asString().getValue())

        return WucaiLogConfig(path, backupNum, backupTime, rotateTime, compress,level)
    }
}

extend RotateTime {
    public static func fromStr(str: String) {
        match (str) {
            case "EveryDay" => EveryDay
            case "EveryHour" => EveryHour
            case "Every30Min" => Every30Min
            case "Every15Min" => Every15Min
            case "EveryMinute" => EveryMinute
            case "EverySecond" => EverySecond
            case _ => EveryDay
        }
    }
}

extend LogLevel {
    public static func fromStr(str: String) {
        match (str) {
            case "INFO" => LogLevel.INFO
            case "WARN" => LogLevel.WARN
            case "ERROR" => LogLevel.ERROR
            case "ALL" => LogLevel.ALL
            case "FATAL" => LogLevel.FATAL
            case "TRACE" => LogLevel.TRACE
            case "OFF" => LogLevel.OFF
            case "DEBUG" => LogLevel.DEBUG
            case _ => INFO
        }
    }
}
