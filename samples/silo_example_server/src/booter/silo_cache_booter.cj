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
import silo_cache.cache_proxy.ISiloCacheProxy
import silo_cache.cache_proxy.DefaultSiloCacheProxy
import silo_cache.cache_proxy.CacheProxyHolder
import commons_cache.commons.cache.CacheProxy
import commons_cache.commons.cache.engine.DefaultCacheConfig
import commons_cache.commons.cache.engine.CacheEvictionType
import silo_cache.model.ISiloCacheConfig
import silo_cache.model.DefaultSiloCacheConfig
import silo_cache.model.SiloCacheEvictionType

@SiloBoot
public open class SiloCacheBooter {
    @Config["cache"]
    var config: CacheConfig

    @Seed
    public func get(): MyCacheProxy {
        let proxy= MyCacheProxy(config)
        return MyCacheProxy(config)
    }
}

public class MyCacheProxy <: ISiloCacheProxy {
    private var cacheProxy: CacheProxy<String, Any> = CacheProxy()

    public init(config: CacheConfig){
        let defaultConfig = DefaultCacheConfig(
            maxObjects: config.cacheSize,
            evictionType: getCommonCacheEvictionType(config.evictionType),
            spoolChunkSize: config.spoolChunkSize
        )
        this.cacheProxy = CacheProxy<String, Any>(cacheConfig: defaultConfig)
    }

    public func get(key: String): ?Any {
        return this.cacheProxy.getObject(key)
    }

    public func put(key: String, value: Any): Unit {
        this.cacheProxy.putObject(key, value)
    }

    public func remove(key: String): Unit {
        this.cacheProxy.removeObject(key)
    }

    public func size(): Int64 {
        return this.cacheProxy.size()
    }
}

private func getCommonCacheEvictionType(evictionType: String): CacheEvictionType {
    match (evictionType) {
        case "LRU" => CacheEvictionType.LRU
        case "FIFO" => CacheEvictionType.FIFO
        case "DEFAULT" => CacheEvictionType.DEFAULT
        case "LFU" => CacheEvictionType.LFU
        case "WTINFYLFU" => CacheEvictionType.WTinyLFU
        case _ => CacheEvictionType.None
    }
}

public class CacheConfig <: SiloBootConfig<CacheConfig> {
    public let cacheSize: Int64

    public let spoolChunkSize: Int64

    public let evictionType: String

    public init(cacheSize: Int64, evictionType: String,spoolChunkSize:Int64) {
        this.cacheSize = cacheSize
        this.evictionType = evictionType
        this.spoolChunkSize=spoolChunkSize
    }

    public static func fromJSONObject(obj: JsonObject): CacheConfig {
        let cacheSize = (obj.get("cacheSize").getOrDefault {JsonInt(0)}).asInt().getValue()
        let spoolChunkSize = (obj.get("spoolChunkSize").getOrDefault {JsonInt(0)}).asInt().getValue()
        let evictionType = obj.get("evictionType").getOrDefault {JsonString("").asString()}.asString().getValue()
        return CacheConfig(cacheSize, evictionType,spoolChunkSize)
    }
}
