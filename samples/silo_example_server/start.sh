export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:./libs/cjbasket
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:./libs/ognl4cj
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:./libs/antlr4
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:./libs/dslcore
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:./libs/aspectj4cj
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:./libs/silo_boot_api
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:./libs/crystal
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:./libs/web_socket_server
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:./libs/rest_server
export LD_LIBRARY_PATH=${LD_LIBRARY_PATH}:../../build/release/apm_sdk
export tLD_LIBRARY_PATH=${LD_LIBRARY_PATH}:${CANGJIE_STDX_PATH}/stdx
./target/release/bin/main
