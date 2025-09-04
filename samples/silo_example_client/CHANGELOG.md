# SILO

## [v0.53.2]

### [New Features]

- 支持了基于ognl的表达式能力
  - 支持在component、inject、property宏上使用表达式
  - 支持表达式从环境变量、property文件中获取数据并处理
  - 支持在切面上使用aspectj语法的表达式

- 支持了在单元测试中使用silo上下文
  - 支持通过silotest宏实现上下文注入
  - 支持通过siloinject宏实现测试对象注入

- 支持切面编程处理@Around类型的Advice
- 支持源码方式的自动组件发现和拉起

### [Bug Fixes]

- 解决了切面会重复生效的问题
- 解决了IOC容器重复初始化的问题

### [Documentation]

- 增加了SILO TEST使用说明
- 增加了SILO BOOT的使用说明

## [v0.50.3]

### [New Features]

- 新增自定义注解作为切点的能力
- Tx模块重构，能够更好的跟ORM进行配合，提供了更简洁的数据源配置方式
  - 原SiloDaoTemplate变更为SiloSpiritSqlSessionTemplate。
  - 原SpiritTransactionTemplate变更为SiloSpiritTransactionTemplate，提供事务处理和非事务处理API。
  - 原SiloTransactionManager、silo_spirit_transaction_manager等事务管理器被删除，由silo-framwork的tx模块提供事务管理器的定义和实现。
  - 原SiloConnectionProxy被删除。对应功能是cangjie_spirit的spirit.dbconnection.DBConnectionManager。
  - 原DatasourceUtils被删除 ，由silo.tx.cdbc.ConnectionManager提供connection的获取和释放能力。
  - 解决了connection复用异常的问题。
- 模块合并，例如silo_aot、silo_tx等统一为silo_framework
  - 代码中的import信息需要进行修改（可使用[./tools/silo_import_update.sh]脚本批量替换）
  - module.json或cjpm.toml的requires信息需要自行修改，删除silo_aot,silo_core,silo_aop,silo_seeds,silo_tx，统一为silo_framework

- 部分类的所在包进行了调整
  - silo.seeds.context.SiloContext -> silo.context.SiloContext
  - silo.aop.DefaultJoinpoint -> silo.aop.joinpoint
  - silo.tx.core.TimeoutException -> silo.tx.exception.TimeoutException

- 代码生成工具支持了路径参数配置，可以对指定目录进行代码生成操作
- silo-web组件的代码生成木块支持了新的序列化方案，提高了整体性能
- 项目构建支持了通过中央仓模式的方式

### [Bug Fixes]

- 解决了AOP表达式错误匹配导致的Advice重复执行问题
- 解决了多个同类型工厂类只能实例化一次的问题
- 并解决了connection复用异常的问题

### [Documentation]

- 修正了文档中出现产品git地址的问题
- 删除了原有silo-spirit适配模板，提供了新配置方案的示例代码
- 新增了特性支持情况说明
- 删除了通过savant构建的说明

### [Dependency Upgrades]

- Upgrade to benchmark 0.0.7
- Upgrade to crystal 1.7.0
  
## v0.45.2

### [BREAKING CHANGES]

- module.json中原有引入silo需要改成silo_framework
- module.json中原有silo_spirit已从silo_framework中拆分，需要在project_requires中单独引用silo_spirit
- 原crystal中commons.io.* 拆分到commons4cj包中
- 原from silo_aot import silo.aot.macros.{Component, Inject} 变更为 from silo_seeds import silo.seeds.macros.{Component, Inject}
- 原from silo_spirit import spirit.* 变更为 from silo_spirit import silo.spirit.*
- 原from commons4cj import commons.io.* 变更为 from commons_io import commons.io.*
- 原from silo_tx import core.* 变更为 from silo_tx import silo.core.*
- 原from silo_tx import silo.core.* 变更为 from silo_tx import silo.tx.core.*
- 原from silo_tx import silo.tx.util.* 已删除

### [New Features]

- 新增AOT模式的IOC容器和AOP能力
- 新增了rest请求的处理模块silo-web，当前集成了woods组件
- 新增了数据库模块silo-cdbc
- 增加了使用手册和功能API说明文档
- 支持基于仓颉宏的IOC容器
- 支持基于仓颉宏的AOP能力，支持Before、After、Afterthrowing、AfterReturing

### [Bug Fixes]

- silo-tx模块问题修正
- 适配spirit orm组件
- 修复了已知bug

## v0.38.2

初始版本发布

# SPIRIT

## [v0.53.12] 

### [New Features]

-  支持多数据源，与silo-spirit配置使用中可以配置多个数据源、以及不同数据源对应的事务管理器。

### [Bug Fixes]

- 解决mapper.xml里不支持<或者<=的问题
- mapper.xml配置支持sql与include标签
- 支持spirit插件入更新实体ID
- 支持分页插件的（限制场景）使用
- 解决基础类型不支持动态sql标签的问题
- 通过converter支持自定义类型转换
- mybatis风格配置的xml也支持配置连接池

## [v0.50.3]

### [New Features]
-  配套仓颉0.50.3版本，支持中央仓依赖形式
-  插件支持环绕式

### [Bug Fixes]

- 解决数据库返回null时，如果PO模型定义了Option类型，查询接口会抛出异常问题
- 当PO模型中定义的数据类型与数据库类型冲突时，优化报错信息
- 增加allowNullDataFlag全局配置，支持数据库null类型处理为打印日志模型
- @SqlConfigInterface注解查询接口返回值支持定义成Option<T>
- 支持用户自定义数据库类型转换方式与decimal数据库类型

## [v0.45.2]

### [New Features]
2023年11月发布，主要是修改了二进制发布形式，具体包括：

- 工程发布output_type修改为静态模式
- 配套仓颉0.45.2版本
- 数据库访问SQL配置增加支持XML配置，支持动态SQL
- 支持存储过程
- 支持级联类型的数据类型映射
- 支持延迟加载能力

## [v0.38.2]

### [New Features]
第一个开源版本，主要是构造了数据库访问的基础功能，包括：

- 数据库访问基本接口：增删改查以及数据库事务接口
- 数据库访问SQL配置：通过json配置文件，配置SQL语句，支持：select/delete/update/insert等语句，同时支持PO对象与数据库实体之间相互转换配置
- 数据库SQL支持替换符：SQL配置中支持灵活的占位符，包括：预编译占位符，替换符，以及可验证替换符
- 类型转换能力：支持默认的数据库，CDBC与仓颉之间数据类型的转换，同时也支持应用定制类型转换，内置支持138种数据转换器
- 数据库方言能力：支持指定sql按照数据库名称定制的能力
- 数据库连接管理：支持内置连接池，支持应用自定义连接池接入
- 基于SqlSession级别的缓存：支持LRU/FIFO等淘汰算法的缓存能力

# WOODS
## [v0.53.12] 

### [New Features]

- 新增了OpenAPI特性
- 新增了WebSocket特性
- 新增Rest传参支持BigInt、Decimal

### [Bug Fixes]

- 解决部分（Int32、Int16、Int8、UInt32、UInt16、UInt8、Float32、Float16、Char）基础类型不支持序列化与反序列化问题
- 使用silo_woods可以解决了配置拦截器后还需要在main.cj文件中import拦截器的问题，新版本将不用import

## [v0.50.3] 

发布时间：2024-04-15，配套仓颉0.50.3版本。该版本主要优化了序列化和反序列组件以及bean校验能力、优化了REST方法入参与返回值、解决了无法下载文件的问题，集成了海川静态伺服特性

### [New Features]

#### 1、提供了功能更加强大，效率更高的序列化及Bean校验宏，取代@AutoSerializable宏：

v0.50.3版本代码样例：

```
package restdemo.model

from commons_validation import commons.validation.macros.*
from derive import serify.*

@BeanValidate
@JsonSerify
public class Location {
    @Validate[maxLength = 10, minLength = 2]
    var country: String = ""
    
    @Validate[maxLength = 10, minLength = 2, pattern ="\\D*"]
    var province: String = ""
}
```

旧版代码样例：

```
package restdemo.model

from commons_json import commons.json.macros.AutoSerializable
from commons_json import commons.json.macros.Property
from serialization import stdx.serialization.*
from encoding import json.*
from std import regex.*
from std import convert.Parsable

@AutoSerializable
class Location {
    @Property[name ="country", maxLength = 10, minLength = 2]
    var country: String = ""

    @Property[name ="province", maxLength = 10, minLength = 2, pattern ="\\D*"]
    var province: String = ""
}
```

##### （1）序列化宏区别点：

|变化点  |v0.50.3版本 | 旧版本 | 备注 |
| ------ | ----- | ------ | ---- |
| 需要引入的依赖 | from derive import serify.* | from commons_json import commons.json.macros.AutoSerializable<BR>from commons_json import commons.json.macros.Property<BR>from serialization import stdx.serialization.* <BR>from encoding import json.* |旧版本仓颉编译问题，导致需引入更多的包，新版只需引入@JsonSerif宏所在包from derive import serify.*|
| 类宏名称 | @JsonSerify | @AutoSerializable |位置：类头|
| 成员变量宏名称 | 举例:<BR>@Attr[rename="xxx"] | 举例：<BR>@Property[name ="arrLocations"] |位置：成员变量，用于序列化/反序列化进行别名设置，新版本支持更多能力，详见【woods用户手册】的 “3.2.2 Bean的序列化及参数校验宏” 章节|
| 是否支持继承 | 是 | 否 |父类也必须用@JsonSerify标注|
| 是否支持泛型         | 是                                                           | 否                                                           | 泛型实参类也必须用@JsonSerify标注                            |
| 是否支持属性prop     | 是                                                           | 否                                                           | 通过@Attr[prop_name="xxx"]支持设置属性映射，使用新版private成员变量必须通过属性映射 |
| 性能                 | 高                                                           | 低                                                           | 新组件采用流式序列化，性能是旧版的2倍以上                    |
| 非自定义成员变量支持 | 支持Int64、UInt64、Float64、Bool、String、Array、ArrayList、HashMap、BigInt、Decimal、Option | 支持Int64、Int32、Int16、Int8、UInt64、UInt32、UInt16、UInt8、Float64、Float32、Float16、Bool、String、Char、Array、ArrayList、HashSet、HashMap、Option | 注意新版比旧版少支持Int32、Int16、Int8、UInt32、UInt16、UInt8、Float32、Float16、Char，已和仓颉提支持需求：[issue](https://gitee.com/HW-PLLab/users-forum/issues/I9DX8D?from=project-issue)<BR>当前弥补方式：以上类型通过extend方式实现JsonSerializable与JsonDeserializable接口 |
| 自定义成员变量支持   | 支持，自定义类需用@JsonSerify标注，并支持泛型                | 支持，自定义类需用@AutoSerializable标注，不支持泛型          |                                                              |
| 使用约束             | 如果类没有父类，不允许类直接实现接口                         | 无                                                           | 已和仓颉提需支持接口的需求：[issue](https://gitee.com/HW-PLLab/users-forum/issues/I9BPKZ?from=project-issue)<BR>当前弥补方式：类可通过extend方式实现接口 |

##### （2）Bean校验宏区别点：
| 变化点           | v0.50.3版本                                           | 旧版本                                                       | 备注 |
| ------ | ----- | ------ | ------ |
| 需要引入的依赖   | from commons_validation import commons.validation.macros.* | from commons_json import commons.json.macros.AutoSerializable<br>from commons_json import commons.json.macros.Property<BR>from std import regex.*<br/>from std import convert.Parsable | 旧版本仓颉编译问题，导致需引入更多的包，新版只需引入@JsonSerif宏所在包from commons_validation import commons.validation.macros.* |
| 类宏名称 | @BeanValidate | @AutoSerializable | 位置：类头，新版本Bean校验和序列化可以按需组合使用 |
| 成员变量宏名称 | 举例：<BR>@Validate[maxLength = 10, minLength = 2, pattern ="\\D*"] | 举例：<BR>@Property[maxLength = 10, minLength = 2, pattern ="\\D*"] | 位置：成员变量，用于Bean校验设置，新版本支持更多能力，详见【woods用户手册】的 “3.2.2 Bean的序列化及参数校验宏” 章节 |
| 是否支持继承     | 是 | 否 |  |
| 是否支持泛型     | 是 | 否 |  |
| 是否支持校验日期 | 是，提供了 “format” 参数可校验日期 | 否 |  |
| 使用约束 | 如果类没有父类，不允许类直接实现接口 | 无 | 已和仓颉提需支持接口的需求：[issue](https://gitee.com/HW-PLLab/users-forum/issues/I9BPKZ?from=project-issue)<BR>当前弥补方式：类可通过extend方式实现接口 |

#### 2、REST方法入参数与返回值变化

| 变化点 | 举例                                                         | v0.50.3版本 | 旧版本            |
| -------------------------- | ------------------------------------------------------------------------ | ---------------------- | ---------------------- |
| 返回为String时响应体不带“”号 | @Get["/gettest/basetype"]<br>public func getString(): Int64 {<br>    var ret="成功"<br>    return ret<br>} | 响应体值为：成功                                       | 响应体值为："成功"                                |
| 入参与返回支持JsonObject     | from encoding import json.JsonObject<br/><br/>@Post["/posttest/jsonobject"]<br/>@RequestBody<br/>public func post(json: JsonObject): JsonObject {<br/>    return json<br/>} | 支持                                                   | 不支持                                            |
| 入参与返回支持JsonArray      | from encoding import json.JsonArray<br><br>@Post["/posttest/jsonarray"]<br>@RequestBody<br>public func post(json: JsonArray):JsonArray{<br>    return json<br/>} | 支持                                                   | 不支持                                            |
| 返回媒体类型优化             | public func post(): Person{<br/>    return Person<br/>}      | 返回自定义类型时<br>默认媒体类型是<br>application/json | 返回自定义类型时<br/>默认媒体类型是<br>text/plain |
| 入参支持自动解码<br>涉及到的参数宏：<br>@QueryParameter | 发送请求  /xxx/gettest?text=你好<br>@GET<br>@QueryParameter<br>public func get(text: String): Unit | 入参text值为:<br/> "你好"                              | 入参text值为:<br/>"%E4%BD%A0%E5%A5%BD"            |
| Option类型入参处理优化<br>涉及到的参数宏：<br/>@QueryParameter<br>@PathParameter<br>@HeaderParameter<br>@CookieParameter | 发送请求  /xxx/gettest<br/>@GET<br/>@QueryParameter<br/>public func get(text: Option\<String\>): Unit | 入参text值为: <br/>None                                | 入参text值为: <br>空字符串                        |
| 请求入参支持设置默认值<br/>涉及到的参数宏：<br/>@QueryParameter<br/>@PathParameter<br/>@HeaderParameter<br/>@CookieParameter | 发送请求  /xxx/gettest<br/>@GET<br/>@QueryParameter[defaultValue="你好"]<br/>public func get(text: Option\<String\>): Unit | 支持默认值<br>入参text值为:<br/>"你好"                | 不支持默认值<br/>入参text值为:空字符串            |
| 宏参数支持不设置name<br/>涉及到的参数宏：<br/>@QueryParameter<br/>@PathParameter<br/>@HeaderParameter<br/>@CookieParameter | 发送请求  /xxx/gettest?text=你好<br/>@GET<br/>@QueryParameter<br/>public func get(text: String): Unit | 支持 | 不支持<br>必须设置[name="text"]，举例：<br>@QueryParameter[name="text"] |

#### 3、集成海川静态伺服能力

详见【woods用户手册】的“3.6 静态伺服”章节

#### 4、其它

- REST服务端的request里增加remoteAddr属性，用于服务端，获取对端地址，即客户端地址，格式为 ip: port
- 服务启动配置项支持设置capacity（协程池容量，默认值为 10000）
- 服务启动配置项支持设置queueCapacity（缓冲区等待任务的最大数量，默认值为 10000）
- 服务启动配置项支持设置preheat（服务启动时预先启动的协程数量，默认值为 0）

### [Bug fixes]

#### 1、解决不支持文件下载问题

提供了DownloadFileUtil工具类，支持下载文件，代码举例如下

```
package restdemo.controller

from cax_rs import rest.RestContext
from rest_server import rest.server.tools.DownloadFileUtil

@Rest["/demo/download"]
public class DemoDownload {

    @Get["/downloadFile"]
    @QueryParameter
    @Context
    public func getFile(context: RestContext): Unit {
          DownloadFileUtil.downloadFile("./resources/application_context.json", context.response)
    }
}
```

#### 2、解决不支持用户自定义响应媒体类型的问题

用户自定义响应媒体类型代码举例如下

```
    @Get["/gettest/ContextParameter"]
    @Context
    public func getString(context: RestContext): Int64 {
        // 设置响应媒体类型，解决旧版本设置响应媒体类型不生效问题
        context.response.setContentType("application/octet-stream") 
        var ret = "成功"
        return ret
    }
```

## [v0.45.2]

仓颉REST组件：2023年11月发布，二进制发布库形式，特征如下：

### [New Features]

- 配套仓颉0.45.2版本
- 支持通过仓颉宏标识WEB资源，实现WEB服务方法自动注册，请求分发与解析功能
- 支持拦截器功能
- 支持发起REST风格客户端请求
- 支持通过配置文件或通过编程构造对象启动服务
