import api.resource.Attributes
import sdk.resource.SdkResource
from serialization import serialization.*
from encoding import json.*
import sdk.common.util.CommonUtils
from std import regex.*
from std import collection.HashMap
from std import sync.AtomicInt64

main(): Unit {
    let attr = Attributes.of("aaaa", true).addInt("aaaa1", 123).addFloat("aaaa2", 123.0).addString("aaaa3", "asdad")
    println(attr.toString())
    println(SdkResource.create())

    let dm = DataModelStruct().add(field<String>("name", "bbb"))
    let o = dm.toJson().asObject()

    o.put("attributes", attr.otSerialize())

    println(o)

    println(CommonUtils.nanoString(CommonUtils.unixTimeStamp()))
    println(CommonUtils.nano(CommonUtils.unixTimeStamp()))

    let a = ("aaa", true)

    let regex = Regex("^http[s]?://.*")
    if (regex.matches("httpd://192.168.1.41:8900/api/v1/traces").isNone()) {
        // throw UnsupportedException("connector host not valid.")
    }

    let a1 = A()
    println(a1.tracestate)
    let c = C(B(a1.tracestate, "aaa"))
    c.test()
    println(a1.tracestate)

    for (x in (0..10)) {
        match (x) {
            case 5 =>
                println("&&&&${x}&&&&")
                break
            case _ =>
                println("bbbbbbbb${x}bbbbbbbbb")
                continue
        }
    }
    let ato = AtomicInt64(0)

    println(ato.fetchAdd(1))
}
class A {
    let tracestate: HashMap<String, String> = HashMap<String, String>()
    public init() {
        tracestate.put("aaa", "bbb")
        tracestate.put("ccc", "ddd")
    }
}

class B {
    public let tracestate: HashMap<String, String>
    public let ins: String
    public init(tracestate: HashMap<String, String>, ins: String) {
        this.tracestate = tracestate
        this.ins = ins
    }
}

class C {
    public let b: B
    public init(b: B) {
        this.b = b
    }
    public func test() {
        b.tracestate.put("eee", "555555")
    }
}
