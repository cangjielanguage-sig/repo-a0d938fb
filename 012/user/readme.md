# 说明
本项目只是一个用来展示如何用仓颉开发WEB服务项目的简单例子。

本项目的utility模块是为了完成这个项目从作者正在开发的一个名为fountain的服务器开发工具库项目中提取出来的一部分代码，它不是功能完全的MVC和ORM，要达到功能完全还要做非常多的工作，欢迎读者在此基础上做二次开发。

fountain项目正在紧锣密鼓地开发中，即将开源，敬请期待。

# 数据库名

- favorite
# 表结构
## 用户表
```sql
create table favorite_user_info(
    `id` bigint not null auto_increment,
    `name` varchar(32) not null default '' comment '用户名',
    `password` varchar(24) not null default '' comment '密码md5',
    primary key (`id`),
    unique key `user_name`(`name`)
)ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
```
## 收藏
```sql
create table favorite(
    `id` bigint not null auto_increment,
    `user_id` bigint not null,
    `url` varchar(128) not null comment '收藏的链接',
    `md5` varchar(24) not null comment 'url md5',
    `save_time` timestamp not null default current_timestamp,
    primary key (`id`),
    index favorite_user(user_id),
    unique key `favorite_md5`(`md5`)
)ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_bin;
```

## 使用

### 注册
```sh
curl -XPOST -H'Connection:close' -H'Content-Type:application/x-www-form-urlencoded' -d'name=bob&password=123456' http://localhost:8888/user/registry
```
- 响应
```json
{"status":1}
```

### 登录
```sh
curl -XPOST -H'Connection:close' -H'Content-Type:application/x-www-form-urlencoded' -d'name=bob&password=123456' http://localhost:8888/user/session
```
- 响应
```json
{
    "status":1,
    "fields":{
        "jwt":"eyJhbGciOiJIUzEifQ==.eyJleHAiOjE3MjkzMTA0MTIxODQsInVzZXJJZCI6OX0=.k+a5NKKas2Gc31Y3Epp8GMl/cjE="
    }
}
```

### 注销登录
```sh
curl -XDELETE -H'Connection:close' -H'Content-Type:application/x-www-form-urlencoded' -H'Aut
horization:eyJhbGciOiJIUzEifQ==.eyJleHAiOjE3MjkzMTAzNjIwNTUsInVzZXJJZCI6OX0=.kJF9BcEpIVINXinQ/Mh0eZrFTgQ=' -d'name=bob&password=123456' http://localhost:8888/user/session
```
- 响应
```json
{"status":1}
```

### 添加收藏
```sh
curl -XPOST -H'Connection:close' -H'Content-Type:application/x-www-form-urlencoded' -H'Authorization:eyJhbGciOiJIUzEifQ==.eyJleHAiOjE3MjkzMTAzNjIwNTUsInVzZXJJZCI6OX0=.kJF9BcEpIVINXinQ/Mh0eZrFTgQ=' -d'url=www.baidu.com' http://localhost:8888/user/favorite
```
- 响应
```json
{
    "status":1,
    "fields":{
        "id":9
    }
}
```

### 分页查询收藏
```sh
curl -XGET -H'Connection:close' -H'Content-Type:application/x-www-form-urlencoded' -H'Authorization:eyJhbGciOiJIUzEifQ==.eyJleHAiOjE3MjkzMTY1MzkzMzUsInVzZXJJZCI6OX0=.tSZkhqhDRuDFEgMo/JnS8cb4VcQ=' http://localhost:8888/user/favorite/1/10
```
- 响应
```json
{
    "statis":1,
    "list":[
        {
            "userId":9,
            "url":"www.baidu.com",
            "saveTime":"2024-10-19 12:44:18"
        }
    ]
}
```

### 删除收藏
```sh
curl -XDELETE -H'Connection:close' -H'Authorization:eyJhbGciOiJIUzEifQ==.eyJleHAiOjE3MjkzMTY1MzkzMzUsInVzZXJJZCI6OX0=.tSZkhqhDRuDFEgMo/JnS8cb4VcQ=' http://localhost:8888/user/favorite/9
```
-   响应

```jon
{"status":1}
```