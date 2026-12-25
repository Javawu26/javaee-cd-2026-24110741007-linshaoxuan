# GradeFlow 班级学生成绩管理系统

GradeFlow 是一个面向单个班级的成绩管理 Web 应用。教师可以在一个页面里查看班级情况、维护学生名册、批量录入六个科目的成绩并导出成绩单；学生登录后只能看到自己的成绩、排名和班级总体情况。项目使用 Java EE 8 的 Servlet/JSP 技术栈，数据持久化到本机 MySQL。

## 题目与项目名称

- 题目：班级学生成绩管理系统
- 项目名称：GradeFlow

## 功能概览

### 教师端

- 教师工作台：查看班级平均分、及格率、优秀率、各科概览、排名靠前的学生和需要关注的学生。
- 学生档案：按姓名或学号搜索学生，新增学生，修改姓名和性别，删除学生，查看单个学生的完整成绩。
- 成绩录入：在同一张表中录入或修改全班学生的六科成绩，保存前检查分数格式和取值范围。
- 班级分析：查看班级统计、学科横向对比、分数段分布、完整排名和每名学生的记录情况。
- 学生详情：查看各科成绩、总分、平均分、班级排名和账号状态。
- 密码管理：把学生的登录密码重置为默认密码。
- 导出成绩：下载带 UTF-8 BOM 的 CSV 文件，直接用 Excel 打开不会乱码。
- 操作记录：学生变更、成绩保存、密码重置和成绩导出都会写入最近动态。

### 学生端

- 个人概览：查看平均分、及格率、班级排名以及与班级平均分的差距。
- 我的成绩单：查看六科成绩、优势科目、需要提升的科目和简单的学习建议。
- 班级参照：只显示班级总体数据，不暴露其他学生的个人成绩。
- 导出个人成绩单：只导出当前学生自己的记录。
- 修改密码。

### 通用

- 教师、学生两种角色，登录后才能访问受保护页面，教师功能不能由学生账号调用。
- 密码使用 PBKDF2-HMAC-SHA256 加盐保存，数据库不保存明文密码。
- 学生新增和修改、成绩保存都有服务端校验，错误信息会回到当前表单。
- 支持 404、500 错误页，提供登录失败提示和退出登录。
- 页面采用响应式布局，桌面、平板和手机浏览器都可以使用。

## 技术栈

| 层次 | 技术 |
| --- | --- |
| 语言 | Java 8 |
| Web 规范 | Java EE 8（Servlet 4.0、JSP 2.3） |
| Web 容器 | Apache Tomcat 9.x |
| 构建 | Apache Maven 3.9.x，war 打包 |
| 数据库 | MySQL 8.0.16 及以上 |
| 数据访问 | JDBC、PreparedStatement、MySQL Connector/J 8.0.33 |
| 视图 | JSP、JSP Scriptlet、HTML5、CSS3、原生 JavaScript |
| 测试与运行环境 | 本机 JDK 8、Tomcat 9.0.122、MySQL 8.0.46、Maven 3.9.16 |

项目没有引入 Spring、MyBatis、前端构建工具或 CDN，页面所需的样式、脚本和 SVG 图标都在 `src/main/webapp` 内。

## 运行环境

- JDK 8，`JAVA_HOME` 指向 JDK 安装目录。
- Apache Maven 3.9 或更高版本。
- Apache Tomcat 9.x。项目使用 `javax.servlet.*`，不能部署到 Tomcat 10。
- MySQL 8.0.16 或更高版本，服务已启动。
- 可访问 8080 端口。

以下命令以当前这台 Windows 开发机为例：

```bat
set JAVA_HOME=C:\Program Files\Java\java-1.8.0\jdk1.8.0_481
set CATALINA_HOME=D:\apache-tomcat-9.0.122
```

如果 Maven 没有加入 `PATH`，可以直接使用完整路径 `D:\apache-maven-3.9.16\bin\mvn.cmd`。

## 数据库初始化

本项目使用独立数据库 `gradeflow_class_db` 和独立账号 `gradeflow_class_app`。应用账号只拥有这个库的 `SELECT`、`INSERT`、`UPDATE`、`DELETE` 权限，不使用 root 运行应用。

1. 确认 MySQL 服务已经启动。
2. 打开 `cmd`，进入项目的 `db` 目录。
3. 用管理员账号执行初始化脚本：

```bat
cd /d "D:\AI\DeepSeek Harness\dsh-workspace\GradeFlow\db"
mysql --default-character-set=utf8mb4 -u root -p < gradeflow_class_init.sql
```

脚本会创建数据库、7 张 `gf_` 表、演示数据和应用账号。首次执行会有一行提示输入 root 密码；密码只用于建库，不会写入项目。脚本中的建表语句使用 `IF NOT EXISTS`，种子数据使用 `INSERT IGNORE`，在已经初始化过的库上重复执行不会覆盖已有业务数据。

4. 检查结果：

```bat
mysql -u gradeflow_class_app -p -e "USE gradeflow_class_db; SELECT COUNT(*) AS students FROM gf_students; SELECT COUNT(*) AS scores FROM gf_scores; SHOW TABLES;"
```

默认应看到 10 名学生、60 条成绩和 7 张表。新项目的演示数据是：启明中学、高二（1）班、期中考试，六个科目分别为语文、数学、英语、物理、化学、生物。

### 连接配置

默认连接信息在 `src/main/java/com/gradeflow/store/Database.java`：

- URL：`jdbc:mysql://127.0.0.1:3306/gradeflow_class_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true`
- 用户名：`gradeflow_class_app`
- 默认密码：`GradeFlowClass2026App`

部署到其他电脑或更换数据库密码时，建议用环境变量覆盖，不改源码：

```bat
set GRADEFLOW_DB_URL=jdbc:mysql://127.0.0.1:3306/gradeflow_class_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true
set GRADEFLOW_DB_USER=gradeflow_class_app
set GRADEFLOW_DB_PASSWORD=你的数据库密码
```

仓库里的默认密码只适合本地教学演示。正式部署前应更换数据库密码，并把新密码放到环境变量或容器密钥中。

## 构建与运行

1. 在项目根目录执行离线构建：

```bat
cd /d "D:\AI\DeepSeek Harness\dsh-workspace\GradeFlow"
set JAVA_HOME=C:\Program Files\Java\java-1.8.0\jdk1.8.0_481
D:\apache-maven-3.9.16\bin\mvn.cmd -o clean package
```

生成的文件是 `target\gradeflow.war`。如果本机的 Maven 仓库已经包含依赖，`-o` 可以避免联网下载。

2. 把 WAR 放到 Tomcat 的 `webapps` 目录：

```bat
copy /Y target\gradeflow.war %CATALINA_HOME%\webapps\gradeflow.war
```

3. 启动 Tomcat：

```bat
%CATALINA_HOME%\bin\startup.bat
```

4. 浏览器访问：

```text
http://localhost:8080/gradeflow/
```

5. 检查应用和数据库连接：

```text
http://localhost:8080/gradeflow/health
```

正常时返回 JSON，`database` 为 `UP`，`databaseMessage` 为 `SELECT 1 OK`。

如果 8080 端口已被其他程序占用，可以修改 Tomcat 的 `conf/server.xml` 中的 Connector 端口，或者使用单独的 CATALINA_BASE 运行本项目。

## 演示账号

| 角色 | 账号 | 密码 | 说明 |
| --- | --- | --- | --- |
| 教师 | `teacher` | `123456` | 可访问教师工作台、成绩录入、学生管理和班级分析 |
| 学生 | `20260101` | `123456` | 王梓涵，学生演示账号 |
| 学生 | `20260102` 至 `20260110` | `123456` | 其余 9 名演示学生 |

登录页的“教师演示”和“学生演示”按钮会填入表里的教师账号和 20260101 学生账号。演示学生密码相同，但数据库里保存的是各自的随机盐值和 PBKDF2 散列。

## 页面入口

| 地址 | 需要登录 | 说明 |
| --- | --- | --- |
| `/login` | 否 | 登录 |
| `/dashboard` | 是 | 教师工作台或学生概览 |
| `/scores` | 教师 | 成绩录入 |
| `/students` | 教师 | 学生名册 |
| `/students/form` | 教师 | 新增或编辑学生 |
| `/students/detail?id=学生编号` | 教师 | 学生成绩档案 |
| `/analysis` | 教师 | 班级分析 |
| `/my-scores` | 学生 | 个人成绩单 |
| `/profile` | 是 | 账号资料和修改密码 |
| `/export` | 是 | 教师导出全班 CSV，学生导出本人 CSV |
| `/logout` | 是 | 退出登录 |
| `/health` | 否 | 应用和数据库健康检查 |

页面中的教师链接使用相对路径，部署在 `/gradeflow` 上下文时可以直接点击。表单提交均使用 UTF-8。

## 目录说明

```text
GradeFlow/
├── db/
│   └── gradeflow_class_init.sql        建库、建表、演示数据、应用账号和授权
├── docs/
│   ├── 需求/
│   │   └── 需求规格说明书.docx
│   ├── 设计/
│   │   ├── 架构设计说明书.docx
│   │   ├── 数据库设计说明书.docx
│   │   └── 接口清单.docx
│   └── 测试/
│       ├── 测试用例集.docx
│       ├── 测试报告.docx
│       └── 缺陷登记与回归记录.docx
├── src/main/java/com/gradeflow/
│   ├── model/                          学生、科目、账号、统计等数据模型
│   ├── store/
│   │   ├── Database.java               JDBC 连接和环境变量配置
│   │   └── GradeStore.java             内存快照、统计计算和 MySQL 持久化
│   ├── util/                           密码散列、CSV 转义、页面辅助方法
│   └── web/                            Servlet、Filter、Listener
├── src/main/webapp/
│   ├── WEB-INF/views/                  登录、工作台、成绩、学生、分析等 JSP
│   ├── WEB-INF/web.xml                 Servlet 4.0 部署描述
│   ├── assets/css/app.css              页面样式
│   ├── assets/js/app.js                成绩表互动、确认弹窗等脚本
│   ├── index.jsp                       跳转到登录页
│   └── favicon.svg
├── AI_LOG.md                           AI 协作记录
├── pom.xml                             Maven 构建配置
├── .gitignore
└── README.md
```

`docs` 目录下按需求、设计、测试分组的 7 份 Word 文档是本项目的配套交付材料。源码不依赖文档即可构建；文档中的数据以 `db/gradeflow_class_init.sql` 和实际运行结果为准。

## 配套文档

- [需求规格说明书](docs/需求/需求规格说明书.docx)：角色、用例、功能和非功能需求、验收标准。
- [架构设计说明书](docs/设计/架构设计说明书.docx)：分层、模块、部署和架构决策记录。
- [数据库设计说明书](docs/设计/数据库设计说明书.docx)：ER 图、表结构、约束、初始化和备份。
- [接口清单](docs/设计/接口清单.docx)：页面接口、参数、响应和错误处理。
- [测试用例集](docs/测试/测试用例集.docx)：测试数据、覆盖范围和具体用例。
- [测试报告](docs/测试/测试报告.docx)：测试环境、执行结果和缺陷情况。
- [缺陷登记与回归记录](docs/测试/缺陷登记与回归记录.docx)：缺陷详情、修复和回归结果。

## 常见问题

**启动时报数据库连接失败。** 先确认 MySQL 服务已经启动，再检查 `gradeflow_class_app` 的密码是否和 `Database.java` 或环境变量中的值一致。可以在 Tomcat 日志中搜索 `数据库操作失败` 或 `数据库尚未初始化`。

**页面显示 500，提示表不存在。** 多半是只创建了空库，或者导入脚本时中途失败。重新执行 `db/gradeflow_class_init.sql`，再用 `SHOW TABLES` 查看 `gf_` 开头的表。

**Tomcat 启动时报 `javax.servlet` 找不到。** 检查使用的是不是 Tomcat 9。Tomcat 10 使用的是 `jakarta.servlet`，本项目不能直接运行在 Tomcat 10 上。

**端口被占用。** 8080 被占用时修改 Connector 端口；Tomcat 的关闭端口默认是 8005，同时运行多个 Tomcat 时需要把 `Server port` 改成其他值。

**中文显示异常。** 数据库、表和连接都使用 `utf8mb4` / UTF-8，导入脚本时要加 `--default-character-set=utf8mb4`。页面提交乱码时，检查 JSP 和 `web.xml` 的编码设置是否被改动。

**登录页演示按钮的账号和数据库不一致。** 登录页使用的快捷账号来自 `login.jsp`，种子数据在 `db/gradeflow_class_init.sql`。修改演示学号时两处要同步，否则按钮可以填入但登录会失败。

**导出 CSV 打开是乱码。** 导出文件带 UTF-8 BOM。如果仍乱码，检查浏览器有没有把下载内容识别为 HTML，或者确认没有改动 `ExportServlet` 中的字符集设置。

## AI 工具使用说明

本项目在开发过程中使用了 DeepSeek Harness 编码助手（deepseek-flash 模型）辅助完成以下工作：

- 梳理代码中的页面、接口、表结构和统计口径，生成新数据库的演示数据与密码散列；
- 起草数据库初始化脚本、README、需求与设计文档、测试用例和测试报告的结构；
- 辅助编写文档生成与排版脚本，以及部分测试请求的构造。

代码是否能够编译、页面是否可以访问、成绩统计是否正确，均以本机实际构建和测试结果为准。项目中的学生姓名、学校、班级和成绩都是虚构的演示数据；AI 没有处理任何真实学生的个人信息或成绩。测试报告只记录实际执行过的检查，未执行的浏览器兼容性、并发和安全渗透测试在报告中作为限制说明，不写成通过。

使用 AI 生成的内容经过项目维护者复核后再提交，具体协作过程见 [AI_LOG.md](AI_LOG.md)。若需要替换成本人所在班级的数据，请同步修改数据库脚本、README 中的演示账号以及相关文档，避免页面提示和实际数据不一致。
