# 🌐 个人博客系统

一个现代化的全栈个人博客系统，采用前后端分离架构，支持文章发布、富文本编辑、访客统计、暗黑模式等功能。

**在线预览**: 👉 [https://bestpossible.space](https://bestpossible.space)

![](https://img.shields.io/badge/Node.js-v18-green)
![](https://img.shields.io/badge/React-18.2.0-blue)
![](https://img.shields.io/badge/Express-5.1.0-lightgrey)
![](https://img.shields.io/badge/MySQL-8.0-orange)
![](https://img.shields.io/badge/Ant_Design-5.25.4-1890ff)

## ✨ 功能特性

### 核心功能

- 📝 **文章管理**: 支持富文本编辑、图片上传、文章CRUD操作
- 👀 **博客浏览**: 文章列表、详情查看、最新/热门排序
- ❤️ **互动功能**: 点赞、浏览量统计
- 📊 **访客统计**: 完整的访客分析和数据可视化
- 👤 **个人主页**: 自定义头像、昵称、简介
- 🔐 **用户认证**: JWT Token 认证、登录失败限制

### UI/UX

- 🌓 **暗黑模式**: 支持明暗主题切换，设置持久化
- 📱 **响应式设计**: 完美适配移动端和桌面端
- 🎨 **精美界面**: 玻璃拟态效果、渐变背景、流畅动画
- 🚀 **性能优化**: 图片懒加载、分页浏览

## 🏗 技术栈

### 后端

- **框架**: Express 5.1.0
- **数据库**: MySQL 8.0 + mysql2
- **认证**: JWT + bcryptjs
- **文件上传**: Multer
- **环境变量**: dotenv

### 前端

- **框架**: React 18.2.0
- **路由**: React Router 7.6.2
- **UI库**: Ant Design 5.25.4
- **HTTP**: Axios 1.9.0
- **富文本**: React Quill 2.0.0
- **样式**: Tailwind CSS

## 📦 快速开始

### 前置要求

- Node.js >= 14.x
- MySQL >= 5.7
- npm 或 yarn

### 安装步骤

1. **克隆项目**

```bash
git clone <repository-url>
cd Blog
```

2. **配置数据库**

```bash
# 登录 MySQL 并创建数据库
mysql -u root -p < DATABASE_SCHEMA.sql
```

3. **配置环境变量**

```bash
# 复制环境变量示例文件
cp .env.example .env

# 编辑 .env 文件，填入实际配置
# 必须配置: DB_*, JWT_SECRET
```

4. **安装依赖**

```bash
# 后端依赖
cd backend
npm install

# 前端依赖
cd ../frontend
npm install
```

5. **启动服务**

```bash
# 启动后端（在 backend 目录）
node app.js

# 启动前端（在 frontend 目录）
npm start
```

6. **访问应用**

- 前端: http://localhost:3000
- 后端: http://localhost:3001

## 📚 项目文档

- [📋 项目分析报告](./PROJECT_ANALYSIS.md) - 详细的代码分析和架构说明
- [🚀 部署指南](./DEPLOYMENT.md) - 生产环境部署详细步骤
- [🔐 安全建议](./SECURITY_RECOMMENDATIONS.md) - 安全加固和最佳实践
- [💾 数据库结构](./DATABASE_SCHEMA.sql) - 完整的数据库表结构

## 📁 项目结构

```
Blog/
├── backend/                    # 后端服务
│   ├── config/                # 配置文件
│   │   └── db.js             # 数据库连接
│   ├── controllers/           # 控制器
│   │   ├── articleController.js
│   │   ├── userController.js
│   │   ├── profileController.js
│   │   └── logController.js
│   ├── middleware/            # 中间件
│   │   ├── auth.js           # JWT认证
│   │   └── logger.js         # 访问日志
│   ├── routes/                # 路由
│   │   ├── article.js
│   │   ├── user.js
│   │   ├── profile.js
│   │   ├── upload.js
│   │   └── log.js
│   ├── public/uploads/        # 上传文件
│   └── app.js                 # 入口文件
│
├── frontend/                   # 前端应用
│   ├── src/
│   │   ├── api/               # API接口
│   │   ├── pages/             # 页面组件
│   │   │   ├── Home.js       # 首页
│   │   │   ├── ArticleDetail.js
│   │   │   ├── Admin.js      # 管理后台
│   │   │   ├── Login.js
│   │   │   ├── About.js
│   │   │   └── Logs.js       # 访客统计
│   │   └── styles/            # 样式文件
│   └── package.json
│
├── .env.example               # 环境变量示例
├── DATABASE_SCHEMA.sql        # 数据库结构
├── PROJECT_ANALYSIS.md        # 项目分析
├── DEPLOYMENT.md              # 部署指南
└── SECURITY_RECOMMENDATIONS.md # 安全建议
```

## 🔑 默认账户

**管理员账户** (请在部署后立即修改密码):
- 用户名: `admin`
- 密码: 需要在数据库中设置 (参考 DEPLOYMENT.md)

## 🔐 安全注意事项

⚠️ **部署前必须完成以下操作**:

1. ✅ 修改 `.env` 中的 `JWT_SECRET` 为强随机字符串
2. ✅ 配置正确的数据库连接信息
3. ✅ 修改默认管理员密码
4. ✅ 确保 `.env` 文件不被提交到 Git
5. ✅ 生产环境启用 HTTPS

详细的安全加固指南请查看 [SECURITY_RECOMMENDATIONS.md](./SECURITY_RECOMMENDATIONS.md)

## 🚀 部署

### 开发环境

```bash
# 后端
cd backend && node app.js

# 前端
cd frontend && npm start
```

### 生产环境

推荐使用 PM2 + Nginx 部署，详细步骤请参考 [DEPLOYMENT.md](./DEPLOYMENT.md)

```bash
# 构建前端
cd frontend && npm run build

# 使用 PM2 启动后端
cd backend && pm2 start app.js --name blog-backend

# 配置 Nginx 反向代理
# 参考 DEPLOYMENT.md 中的 Nginx 配置
```

## 📊 功能截图

### 首页 - 亮色主题
- 文章列表展示
- 最新/热门切换
- 点赞和浏览量

### 首页 - 暗色主题
- 玻璃拟态效果
- 渐变背景
- 流畅主题切换

### 文章详情
- 富文本内容展示
- 自动增加浏览量
- 点赞互动

### 管理后台
- 文章 CRUD 操作
- 富文本编辑器
- 图片上传
- 个人信息管理

### 访客统计
- 今日/总访问量
- 独立IP统计
- 页面排行
- 访客日志列表

## 🛠 开发指南

### API 接口

#### 文章相关
- `GET /api/article` - 获取文章列表
- `GET /api/article/:id` - 获取文章详情
- `POST /api/article` - 新增文章 (需认证)
- `PUT /api/article/:id` - 更新文章 (需认证)
- `DELETE /api/article/:id` - 删除文章 (需认证)
- `POST /api/article/:id/like` - 点赞文章

#### 用户相关
- `POST /api/user/login` - 用户登录
- `POST /api/user/register` - 用户注册

#### 个人信息
- `GET /api/profile` - 获取个人信息
- `PUT /api/profile` - 更新个人信息 (需认证)

#### 文件上传
- `POST /api/upload` - 上传图片

#### 访客日志
- `GET /api/log` - 获取访客日志 (需认证)
- `GET /api/log/stats` - 获取统计数据 (需认证)

### 认证方式

使用 JWT Token 认证，在请求头中添加:
```
Authorization: Bearer <token>
```

## 🤝 贡献指南

欢迎提交 Issue 和 Pull Request！

1. Fork 本项目
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 提交 Pull Request

## 📝 更新日志

### v1.0.0 (2024-10-27)
- ✅ 完成核心功能开发
- ✅ 实现暗黑模式
- ✅ 添加访客统计
- ✅ 优化响应式设计
- ✅ 完善项目文档

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情

## 👨‍💻 作者

[@Bestposs1ble](https://github.com/Bestposs1ble)

## 🌟 Star History

如果这个项目对你有帮助，请给个 Star ⭐️

## 📞 联系方式

- 在线地址: https://bestpossible.space
- GitHub: https://github.com/Bestposs1ble
- 邮箱: example@example.com

---

**Made with ❤️ by Bestposs1ble**
