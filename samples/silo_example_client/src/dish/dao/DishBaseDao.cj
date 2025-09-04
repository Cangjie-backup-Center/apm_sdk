package silo_demo_2024.dish.dao

internal import cangjie_spirit.spirit.session.DaoSessionProxy

public abstract class DishBaseDao<T> {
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
