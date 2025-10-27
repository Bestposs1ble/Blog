# 快速开始指南 ⚡

这是一份简化的快速启动指南，帮助你在5分钟内运行这个博客系统。

## 📋 检查清单

在开始之前，确保你已安装：
- ✅ Node.js (>= 14.x)
- ✅ MySQL (>= 5.7)
- ✅ npm 或 yarn

## 🚀 5分钟快速启动

### 第1步: 获取代码
```bash
git clone <repository-url>
cd Blog
```

### 第2步: 设置数据库
```bash
# 登录 MySQL
mysql -u root -p

# 在 MySQL 命令行中执行
source DATABASE_SCHEMA.sql
```

### 第3步: 配置环境变量
```bash
# 复制示例配置
cp .env.example .env

# 生成 JWT 密钥
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"

# 编辑 .env 文件，填入以下内容：
# DB_HOST=localhost
# DB_USER=root
# DB_PASSWORD=你的MySQL密码
# DB_NAME=blog
# JWT_SECRET=<刚才生成的密钥>
# PORT=3001
# NODE_ENV=development
```

### 第4步: 安装依赖
```bash
# 后端依赖
cd backend
npm install

# 前端依赖 (新开一个终端)
cd frontend
npm install
```

### 第5步: 启动应用
```bash
# 终端1 - 启动后端
cd backend
node app.js

# 终端2 - 启动前端
cd frontend
npm start
```

### 第6步: 访问应用
- 🌐 前端: http://localhost:3000
- 🔧 后端: http://localhost:3001

## 🔑 首次登录

### 创建管理员账户

在 MySQL 中执行：
```sql
USE blog;

-- 生成密码哈希（将 'your_password' 替换为你的密码）
-- 在 Node.js 中执行：
-- node -e "console.log(require('bcryptjs').hashSync('your_password', 10))"

-- 插入管理员账户（用上面生成的哈希替换下面的哈希值）
INSERT INTO users (username, password) VALUES 
('admin', '$2a$10$YOUR_GENERATED_HASH_HERE');
```

或使用 Node.js 一键创建：
```bash
cd backend
node -e "
const bcrypt = require('bcryptjs');
const mysql = require('mysql2/promise');

(async () => {
  const conn = await mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: 'your_mysql_password',
    database: 'blog'
  });
  
  const hash = bcrypt.hashSync('admin123', 10);
  await conn.execute('INSERT INTO users (username, password) VALUES (?, ?)', ['admin', hash]);
  console.log('管理员账户创建成功！');
  console.log('用户名: admin');
  console.log('密码: admin123');
  console.log('请登录后立即修改密码！');
  await conn.end();
})();
"
```

## 📱 功能测试

### 1. 浏览博客
- 访问 http://localhost:3000
- 查看文章列表
- 切换最新/热门
- 点击文章查看详情
- 测试点赞功能
- 尝试暗黑模式切换

### 2. 登录管理
- 访问 http://localhost:3000/login
- 使用管理员账户登录
- 访问管理后台

### 3. 文章管理
- 点击"新增文章"
- 输入标题和内容
- 上传封面图片（可选）
- 保存文章
- 测试编辑和删除功能

### 4. 个人信息
- 在管理后台修改个人信息
- 上传头像
- 保存后查看"关于我"页面

### 5. 访客统计
- 访问 http://localhost:3000/logs
- 查看访客统计数据
- 测试日期筛选

## 🐛 常见问题

### Q1: 数据库连接失败
```bash
# 检查 MySQL 是否运行
sudo systemctl status mysql

# 检查 .env 配置是否正确
cat .env

# 测试数据库连接
mysql -u root -p -e "SHOW DATABASES;"
```

### Q2: 端口被占用
```bash
# 检查端口占用
lsof -i :3000  # 前端
lsof -i :3001  # 后端

# 修改端口（编辑相应配置文件）
# 后端: .env 中的 PORT
# 前端: package.json 中的 scripts.start
```

### Q3: 图片上传失败
```bash
# 确保上传目录存在且有权限
mkdir -p backend/public/uploads
chmod 755 backend/public/uploads
```

### Q4: JWT Token 无效
```bash
# 确保 .env 中的 JWT_SECRET 已设置
# 重启后端服务
# 清除浏览器 localStorage 后重新登录
```

### Q5: 前端无法访问后端 API
```bash
# 检查后端是否运行
curl http://localhost:3001/api/article

# 检查 CORS 设置（backend/app.js）
# 确保前端 package.json 中有 proxy 配置或修改 API baseURL
```

## 📚 下一步

- 📖 阅读 [PROJECT_ANALYSIS.md](./PROJECT_ANALYSIS.md) 了解项目架构
- 🚀 阅读 [DEPLOYMENT.md](./DEPLOYMENT.md) 学习生产环境部署
- 🔐 阅读 [SECURITY_RECOMMENDATIONS.md](./SECURITY_RECOMMENDATIONS.md) 加固安全

## 🆘 需要帮助？

1. 查看 [README.md](./README.md) 获取完整信息
2. 检查 [常见问题](#常见问题) 部分
3. 查看项目日志排查错误
   ```bash
   # 后端日志（终端输出）
   cd backend && node app.js
   
   # 前端日志（浏览器控制台）
   按 F12 打开开发者工具
   ```

## 💡 开发技巧

### 使用 nodemon 实现热重载
```bash
npm install -g nodemon
cd backend
nodemon app.js
```

### 前端开发调试
```bash
# React DevTools
# 安装浏览器扩展：React Developer Tools

# 查看网络请求
# 浏览器 F12 -> Network 标签
```

### 数据库管理工具
推荐使用：
- MySQL Workbench
- phpMyAdmin
- DBeaver
- Navicat

## ✅ 验收测试

完成以下操作确认系统正常：

- [ ] 成功启动前后端服务
- [ ] 能访问首页并看到文章列表
- [ ] 能查看文章详情
- [ ] 能点赞文章
- [ ] 能切换暗黑模式
- [ ] 能登录管理后台
- [ ] 能创建新文章
- [ ] 能上传图片
- [ ] 能编辑和删除文章
- [ ] 能修改个人信息
- [ ] 能查看访客统计

全部通过即表示系统运行正常！🎉

---

**快速开始完成！现在开始探索和定制你的博客系统吧！** 🚀
