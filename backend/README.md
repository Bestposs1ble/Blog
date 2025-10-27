# Blog Backend API

个人博客系统后端服务 - 基于 Express 5 + MySQL

## 📋 技术栈

- **Node.js**: JavaScript 运行环境
- **Express 5.1.0**: Web 应用框架
- **MySQL2 3.14.1**: 数据库驱动（支持 Promise）
- **JWT**: 身份认证
- **bcryptjs**: 密码加密
- **Multer**: 文件上传
- **dotenv**: 环境变量管理

## 🚀 快速开始

### 1. 安装依赖

```bash
npm install
```

### 2. 配置环境变量

复制 `.env.example` 文件并重命名为 `.env.development`:

```bash
cp .env.example .env.development
```

编辑 `.env.development` 文件，配置数据库连接信息:

```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=blog_db
JWT_SECRET=your_strong_random_secret
NODE_ENV=development
PORT=3001
```

### 3. 初始化数据库

```bash
# 登录 MySQL
mysql -u root -p

# 执行建表脚本
source schema.sql
```

或者直接导入:

```bash
mysql -u root -p < schema.sql
```

### 4. 启动服务

```bash
node app.js
```

服务将运行在 `http://localhost:3001`

## 📁 项目结构

```
backend/
├── app.js                 # 应用入口
├── config/
│   └── db.js             # 数据库配置
├── controllers/          # 业务逻辑层
│   ├── articleController.js
│   ├── userController.js
│   ├── profileController.js
│   └── logController.js
├── routes/               # 路由层
│   ├── article.js
│   ├── user.js
│   ├── profile.js
│   ├── upload.js
│   └── log.js
├── middleware/           # 中间件
│   ├── auth.js          # JWT 认证
│   └── logger.js        # 访客日志
├── public/
│   └── uploads/         # 上传文件目录
├── schema.sql           # 数据库建表脚本
├── .env.example         # 环境变量模板
└── package.json         # 项目配置
```

## 🔌 API 接口

### 认证相关

#### 用户注册
```http
POST /api/user/register
Content-Type: application/json

{
  "username": "admin",
  "password": "password123"
}
```

#### 用户登录
```http
POST /api/user/login
Content-Type: application/json

{
  "username": "admin",
  "password": "password123"
}

# 响应
{
  "code": 0,
  "msg": "登录成功",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### 文章管理

#### 获取文章列表
```http
GET /api/article
```

#### 获取文章详情
```http
GET /api/article/:id
```

#### 创建文章（需要认证）
```http
POST /api/article
Authorization: Bearer <token>
Content-Type: application/json

{
  "title": "文章标题",
  "content": "<p>文章内容</p>",
  "cover": "/uploads/xxx.jpg",
  "category": "技术"
}
```

#### 更新文章（需要认证）
```http
PUT /api/article/:id
Authorization: Bearer <token>
Content-Type: application/json

{
  "title": "更新后的标题",
  "content": "<p>更新后的内容</p>",
  "cover": "/uploads/xxx.jpg"
}
```

#### 删除文章（需要认证）
```http
DELETE /api/article/:id
Authorization: Bearer <token>
```

#### 文章点赞
```http
POST /api/article/:id/like
```

### 文件上传

#### 上传图片（需要认证）
```http
POST /api/upload
Authorization: Bearer <token>
Content-Type: multipart/form-data

file: <image file>

# 响应
{
  "code": 0,
  "url": "/uploads/1634567890123_a1b2c3.jpg"
}
```

**限制**:
- 文件类型: JPEG, PNG, GIF
- 文件大小: 最大 2MB

### 个人资料

#### 获取个人资料
```http
GET /api/profile
```

#### 更新个人资料（需要认证）
```http
PUT /api/profile
Authorization: Bearer <token>
Content-Type: application/json

{
  "nickname": "博主",
  "bio": "个人简介",
  "avatar": "/uploads/avatar.jpg",
  "email": "example@example.com",
  "github": "username"
}
```

### 访客日志

#### 获取日志列表（需要认证）
```http
GET /api/log?page=1&pageSize=10&startDate=2024-01-01&endDate=2024-12-31
Authorization: Bearer <token>
```

#### 获取统计数据（需要认证）
```http
GET /api/log/stats
Authorization: Bearer <token>

# 响应
{
  "code": 0,
  "data": {
    "today": 100,
    "total": 5000,
    "uniqueIPs": 500,
    "weeklyStats": [...],
    "topPages": [...]
  }
}
```

## 🔐 安全特性

### 1. JWT 认证
- Token 有效期: 2 小时
- 自动从请求头 `Authorization: Bearer <token>` 中提取

### 2. 密码加密
- 使用 bcrypt 加密
- Salt rounds: 10

### 3. 登录保护
- IP 级别限制: 10 分钟内最多 5 次失败
- 失败次数超限后锁定 10 分钟

### 4. 文件上传保护
- 文件类型白名单
- 文件大小限制
- 随机文件名防止覆盖

### 5. SQL 注入防护
- 使用参数化查询
- 所有数据库操作使用 `db.execute(sql, params)`

## 🗄️ 数据库表结构

### users - 用户表
- `id`: 主键
- `username`: 用户名（唯一）
- `password`: 密码（bcrypt加密）
- `created_at`: 创建时间

### articles - 文章表
- `id`: 主键
- `title`: 标题
- `content`: 内容（HTML）
- `cover`: 封面图
- `views`: 阅读量
- `likes`: 点赞数
- `category`: 分类
- `created_at`: 创建时间
- `updated_at`: 更新时间

### access_logs - 访客日志
- `id`: 主键
- `ip`: IP 地址
- `path`: 访问路径
- `method`: HTTP 方法
- `user_agent`: 浏览器 UA
- `created_at`: 访问时间

### profile - 个人资料
- `id`: 主键
- `nickname`: 昵称
- `avatar`: 头像
- `bio`: 简介
- `email`: 邮箱
- `github`: GitHub
- `updated_at`: 更新时间

## 📊 中间件说明

### auth.js - JWT 认证中间件
```javascript
// 使用方式
const auth = require('./middleware/auth');
router.post('/article', auth, articleController.create);
```

验证失败返回:
```json
{
  "code": 401,
  "msg": "未登录"
}
```

### logger.js - 访客日志中间件
自动记录以下请求:
- 所有 `/api/article` 相关请求
- `/api/user/login` 登录请求

记录内容:
- IP 地址（支持 X-Forwarded-For）
- 访问路径
- HTTP 方法
- User Agent

## 🛠️ 开发建议

### 1. 环境分离
- 开发环境: `.env.development`
- 生产环境: `.env.production`

### 2. 日志管理
建议使用 `winston` 或 `pino` 进行日志管理:
```bash
npm install winston
```

### 3. 进程管理
生产环境使用 PM2:
```bash
npm install -g pm2
pm2 start app.js --name blog-api
```

### 4. 数据库优化
- 为频繁查询字段添加索引
- 定期清理访客日志（保留最近 90 天）
- 使用连接池管理数据库连接

### 5. 安全增强
- 将 JWT_SECRET 移到环境变量
- 添加 CORS 白名单
- 启用 HTTPS
- 添加请求频率限制（rate limiting）

## 🐛 调试

### 查看日志
```bash
# 控制台输出
node app.js

# 使用 PM2
pm2 logs blog-api
```

### 常见问题

#### 1. 数据库连接失败
检查 `.env` 文件配置是否正确:
```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=correct_password
DB_NAME=blog_db
```

#### 2. 端口被占用
修改 `app.js` 中的端口号:
```javascript
app.listen(3002, () => {
  console.log('Server running at http://localhost:3002');
});
```

#### 3. 文件上传失败
确保上传目录存在且有写权限:
```bash
mkdir -p public/uploads
chmod 755 public/uploads
```

## 📝 待办事项

- [ ] 添加单元测试
- [ ] 添加 API 文档（Swagger）
- [ ] 实现 Redis 缓存
- [ ] 添加邮件服务
- [ ] 实现图片压缩
- [ ] 添加全文搜索
- [ ] 实现评论系统
- [ ] 添加标签功能

## 📄 许可证

ISC

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！
