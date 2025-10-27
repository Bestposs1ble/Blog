# 🚀 快速开始指南

完整的从零开始部署博客系统指南。

## 📋 前置要求

确保你的系统已安装以下软件：

- **Node.js** >= 14.x ([下载地址](https://nodejs.org/))
- **MySQL** >= 5.7 ([下载地址](https://dev.mysql.com/downloads/mysql/))
- **npm** 或 **yarn** (随 Node.js 安装)
- **Git** (用于克隆项目)

验证安装：
```bash
node --version    # 应该显示 v14.x.x 或更高
npm --version     # 应该显示 6.x.x 或更高
mysql --version   # 应该显示 5.7.x 或更高
```

---

## 📥 步骤 1: 获取代码

### 方式一：克隆仓库
```bash
git clone <repository-url>
cd blog
```

### 方式二：下载压缩包
下载并解压项目文件到本地目录。

---

## 🗄️ 步骤 2: 配置数据库

### 1. 启动 MySQL 服务

**Windows**:
```bash
net start mysql
```

**macOS** (使用 Homebrew):
```bash
brew services start mysql
```

**Linux**:
```bash
sudo systemctl start mysql
# 或
sudo service mysql start
```

### 2. 登录 MySQL

```bash
mysql -u root -p
# 输入 root 密码
```

### 3. 执行建表脚本

```sql
-- 在 MySQL 命令行中执行
source /path/to/project/backend/schema.sql;

-- 或者直接执行 SQL 文件
exit;
mysql -u root -p < backend/schema.sql
```

### 4. 验证数据库

```sql
-- 登录 MySQL
mysql -u root -p

-- 查看数据库
SHOW DATABASES;

-- 使用博客数据库
USE blog_db;

-- 查看表
SHOW TABLES;

-- 应该看到以下表：
-- +-------------------+
-- | Tables_in_blog_db |
-- +-------------------+
-- | access_logs       |
-- | articles          |
-- | profile           |
-- | users             |
-- +-------------------+
```

---

## ⚙️ 步骤 3: 配置后端

### 1. 进入后端目录

```bash
cd backend
```

### 2. 安装依赖

```bash
npm install
```

如果遇到网络问题，可以使用淘宝镜像：
```bash
npm install --registry=https://registry.npmmirror.com
```

### 3. 配置环境变量

```bash
# 复制环境变量模板
cp .env.example .env.development

# 编辑配置文件
# Windows: notepad .env.development
# macOS/Linux: nano .env.development
# 或使用你喜欢的编辑器
```

修改 `.env.development` 文件内容：

```env
# 数据库配置
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=你的MySQL密码
DB_NAME=blog_db

# JWT 密钥 (请修改为随机字符串)
JWT_SECRET=your_super_secret_jwt_key_change_this_in_production

# 服务器配置
NODE_ENV=development
PORT=3001
```

### 4. 启动后端服务

```bash
node app.js
```

看到以下输出表示成功：
```
Server running at http://localhost:3001
```

### 5. 测试后端

打开新的终端窗口，执行：
```bash
curl http://localhost:3001/api/article
# 应该返回空数组: {"code":0,"data":[]}
```

或在浏览器访问：
```
http://localhost:3001/api/article
```

---

## 🎨 步骤 4: 配置前端

### 1. 打开新终端，进入前端目录

```bash
cd frontend
```

### 2. 安装依赖

```bash
npm install
```

这一步可能需要较长时间（5-10分钟），请耐心等待。

### 3. 启动前端服务

```bash
npm start
```

等待编译完成，浏览器会自动打开：
```
http://localhost:3000
```

如果没有自动打开，手动访问上述地址。

---

## 👤 步骤 5: 创建管理员账号

### 方式一：使用 API 工具 (推荐)

使用 [Postman](https://www.postman.com/) 或 [curl](https://curl.se/)：

```bash
curl -X POST http://localhost:3001/api/user/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "admin123"
  }'
```

成功响应：
```json
{
  "code": 0,
  "msg": "注册成功"
}
```

### 方式二：直接插入数据库

```sql
-- 登录 MySQL
mysql -u root -p blog_db

-- 插入管理员账号 (密码: admin123)
INSERT INTO users (username, password) VALUES 
('admin', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy');
```

---

## 🎉 步骤 6: 开始使用

### 1. 登录管理后台

访问：`http://localhost:3000/login`

输入账号密码：
- 用户名: `admin`
- 密码: `admin123`

### 2. 发布第一篇文章

1. 登录后自动跳转到管理后台
2. 点击"新增文章"按钮
3. 填写标题和内容
4. （可选）上传封面图
5. 点击"提交"保存

### 3. 查看博客首页

访问：`http://localhost:3000`

你应该能看到刚刚发布的文章。

---

## 🔧 常见问题排查

### 问题 1: 数据库连接失败

**错误信息**:
```
Error: connect ECONNREFUSED 127.0.0.1:3306
```

**解决方法**:
1. 检查 MySQL 服务是否运行
2. 验证 `.env.development` 中的数据库配置
3. 确认数据库端口是否为 3306

### 问题 2: 前端无法连接后端

**错误信息**:
```
Network Error
```

**解决方法**:
1. 确认后端服务正在运行 (http://localhost:3001)
2. 检查浏览器控制台的错误信息
3. 验证 CORS 配置

### 问题 3: 依赖安装失败

**错误信息**:
```
npm ERR! code ENETUNREACH
```

**解决方法**:
```bash
# 使用淘宝镜像
npm config set registry https://registry.npmmirror.com

# 重新安装
npm install
```

### 问题 4: 端口被占用

**错误信息**:
```
Error: listen EADDRINUSE: address already in use :::3001
```

**解决方法**:

**Windows**:
```bash
# 查找占用端口的进程
netstat -ano | findstr :3001

# 结束进程 (替换 PID)
taskkill /PID <进程ID> /F
```

**macOS/Linux**:
```bash
# 查找并结束进程
lsof -ti:3001 | xargs kill -9
```

或者修改端口号：
- 后端: 编辑 `backend/app.js` 最后一行
- 前端: 创建 `frontend/.env` 文件添加 `PORT=3002`

### 问题 5: 上传图片失败

**错误信息**:
```
上传失败
```

**解决方法**:
1. 确认 `backend/public/uploads/` 目录存在
2. 检查目录权限：
```bash
mkdir -p backend/public/uploads
chmod 755 backend/public/uploads
```

---

## 📝 开发工作流

### 启动开发环境

```bash
# 终端 1: 启动后端
cd backend
node app.js

# 终端 2: 启动前端
cd frontend
npm start
```

### 停止服务

- **优雅停止**: 在各自终端按 `Ctrl + C`
- **强制停止**: 
  - Windows: `taskkill /F /IM node.exe`
  - macOS/Linux: `killall node`

### 查看日志

后端日志直接在终端输出，前端日志在浏览器控制台（F12）。

---

## 🚀 生产环境部署

### 1. 前端构建

```bash
cd frontend
npm run build
```

构建产物在 `frontend/build/` 目录。

### 2. 后端生产配置

```bash
cd backend
cp .env.example .env.production

# 编辑生产环境配置
# 修改 JWT_SECRET 为强随机字符串
# 修改 NODE_ENV=production
```

### 3. 使用 PM2 管理进程

```bash
# 安装 PM2
npm install -g pm2

# 启动后端
cd backend
pm2 start app.js --name blog-api

# 查看状态
pm2 status

# 查看日志
pm2 logs blog-api

# 设置开机自启
pm2 startup
pm2 save
```

### 4. Nginx 配置

参考 `ARCHITECTURE.md` 中的 Nginx 配置示例。

---

## 📚 下一步

- 📖 阅读 [完整项目分析](./项目分析报告.md)
- 🏗️ 了解 [系统架构设计](./ARCHITECTURE.md)
- 🔧 查看 [后端 API 文档](./backend/README.md)
- 🎨 自定义主题和样式
- 🔐 修改默认密码和 JWT 密钥

---

## 💡 推荐配置

### 开发工具

- **VS Code** + 插件:
  - ESLint
  - Prettier
  - ES7+ React/Redux/React-Native snippets
  - MySQL

### 浏览器扩展

- **React Developer Tools**
- **Redux DevTools** (如果使用 Redux)
- **JSON Viewer**

### 数据库工具

- **MySQL Workbench** (官方)
- **DBeaver** (跨平台)
- **Navicat** (商业)
- **TablePlus** (macOS)

---

## 🆘 获取帮助

如果遇到问题：

1. 检查本文档的常见问题部分
2. 查看项目 Issues
3. 查看控制台错误信息
4. 检查 MySQL 错误日志
5. 提交新的 Issue（附上详细错误信息）

---

## ✅ 检查清单

完成快速开始后，确认以下项目：

- [ ] MySQL 服务正在运行
- [ ] 数据库表创建成功
- [ ] 后端服务启动 (http://localhost:3001)
- [ ] 前端服务启动 (http://localhost:3000)
- [ ] 管理员账号创建成功
- [ ] 可以登录管理后台
- [ ] 可以创建和查看文章
- [ ] 图片上传功能正常

全部完成后，你就可以开始使用和开发你的博客系统了！🎉

---

**预计完成时间**: 30-60 分钟  
**难度**: 初级 ⭐⭐☆☆☆
