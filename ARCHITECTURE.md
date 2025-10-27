# 系统架构设计文档

## 🏗️ 系统架构图

```
┌─────────────────────────────────────────────────────────────────┐
│                         用户浏览器                                 │
│                     (Desktop / Mobile)                           │
└────────────────────────┬────────────────────────────────────────┘
                         │
                         │ HTTP/HTTPS
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Nginx 反向代理                               │
│                  (生产环境 - 可选)                                 │
│  ┌──────────────────┐          ┌──────────────────┐             │
│  │  静态文件服务     │          │   API 反向代理    │             │
│  │  /                │          │   /api/*         │             │
│  └──────────────────┘          └──────────────────┘             │
└────────┬──────────────────────────────┬──────────────────────────┘
         │                              │
         │                              │
         ▼                              ▼
┌─────────────────────┐      ┌─────────────────────────────────────┐
│   Frontend Server   │      │      Backend API Server              │
│   (React 18)        │      │      (Express 5)                     │
│   Port: 3000        │      │      Port: 3001                      │
│                     │      │                                      │
│  ┌───────────────┐  │      │  ┌────────────────────────────┐    │
│  │   路由系统    │  │      │  │      中间件层               │    │
│  │ React Router  │  │      │  │  ┌────────┐  ┌─────────┐  │    │
│  └───────────────┘  │      │  │  │  CORS  │  │ Logger  │  │    │
│                     │      │  │  └────────┘  └─────────┘  │    │
│  ┌───────────────┐  │      │  │  ┌────────┐  ┌─────────┐  │    │
│  │   页面组件    │  │      │  │  │BodyPar │  │  Auth   │  │    │
│  │ Home/Admin/   │  │      │  │  └────────┘  └─────────┘  │    │
│  │ Article/etc   │  │      │  └────────────────────────────┘    │
│  └───────────────┘  │      │                                      │
│         │           │      │  ┌────────────────────────────┐    │
│         ▼           │      │  │      路由层                 │    │
│  ┌───────────────┐  │      │  │  /api/user                 │    │
│  │   UI 组件库   │  │      │  │  /api/article              │    │
│  │  Ant Design   │  │      │  │  /api/profile              │    │
│  └───────────────┘  │      │  │  /api/upload               │    │
│                     │      │  │  /api/log                  │    │
│  ┌───────────────┐  │      │  └────────┬───────────────────┘    │
│  │  HTTP 客户端  │◄─┼──────┼───────────┘                        │
│  │    Axios      │  │      │                                      │
│  └───────────────┘  │      │  ┌────────────────────────────┐    │
│                     │      │  │     控制器层                │    │
└─────────────────────┘      │  │  articleController         │    │
                             │  │  userController            │    │
                             │  │  profileController         │    │
                             │  │  logController             │    │
                             │  └────────┬───────────────────┘    │
                             │           │                         │
                             │           ▼                         │
                             │  ┌────────────────────────────┐    │
                             │  │     数据访问层              │    │
                             │  │   MySQL2 (Promise Pool)    │    │
                             │  └────────┬───────────────────┘    │
                             └───────────┼──────────────────────────┘
                                        │
                                        ▼
                          ┌──────────────────────────┐
                          │      MySQL 数据库         │
                          │                          │
                          │  ┌───────────────────┐  │
                          │  │  users            │  │
                          │  │  articles         │  │
                          │  │  access_logs      │  │
                          │  │  profile          │  │
                          │  └───────────────────┘  │
                          └──────────────────────────┘
```

## 📊 数据流图

### 1. 用户浏览文章流程

```
用户 → 前端首页
      ↓
    GET /api/article (获取文章列表)
      ↓
    后端路由 → articleController.getAll
      ↓
    数据库查询 (SELECT * FROM articles)
      ↓
    返回 JSON 数据
      ↓
    前端渲染文章卡片
      ↓
    用户点击文章
      ↓
    导航到 /article/:id
      ↓
    GET /api/article/:id
      ↓
    阅读量 +1 → 返回文章详情
      ↓
    前端渲染富文本内容
```

### 2. 用户登录认证流程

```
用户输入账号密码
      ↓
    POST /api/user/login
      ↓
    检查登录失败次数 (内存存储)
      ↓
    查询数据库验证用户
      ↓
    bcrypt.compare(密码, 哈希值)
      ↓
    生成 JWT Token (有效期2h)
      ↓
    返回 Token 给前端
      ↓
    前端存储 Token 到 localStorage
      ↓
    后续请求自动携带: Authorization: Bearer <token>
```

### 3. 文章创建流程

```
管理员登录 → 访问管理后台
      ↓
    填写文章表单 + 富文本编辑
      ↓
    上传封面图 (可选)
      ↓
    POST /api/upload (multipart/form-data)
      ↓
    Multer 中间件处理
      ↓
    保存到 public/uploads/
      ↓
    返回文件 URL
      ↓
    提交文章表单
      ↓
    POST /api/article (带 Token)
      ↓
    Auth 中间件验证 Token
      ↓
    articleController.create
      ↓
    参数验证 + HTML 内容处理
      ↓
    INSERT INTO articles
      ↓
    返回新文章 ID
      ↓
    前端刷新文章列表
```

### 4. 访客日志记录流程

```
任何用户请求
      ↓
    Logger 中间件拦截
      ↓
    判断是否需要记录 (博客页面 / 登录接口)
      ↓
    提取请求信息:
      - IP (X-Forwarded-For 优先)
      - Path (req.originalUrl)
      - Method (GET/POST/etc)
      - User Agent
      ↓
    异步写入数据库 (不阻塞响应)
      ↓
    INSERT INTO access_logs
      ↓
    继续处理原始请求
```

## 🔄 技术架构层次

### 1. 前端分层架构

```
┌─────────────────────────────────────┐
│          展示层 (Presentation)       │
│  ┌──────────────────────────────┐  │
│  │   Pages (页面组件)            │  │
│  │   - Home.js                  │  │
│  │   - Admin.js                 │  │
│  │   - ArticleDetail.js         │  │
│  └──────────────────────────────┘  │
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│        业务逻辑层 (Business Logic)   │
│  ┌──────────────────────────────┐  │
│  │   Hooks & State Management   │  │
│  │   - useState                 │  │
│  │   - useEffect                │  │
│  │   - Custom Hooks             │  │
│  └──────────────────────────────┘  │
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│         服务层 (Service)             │
│  ┌──────────────────────────────┐  │
│  │   API 调用 (api/index.js)    │  │
│  │   - Axios Instance           │  │
│  │   - Request Interceptors     │  │
│  └──────────────────────────────┘  │
└─────────────────┬───────────────────┘
                  │
                  ▼
            HTTP Requests
```

### 2. 后端分层架构

```
┌─────────────────────────────────────┐
│       路由层 (Route Layer)           │
│  ┌──────────────────────────────┐  │
│  │   Routes (routes/)           │  │
│  │   - article.js               │  │
│  │   - user.js                  │  │
│  │   - upload.js                │  │
│  └──────────────────────────────┘  │
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│      中间件层 (Middleware Layer)     │
│  ┌──────────────────────────────┐  │
│  │   Middlewares                │  │
│  │   - auth.js (JWT验证)        │  │
│  │   - logger.js (日志记录)     │  │
│  └──────────────────────────────┘  │
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│     控制器层 (Controller Layer)      │
│  ┌──────────────────────────────┐  │
│  │   Controllers                │  │
│  │   - 业务逻辑处理              │  │
│  │   - 参数验证                 │  │
│  │   - 错误处理                 │  │
│  └──────────────────────────────┘  │
└─────────────────┬───────────────────┘
                  │
┌─────────────────▼───────────────────┐
│      数据访问层 (Data Access Layer)  │
│  ┌──────────────────────────────┐  │
│  │   Database (config/db.js)    │  │
│  │   - Connection Pool          │  │
│  │   - Query Methods            │  │
│  └──────────────────────────────┘  │
└─────────────────┬───────────────────┘
                  │
                  ▼
           MySQL Database
```

## 🔐 安全架构

### 1. 认证授权流程

```
┌──────────────┐
│   用户请求    │
└──────┬───────┘
       │
       ▼
┌──────────────────────┐
│  提取 Authorization  │
│  Header              │
└──────┬───────────────┘
       │
       ▼
┌──────────────────────┐      ┌────────────┐
│  验证 JWT Token      │─────►│  验证失败  │
│  jwt.verify()        │      │  401       │
└──────┬───────────────┘      └────────────┘
       │ 验证成功
       ▼
┌──────────────────────┐
│  解析用户信息        │
│  req.user = decoded  │
└──────┬───────────────┘
       │
       ▼
┌──────────────────────┐
│  执行业务逻辑        │
└──────────────────────┘
```

### 2. 密码加密流程

```
注册:
用户密码 → bcrypt.hash(password, 10) → 存储哈希值

登录:
用户输入 → bcrypt.compare(input, stored_hash) → 验证结果
```

### 3. 防暴力破解机制

```javascript
// 内存结构
loginAttempts = {
  "192.168.1.100": {
    count: 3,
    lastTime: 1634567890123
  }
}

// 检查逻辑
IF count >= 5 AND (now - lastTime) < 10分钟
  THEN 拒绝登录
ELSE IF (now - lastTime) >= 10分钟
  THEN 重置计数器
```

## 🗄️ 数据库设计

### ER 图

```
┌─────────────┐
│    users    │
│─────────────│
│ id (PK)     │
│ username    │──────┐
│ password    │      │
│ created_at  │      │
└─────────────┘      │
                     │ (1:N)
                     │ 逻辑关联
                     │
                     ▼
              ┌─────────────┐
              │  articles   │
              │─────────────│
              │ id (PK)     │
              │ title       │
              │ content     │
              │ cover       │
              │ views       │
              │ likes       │
              │ category    │
              │ created_at  │
              │ updated_at  │
              └─────────────┘

┌─────────────┐
│access_logs  │
│─────────────│
│ id (PK)     │
│ ip          │
│ path        │
│ method      │
│ user_agent  │
│ created_at  │
└─────────────┘

┌─────────────┐
│  profile    │
│─────────────│
│ id (PK)     │
│ nickname    │
│ avatar      │
│ bio         │
│ email       │
│ github      │
│ updated_at  │
└─────────────┘
```

### 索引策略

```sql
-- articles 表
INDEX idx_created_at (created_at)  -- 最新文章查询
INDEX idx_views (views)            -- 热门文章查询
INDEX idx_category (category)      -- 分类查询

-- access_logs 表
INDEX idx_created_at (created_at)  -- 日期范围查询
INDEX idx_ip (ip)                  -- IP 统计
INDEX idx_path (path(255))         -- 页面统计

-- users 表
INDEX idx_username (username)      -- 登录查询
```

## 📦 部署架构

### 开发环境

```
Developer Machine
├── Frontend Dev Server (localhost:3000)
│   └── React Development Mode
│       └── Hot Module Replacement
│
└── Backend Dev Server (localhost:3001)
    └── Node.js + Nodemon
        └── Auto Restart on Changes

MySQL (localhost:3306)
```

### 生产环境

```
┌─────────────────────────────────────────┐
│           Cloud Server / VPS            │
│                                         │
│  ┌───────────────────────────────────┐ │
│  │        Nginx (Port 80/443)        │ │
│  │  - SSL/TLS Termination            │ │
│  │  - Static File Serving            │ │
│  │  - Reverse Proxy                  │ │
│  └───────┬──────────────┬────────────┘ │
│          │              │               │
│  ┌───────▼─────────┐   │               │
│  │ Frontend Build  │   │               │
│  │ /var/www/blog   │   │               │
│  └─────────────────┘   │               │
│                         │               │
│                  ┌──────▼──────────┐    │
│                  │  Backend API    │    │
│                  │  PM2 Process    │    │
│                  │  (Port 3001)    │    │
│                  └──────┬──────────┘    │
│                         │               │
│                  ┌──────▼──────────┐    │
│                  │  MySQL Server   │    │
│                  │  (Port 3306)    │    │
│                  └─────────────────┘    │
└─────────────────────────────────────────┘
```

### Nginx 配置示例

```nginx
server {
    listen 80;
    server_name bestpossible.space;
    
    # 前端静态文件
    location / {
        root /var/www/blog/frontend/build;
        try_files $uri /index.html;
    }
    
    # API 反向代理
    location /api/ {
        proxy_pass http://localhost:3001;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_cache_bypass $http_upgrade;
    }
    
    # 上传文件访问
    location /uploads/ {
        alias /var/www/blog/backend/public/uploads/;
    }
}
```

## 🚀 扩展架构设计

### 未来可扩展的架构

```
┌─────────────────────────────────────────────────────────────┐
│                    负载均衡器 (Load Balancer)                │
└────────────┬──────────────────────────────────┬─────────────┘
             │                                  │
    ┌────────▼─────────┐              ┌────────▼─────────┐
    │  Frontend CDN    │              │  API Gateway     │
    │  (静态资源加速)  │              │  (限流/鉴权)     │
    └──────────────────┘              └────────┬─────────┘
                                              │
                              ┌───────────────┼───────────────┐
                              │               │               │
                      ┌───────▼──┐    ┌───────▼──┐    ┌───────▼──┐
                      │ Backend  │    │ Backend  │    │ Backend  │
                      │ Server 1 │    │ Server 2 │    │ Server 3 │
                      └───────┬──┘    └───────┬──┘    └───────┬──┘
                              │               │               │
                              └───────────────┼───────────────┘
                                             │
                              ┌──────────────▼────────────────┐
                              │      Redis Cluster            │
                              │  (缓存 / Session / 队列)      │
                              └──────────────┬────────────────┘
                                             │
                              ┌──────────────▼────────────────┐
                              │    MySQL Master-Slave         │
                              │  (读写分离 / 主从复制)         │
                              └───────────────────────────────┘
```

## 📊 监控与日志架构

```
应用日志
    │
    ├── 访问日志 (access_logs 表)
    ├── 错误日志 (console.error)
    └── 性能日志 (响应时间)
    
    ↓ 收集
    
日志聚合系统 (未实现)
    - ELK Stack (Elasticsearch + Logstash + Kibana)
    - 或 Loki + Grafana
    
    ↓ 分析
    
监控面板
    - 访问量统计
    - 错误率监控
    - 性能指标
    - 告警系统
```

## 🔄 持续集成/部署 (CI/CD)

```
开发者提交代码
    │
    ▼
Git Repository (GitHub/GitLab)
    │
    ▼
触发 CI/CD Pipeline
    │
    ├── 代码检查 (ESLint)
    ├── 单元测试 (Jest)
    ├── 构建前端 (npm run build)
    ├── 构建后端 (准备依赖)
    │
    ▼
部署到服务器
    │
    ├── 前端 → Nginx 静态目录
    └── 后端 → PM2 重启服务
    
    ▼
健康检查
    │
    └── 成功 / 失败通知
```

---

**文档版本**: 1.0  
**最后更新**: 2024-10-27  
**维护者**: 项目团队
