# 🌐 个人博客系统

[![React](https://img.shields.io/badge/React-18.2-blue?logo=react)](https://reactjs.org/)
[![Express](https://img.shields.io/badge/Express-5.1-green?logo=express)](https://expressjs.com/)
[![MySQL](https://img.shields.io/badge/MySQL-5.7+-orange?logo=mysql)](https://www.mysql.com/)
[![Node.js](https://img.shields.io/badge/Node.js-14+-green?logo=node.js)](https://nodejs.org/)

我的个人博客系统 - 前后端分离架构，使用 React + Node.js + MySQL 构建。

## 🌐 在线访问

👉 [https://bestpossible.space](https://bestpossible.space)

---

## ✨ 主要特性

### 📝 核心功能
- ✅ **文章管理**: 富文本编辑、图片上传、CRUD 操作
- ✅ **用户认证**: JWT Token、密码加密、防暴力破解
- ✅ **访客统计**: IP 追踪、访问日志、数据可视化
- ✅ **个人资料**: 头像上传、信息展示
- ✅ **点赞系统**: 实时点赞、动画效果

### 🎨 界面特色
- ✅ **暗色模式**: 日间/夜间主题切换
- ✅ **响应式设计**: 适配多种屏幕尺寸
- ✅ **毛玻璃效果**: 现代化视觉设计
- ✅ **流畅动画**: 页面过渡、交互反馈
- ✅ **分页功能**: 文章列表分页展示

### 🔐 安全特性
- ✅ JWT 身份认证
- ✅ bcrypt 密码加密
- ✅ 登录失败限制
- ✅ 文件上传验证
- ✅ SQL 注入防护

---

## 🏗️ 技术架构

### 前端技术栈
- **React 18**: 前端框架
- **React Router 7**: 路由管理
- **Ant Design 5**: UI 组件库
- **Axios**: HTTP 请求
- **React Quill**: 富文本编辑器
- **Tailwind CSS**: 样式工具

### 后端技术栈
- **Express 5**: Web 框架
- **MySQL2**: 数据库驱动
- **JWT**: 身份认证
- **bcryptjs**: 密码加密
- **Multer**: 文件上传
- **dotenv**: 环境变量

---

## 🚀 快速开始

### 前置要求
- Node.js >= 14
- MySQL >= 5.7
- npm 或 yarn

### 简单三步启动

1. **克隆项目**
```bash
git clone <repository-url>
cd blog
```

2. **配置数据库**
```bash
mysql -u root -p < backend/schema.sql
```

3. **启动服务**
```bash
# 后端
cd backend
npm install
cp .env.example .env.development  # 配置数据库连接
node app.js

# 前端（新终端）
cd frontend
npm install
npm start
```

详细步骤请参考 [📖 快速开始指南](./QUICKSTART.md)

---

## 📚 文档导航

| 文档 | 描述 |
|------|------|
| [📖 快速开始指南](./QUICKSTART.md) | 从零开始的完整部署教程 |
| [📊 项目分析报告](./项目分析报告.md) | 详细的项目分析和技术文档 |
| [🏗️ 系统架构设计](./ARCHITECTURE.md) | 架构图和设计说明 |
| [🔧 后端 API 文档](./backend/README.md) | 后端接口和开发指南 |

---

## 📸 功能截图

### 首页 - 文章列表
- 文章卡片展示
- 最新/热门切换
- 暗色模式支持

### 文章详情
- 富文本内容渲染
- 阅读量统计
- 点赞功能

### 管理后台
- 文章 CRUD 操作
- 富文本编辑器
- 图片上传管理

### 访客统计
- 实时访问数据
- 近7天趋势图
- 热门页面排行

---

## 🗂️ 项目结构

```
blog/
├── backend/                  # 后端服务
│   ├── app.js               # 应用入口
│   ├── config/              # 配置文件
│   ├── controllers/         # 业务逻辑
│   ├── routes/              # 路由定义
│   ├── middleware/          # 中间件
│   ├── public/uploads/      # 上传文件
│   └── schema.sql           # 数据库脚本
│
├── frontend/                 # 前端应用
│   ├── src/
│   │   ├── pages/           # 页面组件
│   │   ├── api/             # API 封装
│   │   └── styles/          # 样式文件
│   └── public/              # 静态资源
│
├── QUICKSTART.md            # 快速开始
├── ARCHITECTURE.md          # 架构设计
├── 项目分析报告.md          # 项目分析
└── README.md                # 本文件
```

---

## 🔌 核心 API 接口

### 用户认证
- `POST /api/user/register` - 用户注册
- `POST /api/user/login` - 用户登录

### 文章管理
- `GET /api/article` - 获取文章列表
- `GET /api/article/:id` - 获取文章详情
- `POST /api/article` - 创建文章 🔒
- `PUT /api/article/:id` - 更新文章 🔒
- `DELETE /api/article/:id` - 删除文章 🔒
- `POST /api/article/:id/like` - 文章点赞

### 文件上传
- `POST /api/upload` - 上传图片 🔒

### 访客日志
- `GET /api/log` - 获取访客日志 🔒
- `GET /api/log/stats` - 获取统计数据 🔒

> 🔒 标记的接口需要 JWT Token 认证

完整 API 文档: [backend/README.md](./backend/README.md)

---

## 🗄️ 数据库设计

### 核心数据表

- **users**: 用户表
- **articles**: 文章表
- **access_logs**: 访客日志表
- **profile**: 个人资料表

详细表结构请查看 [backend/schema.sql](./backend/schema.sql)

---

## 🛠️ 开发指南

### 本地开发

```bash
# 安装依赖
npm install

# 启动开发服务器
npm start              # 前端 (localhost:3000)
node app.js            # 后端 (localhost:3001)

# 代码检查
npm run lint           # ESLint

# 运行测试
npm test
```

### 生产部署

```bash
# 前端构建
cd frontend
npm run build

# 后端使用 PM2
cd backend
pm2 start app.js --name blog-api

# Nginx 反向代理
# 参考 ARCHITECTURE.md 中的配置
```

---

## 📊 项目统计

- **代码行数**: ~3000+ 行
- **页面数量**: 7 个主要页面
- **API 接口**: 15+ 个
- **数据库表**: 4 张核心表

---

## 🔧 环境配置

### 后端环境变量 (.env.development)

```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=blog_db
JWT_SECRET=your_jwt_secret
NODE_ENV=development
PORT=3001
```

### 前端环境变量

前端通过 `process.env.NODE_ENV` 自动判断开发/生产环境。

---

## 🐛 已知问题

- ⚠️ JWT Secret 需要移到环境变量
- ⚠️ 缺少 Redis 缓存层
- ⚠️ 图片未压缩处理
- ⚠️ 需要增加单元测试覆盖

改进计划请参考 [项目分析报告](./项目分析报告.md)

---

## 📝 待办事项

- [ ] 添加评论系统
- [ ] 实现标签功能
- [ ] 添加全文搜索
- [ ] 集成 Redis 缓存
- [ ] 实现图片压缩
- [ ] 添加邮件通知
- [ ] TypeScript 迁移
- [ ] 单元测试覆盖

---

## 🤝 贡献指南

欢迎提交 Issue 和 Pull Request！

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 发起 Pull Request

---

## 📄 许可证

ISC License

---

## 👤 作者

**个人博客**  
🌐 [https://bestpossible.space](https://bestpossible.space)

---

## 🙏 致谢

感谢以下开源项目：

- [React](https://reactjs.org/)
- [Express](https://expressjs.com/)
- [Ant Design](https://ant.design/)
- [React Quill](https://github.com/zenoamaro/react-quill)
- [MySQL](https://www.mysql.com/)

---

## ⭐ Star History

如果这个项目对你有帮助，欢迎给一个 Star ⭐

---

**最后更新**: 2024-10-27  
**版本**: 1.0.0
