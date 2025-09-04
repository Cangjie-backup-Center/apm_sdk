import std.process.*
import std.collection.*
import std.fs.*
import std.env.*

@When[os == "Windows"]
let osFlag = "windows"
@When[os == "Linux"]
let osFlag = "linux"
@When[os == "macOS"]
let osFlag = "macOS"

func stagePreBuild(): Int64 {
    println("PRE-BUILD")
    println("start to generate codes")

    let pathVariable = if(osFlag == "windows"){
        "PATH"
    } else{
        "LD_LIBRARY_PATH"
    }
    
    var ldPath = ""
    if(osFlag == "windows"){
        ldPath = ldPath + ".\\libs\\cjbasket;"
        ldPath = ldPath + ".\\libs\\ognl4cj;"
        ldPath = ldPath + ".\\libs\\dslcore;"
        ldPath = ldPath + ".\\libs\\antlr4;"
        ldPath = ldPath + ".\\libs\\aspectj4cj;"
        ldPath = ldPath + ".\\libs\\silo_boot_api;"
        ldPath = ldPath + ".\\libs\\crystal;"
        ldPath = ldPath + ".\\libs\\web_socket_server;"
        ldPath = ldPath + ".\\libs\\rest_server;"                       
    }else{
        ldPath = ldPath + "./libs/cjbasket:"
        ldPath = ldPath + "./libs/ognl4cj:"
        ldPath = ldPath + "./libs/dslcore:"
        ldPath = ldPath + "./libs/antlr4:"
        ldPath = ldPath + "./libs/aspectj4cj:"
        ldPath = ldPath + "./libs/silo_boot_api:"
        ldPath = ldPath + "./libs/crystal:"
        ldPath = ldPath + "./libs/web_socket_server:"
        ldPath = ldPath + "./libs/rest_server:"                       
    }
    ldPath = ldPath + getVariable(pathVariable).getOrDefault{""}
    let variables= getVariables()
    let env=HashMap<String,String>()
    for(variable in variables){
        env.add(variable[0],variable[1])
    }
    env.add(pathVariable, ldPath)
    setVariable(pathVariable, ldPath)
    println( "${pathVariable}=${getVariable(pathVariable).getOrDefault{""}}")
    execute("./boot/silo_boot_starter", [],environment: env)
}

func stagePostBuild(): Int64 {
    println("POST-BUILD")
    0
}

main(): Int64 {
    match (getCommandLine()[1]) {
        case "pre-build" => stagePreBuild()
        case "post-build" => stagePostBuild()
        case _ => 0
    }
}
