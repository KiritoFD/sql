# 实验三截图清单（按提交要求顺序）

> 说明：若当前容器中的 MySQL 服务无法正常拉起，可在本地 MySQL 8.0 环境按 `lab3_library.sql` 顺序执行并截图。

## 0. 先安装依赖（MySQL 8.0+）
在可联网的 Ubuntu/Debian 机器执行：

```bash
bash setup_mysql_dependency.sh
```

若遇到 `mysql-server` 在容器里安装失败，可仅保留 `mysql` 客户端并连接你本地/实验机的 MySQL 服务继续完成实验。

建议优先使用 socket 方式连接：`mysql -u root --socket=/run/mysqld/mysqld.sock`。

## 一、数据准备（10%）
1. `DESC student;`
2. `DESC book;`
3. `DESC borrow;`
4. `SELECT * FROM student ORDER BY student_id;`
5. `SELECT * FROM book ORDER BY book_id;`
6. `SELECT * FROM borrow ORDER BY borrow_id;`

## 二、复杂数据查询（40%）
按脚本中的 10 条查询依次执行，每条截图包含：
- SQL 代码
- 查询结果

## 三、数据完整性约束（15%）
1. 三张表完整建表语句：
   - `SHOW CREATE TABLE student;`
   - `SHOW CREATE TABLE book;`
   - `SHOW CREATE TABLE borrow;`
2. 主键冲突插入失败
3. 年龄域约束失败
4. 更新借阅记录为不存在 student_id 失败
5. 外键失败（student_id 不存在）
6. 外键失败（book_id 不存在）

## 四、触发器（10%）
1. 创建触发器代码 + 执行结果
2. 借阅成功案例（未超过 3 本）
3. 借阅失败案例（超过 3 本）

## 五、数据安全性（25%）
1. root 创建 teacher/student_user，授权 teacher 全库权限（含 `WITH GRANT OPTION`）
2. teacher 插入新书
3. student_user 初次查询 book（预期失败）
4. teacher 授予 student_user 查询 book 权限
5. student_user 查询 book（预期成功）
6. teacher 回收 student_user 查询权限
7. student_user 再次查询 book（预期失败）
8. root 创建视图 `v_book_name` 并授权 student_user
9. student_user 查询视图（预期成功）

## 六、排版建议
- 每张截图顶部注明：题号 + 小题序号（如：`2-7`）。
- 裁掉无关工具栏与桌面内容，仅保留 SQL 与结果区域。
- 统一字号与缩放，保证可读性。
- 最终按顺序合并为一个 PDF 后提交。
