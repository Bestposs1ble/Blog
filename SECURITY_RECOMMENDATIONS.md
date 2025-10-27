# 安全加固建议

本文档提供针对当前博客系统的安全加固建议和最佳实践。

## 🔴 高优先级（立即处理）

### 1. JWT 密钥管理

**当前问题**:
- JWT 密钥硬编码在代码中 (`your_jwt_secret`)
- 多个文件重复定义密钥

**解决方案**:

#### 步骤 1: 移除硬编码密钥

修改 `backend/middleware/auth.js`:
```javascript
const jwt = require('jsonwebtoken');
require('dotenv').config();

const SECRET = process.env.JWT_SECRET || (() => {
  console.error('JWT_SECRET not set in environment variables!');
  process.exit(1);
})();

module.exports = (req, res, next) => {
  const token = req.headers.authorization?.split(' ')[1];
  if (!token) return res.status(401).json({ code: 401, msg: '未登录' });
  try {
    const decoded = jwt.verify(token, SECRET);
    req.user = decoded;
    next();
  } catch (err) {
    res.status(401).json({ code: 401, msg: 'token无效' });
  }
};
```

修改 `backend/controllers/userController.js`:
```javascript
require('dotenv').config();

const SECRET = process.env.JWT_SECRET;
if (!SECRET) {
  throw new Error('JWT_SECRET must be set in environment variables');
}
```

#### 步骤 2: 生成强密钥

```bash
# 使用 Node.js 生成随机密钥
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

将生成的密钥添加到 `.env` 文件。

### 2. 环境变量配置

**创建 `.env` 文件**（不要提交到 Git）:
```env
# 数据库配置
DB_HOST=localhost
DB_USER=blog_user
DB_PASSWORD=<strong_password>
DB_NAME=blog

# JWT 密钥（请使用上面生成的）
JWT_SECRET=<generated_secret_key>

# 服务配置
PORT=3001
NODE_ENV=production
```

**确保 .gitignore 包含**:
```
.env
.env.*
!.env.example
```

### 3. 点赞频率限制

**当前问题**: 游客可以无限点赞

**解决方案**: 实现 IP 级别的点赞限制

创建 `backend/middleware/rateLimiter.js`:
```javascript
const rateLimitStore = new Map();
const RATE_LIMIT_WINDOW = 60 * 1000; // 1分钟
const MAX_LIKES_PER_WINDOW = 5; // 每分钟最多5次点赞

module.exports = (req, res, next) => {
  const ip = req.headers['x-forwarded-for']?.split(',')[0] || req.ip;
  const key = `${ip}:like`;
  
  const now = Date.now();
  const record = rateLimitStore.get(key) || { count: 0, resetTime: now + RATE_LIMIT_WINDOW };
  
  if (now > record.resetTime) {
    record.count = 0;
    record.resetTime = now + RATE_LIMIT_WINDOW;
  }
  
  if (record.count >= MAX_LIKES_PER_WINDOW) {
    return res.status(429).json({ code: 429, msg: '操作过于频繁，请稍后再试' });
  }
  
  record.count++;
  rateLimitStore.set(key, record);
  
  next();
};
```

在 `backend/routes/article.js` 中使用:
```javascript
const rateLimiter = require('../middleware/rateLimiter');
router.post('/:id/like', rateLimiter, articleController.like);
```

### 4. SQL 注入防护

**当前问题**: `logController.js` 中有 SQL 拼接

**当前代码**（第37行）:
```javascript
query += ` ORDER BY created_at DESC LIMIT ${offset}, ${limit}`;
```

**改进方案**:
```javascript
// 严格验证参数
const offset = Math.max(0, parseInt((page - 1) * pageSize) || 0);
const limit = Math.min(100, Math.max(1, parseInt(pageSize) || 10)); // 限制最大100

// 使用参数化查询
query += ' ORDER BY created_at DESC LIMIT ? OFFSET ?';
params.push(limit, offset);

const [logs] = await db.execute(query, params);
```

### 5. 错误信息泄露

**当前问题**: 生产环境返回详细错误堆栈

**解决方案**: 区分开发和生产环境的错误处理

创建 `backend/utils/errorHandler.js`:
```javascript
module.exports = (err, isDevelopment = false) => {
  if (isDevelopment) {
    return {
      code: 1,
      msg: err.message,
      stack: err.stack
    };
  }
  
  return {
    code: 1,
    msg: '服务器内部错误，请稍后重试'
  };
};
```

在控制器中使用:
```javascript
const handleError = require('../utils/errorHandler');

try {
  // ...
} catch (err) {
  console.error('详细错误:', err);
  res.status(500).json(handleError(err, process.env.NODE_ENV === 'development'));
}
```

## 🟡 中优先级（近期处理）

### 6. HTTPS 强制

**Nginx 配置添加**:
```nginx
server {
    listen 80;
    server_name bestpossible.space;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name bestpossible.space;
    
    ssl_certificate /etc/letsencrypt/live/bestpossible.space/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/bestpossible.space/privkey.pem;
    
    # SSL 安全配置
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers 'ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256...';
    ssl_prefer_server_ciphers on;
    
    # HSTS
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    
    # ...其他配置
}
```

### 7. 添加 CSRF 保护

安装依赖:
```bash
npm install csurf cookie-parser
```

在 `backend/app.js` 中添加:
```javascript
const cookieParser = require('cookie-parser');
const csrf = require('csurf');

app.use(cookieParser());

const csrfProtection = csrf({ cookie: true });

// 为需要保护的路由添加 CSRF
app.use('/api/article', csrfProtection, articleRoutes);
app.use('/api/profile', csrfProtection, profileRoutes);

// 提供 CSRF token 接口
app.get('/api/csrf-token', csrfProtection, (req, res) => {
  res.json({ csrfToken: req.csrfToken() });
});
```

前端请求时携带 CSRF token:
```javascript
// 获取 token
const { data } = await instance.get('/csrf-token');
const csrfToken = data.csrfToken;

// 在请求中携带
instance.defaults.headers.common['X-CSRF-Token'] = csrfToken;
```

### 8. 输入验证和清理

安装验证库:
```bash
npm install validator express-validator
```

创建验证中间件 `backend/middleware/validators.js`:
```javascript
const { body, validationResult } = require('express-validator');

exports.validateArticle = [
  body('title')
    .trim()
    .isLength({ min: 1, max: 255 })
    .withMessage('标题长度必须在1-255字符之间'),
  body('content')
    .trim()
    .isLength({ min: 1, max: 1000000 })
    .withMessage('内容不能为空'),
  body('cover')
    .optional()
    .isURL()
    .withMessage('封面必须是有效的URL'),
  
  (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ code: 1, msg: errors.array()[0].msg });
    }
    next();
  }
];

exports.validateLogin = [
  body('username')
    .trim()
    .isLength({ min: 3, max: 50 })
    .withMessage('用户名长度必须在3-50字符之间')
    .matches(/^[a-zA-Z0-9_]+$/)
    .withMessage('用户名只能包含字母、数字和下划线'),
  body('password')
    .isLength({ min: 6, max: 100 })
    .withMessage('密码长度必须在6-100字符之间'),
  
  (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ code: 1, msg: errors.array()[0].msg });
    }
    next();
  }
];
```

在路由中使用:
```javascript
const { validateArticle, validateLogin } = require('../middleware/validators');

router.post('/', auth, validateArticle, articleController.create);
router.post('/login', validateLogin, userController.login);
```

### 9. 文件上传安全

增强 `backend/routes/upload.js`:
```javascript
const path = require('path');
const crypto = require('crypto');

// 文件类型白名单
const ALLOWED_TYPES = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
const ALLOWED_EXTENSIONS = ['.jpg', '.jpeg', '.png', '.gif', '.webp'];

// 增强的文件过滤
const fileFilter = (req, file, cb) => {
  const ext = path.extname(file.originalname).toLowerCase();
  
  if (!ALLOWED_TYPES.includes(file.mimetype)) {
    return cb(new Error('不支持的文件类型'), false);
  }
  
  if (!ALLOWED_EXTENSIONS.includes(ext)) {
    return cb(new Error('不支持的文件扩展名'), false);
  }
  
  cb(null, true);
};

// 文件命名
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    const uniqueName = crypto.randomBytes(16).toString('hex');
    const ext = path.extname(file.originalname).toLowerCase();
    cb(null, `${Date.now()}_${uniqueName}${ext}`);
  }
});

const upload = multer({
  storage,
  limits: { 
    fileSize: 2 * 1024 * 1024, // 2MB
    files: 1 // 一次只能上传一个文件
  },
  fileFilter
});
```

### 10. 数据库用户权限

创建专用数据库用户（不使用 root）:
```sql
-- 创建专用用户
CREATE USER 'blog_user'@'localhost' IDENTIFIED BY 'strong_password';

-- 只授予必要权限
GRANT SELECT, INSERT, UPDATE, DELETE ON blog.* TO 'blog_user'@'localhost';

-- 刷新权限
FLUSH PRIVILEGES;
```

更新 `.env`:
```env
DB_USER=blog_user
DB_PASSWORD=strong_password
```

## 🟢 低优先级（长期改进）

### 11. 实施内容安全策略 (CSP)

在 Nginx 或应用中添加 CSP 头:
```nginx
add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; font-src 'self' data:;" always;
```

### 12. 添加日志审计

创建 `backend/utils/auditLog.js`:
```javascript
const db = require('../config/db');

exports.log = async (userId, action, details) => {
  try {
    await db.execute(
      'INSERT INTO audit_logs (user_id, action, details, created_at) VALUES (?, ?, ?, NOW())',
      [userId, action, JSON.stringify(details)]
    );
  } catch (err) {
    console.error('审计日志记录失败:', err);
  }
};
```

数据库表:
```sql
CREATE TABLE audit_logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  action VARCHAR(50),
  details JSON,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_user_id (user_id),
  INDEX idx_created_at (created_at)
);
```

### 13. 实现会话管理

使用 Redis 存储会话:
```bash
npm install express-session connect-redis redis
```

配置:
```javascript
const session = require('express-session');
const RedisStore = require('connect-redis').default;
const { createClient } = require('redis');

const redisClient = createClient();
redisClient.connect();

app.use(session({
  store: new RedisStore({ client: redisClient }),
  secret: process.env.SESSION_SECRET,
  resave: false,
  saveUninitialized: false,
  cookie: {
    secure: process.env.NODE_ENV === 'production', // HTTPS only
    httpOnly: true,
    maxAge: 1000 * 60 * 60 * 2 // 2小时
  }
}));
```

### 14. 添加 WAF（Web应用防火墙）

推荐使用 Cloudflare 或 ModSecurity

### 15. 定期安全扫描

```bash
# 依赖漏洞扫描
npm audit

# 自动修复
npm audit fix

# 使用 Snyk
npm install -g snyk
snyk test
snyk wizard
```

## 📋 安全检查清单

部署前检查:

- [ ] JWT 密钥已设置为强随机字符串
- [ ] 所有敏感配置都在 .env 文件中
- [ ] .env 文件已加入 .gitignore
- [ ] 数据库用户权限最小化
- [ ] 生产环境不返回详细错误信息
- [ ] 文件上传有类型和大小限制
- [ ] 实施了 HTTPS
- [ ] 添加了安全响应头
- [ ] 实施了点赞频率限制
- [ ] 所有用户输入都经过验证
- [ ] SQL 查询使用参数化
- [ ] 日志不包含敏感信息
- [ ] 定期备份数据库
- [ ] 定期更新依赖包
- [ ] 配置了防火墙规则

## 🔍 定期审计

建议每月执行:

1. 检查依赖更新: `npm outdated`
2. 安全漏洞扫描: `npm audit`
3. 审查访问日志，识别异常访问
4. 检查数据库慢查询
5. 验证备份恢复流程

## 📚 参考资源

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [Node.js Security Best Practices](https://nodejs.org/en/docs/guides/security/)
- [Express Security Best Practices](https://expressjs.com/en/advanced/best-practice-security.html)

---

**最后更新**: 2024-10-27
