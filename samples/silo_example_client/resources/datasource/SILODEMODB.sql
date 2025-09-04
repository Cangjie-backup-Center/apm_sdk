DROP TABLE silo_user_info;
CREATE TABLE silo_user_info (
    user_id bigint NOT NULL,
    user_name VARCHAR(180),
    user_sex bigint,
    CONSTRAINT silo_user_info_PK_SYS PRIMARY KEY (user_id)
);
insert into silo_user_info(user_id,user_name,user_sex) values(18888881111,'测试用户1',1);
insert into silo_user_info(user_id,user_name,user_sex) values(18888882222,'测试用户2',2);

DROP TABLE silo_dish_info;
CREATE TABLE silo_dish_info (
    dish_id bigint NOT NULL,
    dish_name VARCHAR(180),
    dish_price bigint NOT NULL,
    dish_stock bigint NOT NULL,
    dish_price1 Decimal,
    CONSTRAINT silo_dish_info_PK_SYS PRIMARY KEY (dish_id)
);
insert into silo_dish_info(dish_id,dish_name,dish_price,dish_stock) values(1,'牛排',1,100);
insert into silo_dish_info(dish_id,dish_name,dish_price,dish_stock) values(2,'羊排',2,200);

DROP TABLE silo_order_info;
CREATE TABLE silo_order_info (
    order_id bigint NOT NULL,
    user_id bigint,
    order_amount bigint,
    CONSTRAINT silo_order_info_PK_SYS PRIMARY KEY (order_id)
);
insert into silo_order_info(order_id,user_id,order_amount) values(1,123456,10);

DROP TABLE silo_order_detail_info;
CREATE TABLE silo_order_detail_info (
    order_id bigint NOT NULL,
    dish_id bigint NOT NULL,
    dish_count bigint NOT NULL,
    CONSTRAINT silo_order_detail_info_PK_SYS PRIMARY KEY (order_id, dish_id)
);