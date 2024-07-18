package dish.service

from silo_aop import silo.aop.macros.*
from silo_seeds import silo.seeds.macros.{Component, Inject}
from silo_spirit import silo.spirit.SiloSqlSessionTemplate
from cangjie_spirit import spirit.session.factory.*
from std import collection.*
import dish.mapper.*
import dish.entity.*
import dish.dao.*
import config.TelemetryConfig
from apm_sdk import api.trace.ITracer
from apm_sdk import api.trace.TraceHolder
from apm_sdk import macros.ApmSpan
from apm_sdk import api.trace.IScope