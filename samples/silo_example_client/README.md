# silo_demo项目使用介绍

## 1 简介

silo_demo用以演示如何使用开发框架快速生成一个简单的项目。过程包括依赖配置、功能开发、编译构建、发布执行4个阶段。

演示项目为一个简单的订单管理和用户管理系统，提供了订餐查询服务以及简单的用户管理服务。

V0.38.2提供的订单管理系统，v0.50.3配套仓颉0.50.3版本，v0.53.12配套仓颉0.53.12版本，v1.0.0配套仓颉1.0.0版本

## 2 前置准备

1. 到仓颉官网下载LTS版本，[https://cangjie-lang.cn/download](https://cangjie-lang.cn/download)

2. 下载cangjie-stdx发行版，[https://gitcode.com/Cangjie/cangjie-stdx/releases/](https://gitcode.com/Cangjie/cangjie-stdx/releases/)

3. 安装官方文档  

   3.1 LTS安装参考   “开发指南-初始仓颉语言-安装仓颉工具链” 章节 [https://cangjie-lang.cn/docs](https://cangjie-lang.cn/docs)

   3.2 导入cangjie-stdx参考[https://gitcode.com/Cangjie/cangjie-stdx/blob/main/README.md](https://gitcode.com/Cangjie/cangjie-stdx/blob/main/README.md)

4. 环境准备

   **linux：**

   可以参考[仓颉用户手册-Linux 版本工具链的支持与安装](https://docs.cangjie-lang.cn/docs/1.0.0/user_manual/source_zh_cn/Appendix/linux_toolchain_install.html)，包括要安装OpenSSL 3

   **windows：**

   （1）安装msys2  [https://www.msys2.org/](https://www.msys2.org/)

   （2）下载mingw64 网址：[https://github.com/niXman/mingw-builds-binaries/release](https://github.com/niXman/mingw-builds-binaries/releases)，可以选择x86_64-15.1.0-release-posix-seh-msvcrt-rt_v12-rev0.7z进行下载（只要关键字满足posix msvcrt rt_v12）的即可，用解压后的mingw64替换掉msys2的mingw64

   （3）4.3 安装windows版的openssl 3（可以在minw64中编译出windows版的openssl 3）

   （4）在minw64的用户目录的.bashrc文件中注册相应的环境变量，如：

   ```
   source /d/cangjie/sdk/cjnative/1.0.0/cangjie/envsetup.sh
   export PATH=/d/software/openssl/bin:${PATH}
   export LIBRARY_PATH=/d/software/openssl/lib
   ```

   （5）之后可以在minw64中使用linux相关命令编译出windows产物

5. 检查方法

控制台输入`cjc -v`，应当输出如下信息:

```
DESKTOP-LPHFV7I:~/codes$ cjc -v
Cangjie Compiler: 1.0.0 (cjnative)
Target: x86_64-unknown-linux-gnu
```

## 3 项目目录

```
Silo_demo
|-libs   //库文件
|-resources //配置文件
    |-datasource //订单系统的sql，可以手动导入到数据库
    |-sqls // 订单和用户系统的增删改查操作的DML语句
    |-applicationContext.json //配置文件，包含web配置（启动端口、拦截器等），数据源配置，spirit配置，日志配置等
    |-session.json //web配置，定义session的超时时间与最大数量    
    |-spririt.xml //orm框架信息配置
|-src //源代码
    |-dish //订单管理相关代码
        |-controller //控制层
        |-dao //DAO层
        |-entity //数据实体
        |-interceptor //拦截器
        |-mapper //数据映射
        |-model //数据模型
        |-service //service层
        |-websocket // webSocket样例
    |-generated //AOT生成的代码
|-build.cj //执行此代码可调用silo_boot_starter进行AOT解析
|-CHANGELOG.md //版本特性变更记录
|-cjpm.toml //仓颉项目配置文件
|-README.md //使用说明
|-start.sh //linux环境的web启动脚本
|-start.bat //windows环境的web启动脚本
```

generated目录是对代码中的IOC、AOP等功能进行AOT解析时生成。在执行了cjpm build时会调用build.cj生成。

## 4 如何使用

### 4.1 修改配置
#### 4.1.1修改数据库配置:

（1）定义数据源

参考样例工程resources/applicationContext.json文件中的可以定义一个名为datasource的属性

```
"datasource": {
        "url": "7.212.133.32:5432/postgres",
        "username": "gorm",
        "password": "nCe%4012%23%24"
    }
```

同时在silo_demo_2024.booter包下定义class DatasourceBean继承FactorySeed<Datasource>，可以通过@Value获取配置文件中datasource的属性值

```
// 定义给silo框架管理的数据源名称为datasource
@Component[alias = "datasource", seedModuleName = "", seedPackageName = "std.database.sql"]
public open class DatasourceBean <: FactorySeed<Datasource> {
    
    // 对应配置文件resources/applicationContext.json的datasource.url属性值
    @Value["datasource.url"]
    var url: String
    
    // 对应配置文件resources/applicationContext.json的datasource.username属性值
    @Value["datasource.username"]
    var userName: String
    
    // 对应配置文件resources/applicationContext.json的datasource.password属性值
    @Value["datasource.password"]
    var password: String
    
    // 对应配置文件resources/applicationContext.json的datasource.type属性值
    @Value["datasource.type"]
    var dstype: String
    
    // 对应配置文件resources/applicationContext.json的datasource属性对象
    @Config["datasource"]
    var config: DatasourceConfig

    public func getObject(): Datasource {
        return getDatasource()
    }
    
    // 注册数据源
    func getDatasource() {
        let drv = DriverManager.getDriver("opengauss").getOrThrow()
        let datasource = drv.open("opengauss://${userName}:${password}@${url}?sslmode=disable")
        // DatasourceHolder.registerDatasource(datasource)

        if (dstype == "pooled") {
            // 资源池
            let datasourceProxy = PoolDatasourceProxy(datasource, config.poolSettings)
            return datasourceProxy.getDatasource()
        } else {
            return datasource
        }
    }
}
```

（2）定义sql模板

参考样例工程resources/applicationContext.json文件中的可以定义一个名为spirit的属性

```
"spirit": {
        "sqlRootDirs": [
            "resources/sqls"
        ]
    }
```

参考样例工程silo_demo_2024.booter包下的class SiloSpiritBootProcessor

```
@SiloBoot
public open class SiloSpiritBootProcessor {
    // 对应配置文件resources/applicationContext.json的datasource属性对象
    @Config["spirit"]
    var config: SiloSpiritConfig

    let dataSource: Datasource
    
    // 注入数据源
    @Inject["datasource"]
    public init(dataSource: Datasource) {
        this.dataSource = dataSource
    }
    
    // 定义给silo框架管理的sql模板名称为sqlTemplate
    @Seed[alias = "sqlTemplate", seedModuleName = "", seedPackageName = "silo_spirit.silo.spirit"]
    public func getTemplate(): SiloSpiritSqlSessionTemplate {
        let newSiloSqlSessionFactory = DaoFactoryBuilder(ConfigType.Mybatis).build(config, dataSource,
            DataSourceRegister(dataSource))
        newSiloSqlSessionFactory.getConfiguration().transactionFactory = ManagedTransactionFactory()
        return SiloSpiritSqlSessionTemplate(newSiloSqlSessionFactory)
    }
}
```

按上述方法，可以定义多个数据源和sql模板

#### 4.1.2 修改web配置:

参考样例工程resources/applicationContext.json文件中的可以定义一个名为woods的属性
```
"woods": {
        "appInfo": {
            "appName": "silo_demo_2024",
            "webContainer": "cjWebServer",
            "serverProtocol": "http",
            "serverIp": "0.0.0.0",
            "serverPort": 8081,
            "basePath": "/rest",
            "openApi": {
                "enable": true,
                "version": "1.0.0",
                "openapi": "3.0.0"
            }              
        },
        "interceptors": [
            {
                "className": "InterceptorOne",
                "mapping": [
                    {
                        "path": "/rest/rest_demo/demo/test/gettest",
                        "method": "GET"
                    }
                ]
            }
        ]
    }
```
参考样例工程silo_demo_2024.booter包下的class SiloWoodsWebComponent，获取woods属性的配置信息后，启动web服务

### 4.2 编译&构建

由于采用了AOT技术，需要配套的构建工具进行编译前处理，需要使用到构建脚本build.cj。

#### 4.2.1 开始构建

启动cjpm build后，会在target/build-script-cache/silo_demo_2024/script-log文件中看到如下输出，说明代码生成完成：

```cj
PRE-BUILD
start to generate codes
2024/04/22 14:23:11.919111 WARN Logger has no default package : resources.
2024/04/22 14:23:11.919112 INFO Logger relatedConfigPath is: /home/zyq/cangjie_projects/cjWebAppDemo/packing/silo_demo/resources/application.properties
2024/04/22 14:23:11.919410 INFO Logger -------- plugin generate codes time : 342us326ns --------
POST-BUILD

```

同时，控制台看到如下输出，说明编译完成。

``` console
2023/11/14 15:40:08.958401 INFO Logger cjpm build success
```

编译成功后，构建产物将输出到**target/realease目录下,如下所示

```
zyq@DESKTOP-5N51AIN:~/cangjie_projects/cjWebAppDemo/packing/silo_demo/target/release/silo_demo_2024$ ll
total 45768
drwxr-x--- 2 zyq zyq    4096 Apr 23 19:45 ./
drwxr-x--- 5 zyq zyq    4096 Apr 23 19:45 ../
-rw-r--r-- 1 zyq zyq   93504 Apr 23 19:45 dish.controller.bchir2
-rw-r--r-- 1 zyq zyq   42320 Apr 23 19:45 dish.controller.cjo
-rw-r--r-- 1 zyq zyq  191760 Apr 23 19:45 dish.dao.bchir2
-rw-r--r-- 1 zyq zyq  206784 Apr 23 19:45 dish.dao.cjo
-rw-r--r-- 1 zyq zyq  180728 Apr 23 19:45 dish.entity.bchir2
-rw-r--r-- 1 zyq zyq   47016 Apr 23 19:45 dish.entity.cjo
-rw-r--r-- 1 zyq zyq  671936 Apr 23 19:45 dish.mapper.bchir2
-rw-r--r-- 1 zyq zyq  205608 Apr 23 19:45 dish.mapper.cjo
-rw-r--r-- 1 zyq zyq  266400 Apr 23 19:45 dish.model.bchir2
-rw-r--r-- 1 zyq zyq  487656 Apr 23 19:45 dish.model.cjo
-rw-r--r-- 1 zyq zyq  197952 Apr 23 19:45 dish.service.bchir2
-rw-r--r-- 1 zyq zyq   12472 Apr 23 19:45 dish.service.cjo
-rw-r--r-- 1 zyq zyq   11124 Apr 23 19:45 generated.aop.initialization.bchir2
-rw-r--r-- 1 zyq zyq    4480 Apr 23 19:45 generated.aop.initialization.cjo
-rw-r--r-- 1 zyq zyq  307792 Apr 23 19:45 generated.enhanced.user.business.bchir2
-rw-r--r-- 1 zyq zyq   65208 Apr 23 19:45 generated.enhanced.user.business.cjo
-rw-r--r-- 1 zyq zyq  543692 Apr 23 19:45 generated.ioc.initialization.bchir2
-rw-r--r-- 1 zyq zyq  138152 Apr 23 19:45 generated.ioc.initialization.cjo
-rw-r--r-- 1 zyq zyq    1996 Apr 23 19:45 generated.plugin.initialization.bchir2
-rw-r--r-- 1 zyq zyq    2120 Apr 23 19:45 generated.plugin.initialization.cjo
-rw-r--r-- 1 zyq zyq   85216 Apr 23 19:45 generated.tx.initialization.bchir2
-rw-r--r-- 1 zyq zyq  224480 Apr 23 19:45 generated.tx.initialization.cjo
-rw------- 1 zyq zyq    4261 Apr 23 19:45 incremental-cache.json
-rw-r--r-- 1 zyq zyq  703648 Apr 23 19:45 libsilo_demo_2024_dish.controller.a
-rw-r--r-- 1 zyq zyq 1553792 Apr 23 19:45 libsilo_demo_2024_dish.dao.a
-rw-r--r-- 1 zyq zyq 1335664 Apr 23 19:45 libsilo_demo_2024_dish.entity.a
-rw-r--r-- 1 zyq zyq 6587554 Apr 23 19:45 libsilo_demo_2024_dish.mapper.a
-rw-r--r-- 1 zyq zyq 2107672 Apr 23 19:45 libsilo_demo_2024_dish.model.a
-rw-r--r-- 1 zyq zyq 1619480 Apr 23 19:45 libsilo_demo_2024_dish.service.a
-rw-r--r-- 1 zyq zyq  100018 Apr 23 19:45 libsilo_demo_2024_generated.aop.initialization.a
-rw-r--r-- 1 zyq zyq 2312222 Apr 23 19:45 libsilo_demo_2024_generated.enhanced.user.business.a
-rw-r--r-- 1 zyq zyq 5844532 Apr 23 19:45 libsilo_demo_2024_generated.ioc.initialization.a
-rw-r--r-- 1 zyq zyq   14588 Apr 23 19:45 libsilo_demo_2024_generated.plugin.initialization.a
-rw-r--r-- 1 zyq zyq  697998 Apr 23 19:45 libsilo_demo_2024_generated.tx.initialization.a
-rw-r--r-- 1 zyq zyq   20782 Apr 23 19:45 libsilo_demo_2024_user.aop.a
-rw-r--r-- 1 zyq zyq 2235700 Apr 23 19:45 libsilo_demo_2024_user.business.a
-rw-r--r-- 1 zyq zyq  716684 Apr 23 19:45 libsilo_demo_2024_user.controller.a
-rw-r--r-- 1 zyq zyq 3650262 Apr 23 19:45 libsilo_demo_2024_user.dao.a
-rw-r--r-- 1 zyq zyq 7467612 Apr 23 19:45 libsilo_demo_2024_user.dao.sqlif.a
-rw-r--r-- 1 zyq zyq 1121498 Apr 23 19:45 libsilo_demo_2024_user.interceptor.a
-rw-r--r-- 1 zyq zyq  536466 Apr 23 19:45 libsilo_demo_2024_user.model.dto.a
-rw-r--r-- 1 zyq zyq 1201102 Apr 23 19:45 libsilo_demo_2024_user.model.po.a
-rw-r--r-- 1 zyq zyq    2588 Apr 23 19:45 user.aop.bchir2
-rw-r--r-- 1 zyq zyq    4616 Apr 23 19:45 user.aop.cjo
-rw-r--r-- 1 zyq zyq  247160 Apr 23 19:45 user.business.bchir2
-rw-r--r-- 1 zyq zyq  191048 Apr 23 19:45 user.business.cjo
-rw-r--r-- 1 zyq zyq   78600 Apr 23 19:45 user.controller.bchir2
-rw-r--r-- 1 zyq zyq   80744 Apr 23 19:45 user.controller.cjo
-rw-r--r-- 1 zyq zyq  445968 Apr 23 19:45 user.dao.bchir2
-rw-r--r-- 1 zyq zyq  238968 Apr 23 19:45 user.dao.cjo
-rw-r--r-- 1 zyq zyq  753600 Apr 23 19:45 user.dao.sqlif.bchir2
-rw-r--r-- 1 zyq zyq  353688 Apr 23 19:45 user.dao.sqlif.cjo
-rw-r--r-- 1 zyq zyq  162808 Apr 23 19:45 user.interceptor.bchir2
-rw-r--r-- 1 zyq zyq   15312 Apr 23 19:45 user.interceptor.cjo
-rw-r--r-- 1 zyq zyq   73464 Apr 23 19:45 user.model.dto.bchir2
-rw-r--r-- 1 zyq zyq   82936 Apr 23 19:45 user.model.dto.cjo
-rw-r--r-- 1 zyq zyq  162216 Apr 23 19:45 user.model.po.bchir2
-rw-r--r-- 1 zyq zyq   23384 Apr 23 19:45 user.model.po.cjo
```
target/release/bin目录下：
```
zyq@DESKTOP-5N51AIN:~/cangjie_projects/cjWebAppDemo/packing/silo_demo/target/release/bin$ ll
total 194796
drwxr-x--- 2 zyq zyq      4096 Apr 23 19:45 ./
drwxr-x--- 5 zyq zyq      4096 Apr 23 19:45 ../
-rw-r--r-- 1 zyq zyq     11180 Apr 23 19:45 default.bchir2
-rw-r--r-- 1 zyq zyq      1260 Apr 23 19:45 default.cjo
-rwxr-xr-x 1 zyq zyq 199445424 Apr 23 19:45 main*
```

注意：
cjpm build时，会有一些warning信息，如下：
```
warning: unused variable:'DepartmentPORegister'
  ==> /home/zyq/cangjie_projects/cjWebAppDemo/packing/silo_demo/src/user/model/po/department_po.cj.macrocall:23:34:
   | 
23 | /* 14.9 */    private static let DepartmentPORegister =
   |                                  ^^^^^^^^^^^^^^^^^^^^ unused variable
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff unused`

warning: unused variable:'UserPORegister'
  ==> /home/zyq/cangjie_projects/cjWebAppDemo/packing/silo_demo/src/user/model/po/user_po.cj.macrocall:25:35:
   | 
25 | /* 10.15 */    private static let UserPORegister =
   |                                   ^^^^^^^^^^^^^^ unused variable
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff unused`

warning: unused variable:'EmployeePORegister'
  ==> /home/zyq/cangjie_projects/cjWebAppDemo/packing/silo_demo/src/user/model/po/employee_po.cj.macrocall:29:35:
   | 
29 | /* 14.15 */    private static let EmployeePORegister =
   |                                   ^^^^^^^^^^^^^^^^^^ unused variable
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff unused`

3 warnings generated, 3 warnings printed.
warning: unused variable:'OrderDetailInfoRegister'
  ==> /home/zyq/cangjie_projects/cjWebAppDemo/packing/silo_demo/src/dish/entity/OrderDetailInfo.cj.macrocall:15:34:
   | 
15 | /* 3.12 */    private static let OrderDetailInfoRegister =
   |                                  ^^^^^^^^^^^^^^^^^^^^^^^ unused variable
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff unused`

warning: unused variable:'UserInfoRegister'
  ==> /home/zyq/cangjie_projects/cjWebAppDemo/packing/silo_demo/src/dish/entity/UserInfo.cj.macrocall:20:34:
   | 
20 | /* 8.12 */    private static let UserInfoRegister =
   |                                  ^^^^^^^^^^^^^^^^ unused variable
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff unused`

warning: unused variable:'OrderInfoRegister'
  ==> /home/zyq/cangjie_projects/cjWebAppDemo/packing/silo_demo/src/dish/entity/OrderInfo.cj.macrocall:20:34:
   | 
20 | /* 8.12 */    private static let OrderInfoRegister =
   |                                  ^^^^^^^^^^^^^^^^^ unused variable
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff unused`

warning: unused variable:'DishInfoRegister'
  ==> /home/zyq/cangjie_projects/cjWebAppDemo/packing/silo_demo/src/dish/entity/DishInfo.cj.macrocall:23:34:
   | 
23 | /* 8.15 */    private static let DishInfoRegister =
   |                                  ^^^^^^^^^^^^^^^^ unused variable
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff unused`

4 warnings generated, 4 warnings printed.
warning: unused variable:'InterceptorOneRegister'
  ==> /home/zyq/cangjie_projects/cjWebAppDemo/packing/silo_demo/src/user/interceptor/interceptorOne.cj.macrocall:16:34:
   | 
16 | /* 13.3 */    private static let InterceptorOneRegister =
   |                                  ^^^^^^^^^^^^^^^^^^^^^^ unused variable
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff unused`

warning: unused variable:'request'
  ==> /home/zyq/cangjie_projects/cjWebAppDemo/packing/silo_demo/src/user/interceptor/interceptorOne.cj.macrocall:59:48:
   | 
59 | /* 13.46 */    public override func postHandle(request: RestRequest, response: RestResponse): Unit {
   |                                                ^^^^^^^ unused variable
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff unused`

warning: unused variable:'response'
  ==> /home/zyq/cangjie_projects/cjWebAppDemo/packing/silo_demo/src/user/interceptor/interceptorOne.cj.macrocall:59:70:
   | 
59 | /* 13.46 */    public override func postHandle(request: RestRequest, response: RestResponse): Unit {
   |                                                                      ^^^^^^^^ unused variable
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff unused`

warning: unused variable:'request'
  ==> /home/zyq/cangjie_projects/cjWebAppDemo/packing/silo_demo/src/user/interceptor/interceptorOne.cj.macrocall:64:53:
   | 
64 | /* 13.51 */    public override func afterCompletion(request: RestRequest, response: RestResponse, exception: Option < Exception >): Unit {
   |                                                     ^^^^^^^ unused variable
   | 
   # note: this warning can be suppressed by setting the compiler option `-Woff unused`

4 warnings generated, 4 warnings printed.
```

这些warning是因为在宏展开时生成的一些属性没有被使用，对功能没有影响，可以忽略。

### 4.3 启动

linux环境下在根目录下运行start.sh脚本即可启动web服务

```
zyq@DESKTOP-5N51AIN:~/cangjie_projects/cjWebAppDemo/packing/silo_demo$bash start.sh 
2023/11/14 19:07:34.921589 WARN Logger init db finish.
2023/11/14 19:07:34.922972 INFO Logger unnecessary config item:<ResultMap's type>.
2023/11/14 19:07:34.924618 INFO Logger Start cjHttpServer, appName:cjWebAppDemo
```

windows环境，打开cmd，在项目根目录下运行start.bat脚本即可启动web服务

```
D:\cangjie\cjWebAppDemo\packing\silo_demo>start.bat
```

### 4.4 访问

在浏览器或者用postman或者其它api测试工具访问：
http://127.0.0.1:8081/rest/rest_demo/demo/test/displayAllDishes
响应：
{dish_id:2, dish_name:羊排, dish_price:2, dish_stock:186}
{dish_id:1, dish_name:牛排, dish_price:1, dish_stock:94}

访问：
http://127.0.0.1:8081/rest/rest_demo/test/user?id=404
响应:
the user is forbidden

**注意：**

如果遇到localhost:8081或者127.0.0.1:8081不能访问的问题，是因为windows访问wsl的网络问题，解决办法见：[FAQ7.1](#FAQ7.1)


## 5 二次开发

在demo的基础上可以进行二次开发，定义自己的接口，并实现业务逻辑，最终实现接口的访问。
本项目提供了简单的外卖订单处理过程以及用户管理来演示如何进行rest接口发布、自动实例化、依赖注入和数据库ORM组件对接

### 5.1 定义接口
rest接口支持手动编写controller代码。

#### 直接编写controller：
```
@Rest["/rest_demo/test"]
public open class UserNewService {
    let userBusiness: UserBusiness

    @Inject["userBusiness"]
    public init(userBusiness: UserBusiness) {
        this.userBusiness = userBusiness
    }

    @Get["/user1"]
    public func getUser1(id: String): User {
        return userBusiness.getUser(id)
    }
}
```

### 5.2 编写业务逻辑


自行补充，UserNewService调用userBusiness，userBusiness的代码见示例（参考src/user/business/UserBusiness）：

```
@Component[alias ="userBusiness"]
public open class UserBusiness {

    // 数据层user对象访问接口
    private let userdao: UserDao

    // 数据层user对象访问接口
    private let employeeDao: EmployeeDao

    // 通过构造方法对数据层访问接口进行注入
    @Inject["userDao","employeeDao"]
    public init(userdao: UserDao, employeeDao: EmployeeDao) {
        this.userdao = userdao
        this.employeeDao = employeeDao
    }

    /**
     * 根据id查询user对象
     * @param id 字符串类型，为需要查询的user对象的id
     */
    public func getUser(id: String): UserDTO {
        // 从数据层查询对象
        let userPOOption = userdao.queryUserById(Int32.parse(id))

        if (let Some(userPO) <- userPOOption) {
            // 将持久层对象PO转换为传输对象DTO
            return UserTranslater.tranlatePO(userPO)
        } else {
            throw Exception("Cannot find user in db for id=${id}")
        }
    }
}
```

如果添加了新的路由或者应用了IOC、AOP等功能，比如
```
@Inject
let orderDao: OrderDao
```
需要重新生成generated目录，运行cjpm build 或者执行./generate/silo_woods_generator即可。

### 5.3 数据库对接

数据库对接当前采用工厂注入的方式，将ORM管理对象交给Silo的IOC容器，后续DAO层可以直接注入该对象来获取数据库操作对象。
#### 5.3.1 配置数据源

支持配置多个数据源，并且可以使用不同的驱动以及数据库类型。

- 配置高斯数据库的数据源：

```
@Component[alias = "datasource", seedModuleName = "", seedPackageName = "std.database.sql"]
public open class DatasourceBean <: FactorySeed<Datasource> {
    public func getObject(): Datasource {
        return getDatasource()
    }
 
    func getDatasource() {
        let drv = DriverManager.getDriver("opengauss").getOrThrow()
        let datasource = drv.open("opengauss://test:Gauss@123@x.xxx.xx.xxx:xxxx/postgres?sslmode=disable")
        // DatasourceHolder.registerDatasource(datasource)
        return datasource
    }
}
```

如果需要使用事务，可以添加DatasourceHolder.registerDatasource(datasource)这一行，将其设置为默认数据源。但是如果有多个数据源，只能在一个数据源里设置DatasourceHolder.registerDatasource(datasource)。
如果多个数据源都有事务的话，则需要指定事务模板。

- 配置Mysql数据库的数据源：

```
@Component[alias = "datasourcemysql", seedModuleName = "", seedPackageName = "std.database.sql"]
public open class DatasourceBeanMySql <: FactorySeed<Datasource> {
    public func getObject(): Datasource {
        return getDatasource()
    }
 
    func getDatasource() {
        let drv = DriverManager.getDriver("mysql").getOrThrow()
        let datasource = drv.open("HOST=xxxxxx;USER=xxxxx;PASSWD=xxxxxxx;DB=xxxxx;PORT=xxxxxx;UNIX_SOCKET=;CLIENT_FLAG=0")
        // 使用仓颉连接池
        let da=PooledDatasource(datasource)
        da.maxSize=100
        da.maxLifeTime=Duration.second*30
        da.maxIdleSize=10
        return datasource
    }
}
```

- 配置应用仓颉连接池的数据源：

```
@Component[alias = "datasourcepool", seedModuleName = "", seedPackageName = "std.database.sql"]
public open class DatasourceBeanPool <: FactorySeed<Datasource> {
    public func getObject(): Datasource {
        return getDatasource()
    }
 
    func getDatasource() {
        let drv = DriverManager.getDriver("mysql").getOrThrow()
        let datasource = drv.open("HOST=xxxxxx;USER=xxxxx;PASSWD=xxxxxxx;DB=xxxxx;PORT=xxxxxx;UNIX_SOCKET=;CLIENT_FLAG=0")
        // 使用仓颉连接池
        let da=PooledDatasource(datasource)
        da.maxSize=100
        da.maxLifeTime=Duration.second*30
        da.maxIdleSize=10
        ... //还可以配置其它参数
        return da
    }
}
```

- 配置应用spirit连接池的数据源：

```
@Component[alias = "datasourcepool2", seedModuleName = "", seedPackageName = "std.database.sql"]
public open class DatasourceBeanPool1 <: FactorySeed<Datasource> {
    public func getObject(): Datasource {
        return getDatasource()
    }
 
    func getDatasource() {
        let drv = DriverManager.getDriver("mysql").getOrThrow()
        let datasource = drv.open("HOST=xxxxxx;USER=xxxxx;PASSWD=xxxxxxx;DB=xxxxx;PORT=xxxxxx;UNIX_SOCKET=;CLIENT_FLAG=0")
        // 使用spirit连接池
        let poolSettings = Map<String, String>()
        poolSettings["maxConnections"] = "20"  // 最大连接数
        poolSettings["maxIdleConnections"] = "5" // 最大空闲连接数
        poolSettings["maxIdleTimeout"] = "600"  // 最大空间时间
        poolSettings["connectTimeout"] = "30"  // 连接超时时间
        poolSettings["maxLifetime"] = "1800"  // 最大存活时间
        poolSettings["healthCheckPeriod"] = "60" // healthcheck时间间隔
        poolSettings["poolType"] = "TinyPool" // 连接池类型
        let proxy = PoolDatasourceProxy(datasource, poolSettings)
        return proxy.getDatasource()
    }
}
```

#### 5.3.2 配置数据库连接对象
数据库对接当前采用工厂注入的方式，将ORM管理对象交给Silo的IOC容器，后续DAO层可以直接注入该对象来获取数据库操作对象。


```
@Component[alias = "sqlTemplate", seedModuleName = "", seedPackageName = "silo_spirit.silo.spirit"]
public open class SiloSqlSessionFactoryBean <: FactorySeed<SiloSpiritSqlSessionTemplate> {
    private var siloSqlSessionFactory = Option<SiloSpiritSqlSessionTemplate>.None
 
    let datasource: Datasource
    @Inject["datasource"] // 注入需要的某个数据源
    public init(datasource: Datasource) {
        this.datasource = datasource
    }
 
 
    public func getObject(): SiloSpiritSqlSessionTemplate {
        let newSiloSqlSessionFactory = DaoFactoryBuilder(ConfigType.Mybatis).build(
            "resources/spirit.xml", datasource, DataSourceRegister(datasource))
        newSiloSqlSessionFactory.getConfiguration().transactionFactory = ManagedTransactionFactory()
        return SiloSpiritSqlSessionTemplate(newSiloSqlSessionFactory)
    }
}
```

*注意*
数据源的配置需要手工修改为实际需要的数据源。
不同的数据源配置不对的连接对象。

BaseDao<T>

```
from cangjie_spirit import spirit.session.DaoSessionProxy
 
public abstract class BaseDao<T> {
    protected var sqlTemplate: SiloSpiritSqlSessionTemplate
 
    public init(sqlTemplate: SiloSpiritSqlSessionTemplate) {
        this.sqlTemplate = sqlTemplate
    }
 
    public func getMapper(sqlSession: DaoSessionProxy) {
        return this.sqlTemplate.getMapper<T>(sqlSession).getOrThrow()
    }
    
    public func getMapper() {
        return this.sqlTemplate.getMapper<T>().getOrThrow()
    }
}
 
````

通过上面的模板方法，我们可以构造具体的模型操作对象

```
@Component[alias ="userDao"]
public open class UserDao <: BaseDao<UserSqlIf> {
    @Inject["sqlTemplate"]
    public init(sqlTemplate: SiloSpiritSqlSessionTemplate) {
        super(sqlTemplate)
    }
 
    public func queryUserById(id: Int32): ?UserPO {
        let sqlSession = sqlTemplate.getSqlSession()
        let user = getMapper(sqlSession).selectUser(id)
        sqlTemplate.closeSqlSession(sqlSession)
        return user
    }
}
 
```

Dao获取mapper处理时，需要手动关闭连接，如果不关会造成连接泄露。如果用户想要更简单的写法，可以用下面的方式：


```
@Component[alias ="userDao"]
public open class UserDao <: BaseDao<UserSqlIf> {
    @Inject["sqlTemplate"]
    public init(sqlTemplate: SiloSpiritSqlSessionTemplate) {
        super(sqlTemplate)
    }
    
 
    public func queryUserById(id: Int32): ?UserPO {
        return getMapper(sqlSession).selectUser(id)
    }
}
```
或者用以下更直接的方式：

```
@Component[alias ="userDao"]
public open class UserDao <: BaseDao<UserSqlIf> {
    @Inject["sqlTemplate"]
    public init(sqlTemplate: SiloSpiritSqlSessionTemplate) {
        super(sqlTemplate)
    }
    
 
    public func queryUserById(id: Int32): ?UserPO {
        return sqlTemplate.select<UserPO>("UserSqlIf::queryUserById", id)
    }
}
```

<B>特别要注意在的是：</B>

如果操作数据库会出现异常时，如果插入数据违反了id唯一性，或者其它约束导致了失败，需要try...catch否则会导致连接不会正常关闭。比如insert语句，如果有id约束的话，正常的使用应该是：

```
    public func saveUser1(user: GonghangOP1): Bool {
       let sqlSession = sqlTemplate.getSqlSession()
        try {
            return getMapper(sqlSession).insertOP1(user)
        }catch(e: Exception) {
		    logger.error("insert failed")	
        } finally {
            sqlTemplate.closeSqlSession(sqlSession)
        }
        return false
    }

```

或者

```
    public func saveUser1(user: GonghangOP1): Bool {
        try {
            return getMapper(sqlSession).insertOP1(user)
        }catch(e: Exception) {
		    logger.error("insert failed")	
        }
        return false
    }

```

接下来，service层就可以绑定上面的dao，打通数据的持久化通道。

#### 5.3.3 配置事务
如果业务使用了事务时，需要配置事务管理器。通过工厂方式配置事务管理对象。如果有多个数据源，则需要在使用事务时指定事务管理对象，以免出现了数据源使用混乱。

```
@Component[alias ="siloManager", seedModuleName ="", seedPackageName ="silo_framework.silo.tx.core"]
public open class SiloTransactionManagerFactoryBean <: FactorySeed<SiloTransactionManager> {
 
    let datasource: Datasource
    @Inject["datasource"]
    public init(datasource: Datasource) {
        this.datasource = datasource
    }
 
    public func getObject(): SiloTransactionManager {
     return  SiloTransactionManagerImpl(datasource)
    }
}
```
如果有多个数据源，则配置多个事务管理器。

在使用时指定事务管理器：
```
@Tx[manager=siloManager1]
    public open func saveUserTest_exception(users: Array<UserDTO>): Bool {
        userdao.saveUser(UserTranslater.tranlateDTO(users[0]))
        throw Exception("rollback.....")
        return true
    }
 
```
只要在business(service)中任意一个方法里指定了事务管理器，则其它所有的方法都会使用这个事务管理器。

这样，每个事务的数据源就可以成功隔离。

### 5.4 编译&构建

- 执行./generate/silo_woods_generator 进行AOT解析，重新生成generated目录.
- 然后cjpm build进行编译

### 5.5 运行web容器

在根目录下运行start.sh脚本启动

```
zyq@DESKTOP-5N51AIN:~/cangjie_projects/cjWebAppDemo/packing/silo_demo$bash start.sh 
2023/11/14 19:07:34.921589 WARN Logger init db finish.
2023/11/14 19:07:34.922972 INFO Logger unnecessary config item:<ResultMap's type>.
2023/11/14 19:07:34.924618 INFO Logger Start cjWebServer, appName:cjWebAppDemo
```

### 5.6 访问

然后访问：
http://127.0.0.1:8081/rest/rest_demo/test/user?id=101

即可看到返回的用户信息。


## 6 依赖的组件导航

- woods: 见[woods用户手册.pdf](doc/woods%E7%94%A8%E6%88%B7%E6%89%8B%E5%86%8C.pdf)
- silo-framework: 见[silo-framework用户手册.pdf](doc/silo-framework%E7%94%A8%E6%88%B7%E6%89%8B%E5%86%8C.pdf)
- spirit: 见[spirit用户手册.pdf](doc/spirit%E7%94%A8%E6%88%B7%E6%89%8B%E5%86%8C.pdf)

## 7 FAQ
### 7.1 启动了web服务，但是127.0.0.1或者localhost无法访问 <a name="FAQ7.1"></a>

在wsl启动web服务，在windows里无法访问:

![image-20231120162001777](http://image.huawei.com/tiny-lts/v1/images/d566747fc8b940c4d867c0ec18ac0134_567x321.png)

**解决办法：**

用管理员启动本地终端（例如powershell），键入命令：
```
> wsl --shutdown
> netsh winsock reset
> netsh int ip reset all
> netsh winhttp reset proxy
> ipconfig /flushdns
```
然后重启即可。 方法转载于：https://zhuanlan.zhihu.com/p/397528992

### 7.2 AOT解析后（cjpm build 或者执行generate/silo_woods_generator后）, cjpm build报错：找不到模型

编译时找不到模型的定义，报错如下：
    ![img](http://image.huawei.com/tiny-lts/v1/images/b3d631167bb340d5c27f12e2b4b54046_882x126.png)

**原因：**

在controller或者service（即编写路由的类）中引入时没有引入具体的模型类或者引用了*号，如下
> import user.model.*

**解决办法：**

在controller或者service（即编写路由的类）中引入时，需要引入具体的模型类，而不能引入*。如：
> import user.model.User

### 7.3 silo_demo工程编译报opengauss错误

报错如下：
```
/usr/bin/ld: /opt/CI/code/cjWebAppDemo/packing/silo_demo/libs/opengauss/libopengauss_pgconn.a(pgconn.o):(.data+0x5460): undefined reference to `EVP_sm3'
/usr/bin/ld: /opt/CI/code/cjWebAppDemo/packing/silo_demo/libs/opengauss/libopengauss_pgconn.a(pgconn.o):(.data+0x5468): undefined reference to `EVP_MD_CTX_new'
/usr/bin/ld: /opt/CI/code/cjWebAppDemo/packing/silo_demo/libs/opengauss/libopengauss_pgconn.a(pgconn.o):(.data+0x5470): undefined reference to `EVP_MD_CTX_reset'
/usr/bin/ld: /opt/CI/code/cjWebAppDemo/packing/silo_demo/libs/opengauss/libopengauss_pgconn.a(pgconn.o):(.data+0x5478): undefined reference to `EVP_MD_CTX_free'
```

**原因：**

仓颉SDK需要配置openssl

**解决办法：**

参考《仓颉语言用户指南》的附录章节中关于OpenSSL的内容，进行安装
