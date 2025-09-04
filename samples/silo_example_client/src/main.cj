package silo_demo_2024

import silo_boot_core.autoconfigure.SiloBootApplication
import silo_boot_core.SiloApplicationContext
import silo_boot_core.SiloApplication
import silo_demo_2024.generated.silo_ioc_initialization.*

@SiloBootApplication
public class CJWebAppDemoApplication <: SiloApplicationContext {}

public let application = CJWebAppDemoApplication()

main(args: Array<String>): UInt64 {
    SiloApplication.run(application, args)
   
}
