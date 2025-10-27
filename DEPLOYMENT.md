# 博客系统部署指南

## 📋 环境要求

- **Node.js**: >= 14.x（推荐 16.x 或 18.x）
- **MySQL**: >= 5.7（推荐 8.0）
- **Nginx**: 最新稳定版（用于生产环境）
- **PM2**: 用于进程管理（可选）

## 🚀 快速开始

### 1. 克隆项目

```bash
git clone <repository-url>
cd Blog
```

### 2. 配置数据库

```bash
# 登录 MySQL
mysql -u root -p

# 创建数据库并导入表结构
mysql -u root -p < DATABASE_SCHEMA.sql

# 或在 MySQL 命令行中执行
source DATABASE_SCHEMA.sql
```

### 3. 配置环境变量

```bash
# 复制环境变量示例文件
cp .env.example .env

# 编辑 .env 文件，填入实际配置
vi .env
```

**.env 配置说明**:
```env
DB_HOST=localhost          # 数据库地址
DB_USER=root               # 数据库用户名
DB_PASSWORD=your_password  # 数据库密码
DB_NAME=blog               # 数据库名称
JWT_SECRET=your_strong_secret_key  # JWT密钥（建议32位以上）
PORT=3001                  # 后端服务端口
NODE_ENV=production        # 环境（development/production）
```

### 4. 安装依赖

```bash
# 安装后端依赖
cd backend
npm install

# 安装前端依赖
cd ../frontend
npm install
```

### 5. 创建上传目录

```bash
# 在 backend 目录下
cd backend
mkdir -p public/uploads
chmod 755 public/uploads
```

## 🔧 开发环境运行

### 启动后端

```bash
cd backend
node app.js
# 或使用 nodemon 进行热重载
npm install -g nodemon
nodemon app.js
```

后端服务将运行在 `http://localhost:3001`

### 启动前端

```bash
cd frontend
npm start
```

前端应用将运行在 `http://localhost:3000`

## 🌐 生产环境部署

### 方法一：传统部署

#### 1. 构建前端

```bash
cd frontend
npm run build
```

构建产物在 `frontend/build/` 目录

#### 2. 配置 Nginx

创建 Nginx 配置文件 `/etc/nginx/sites-available/blog`:

```nginx
server {
    listen 80;
    server_name bestpossible.space;  # 替换为你的域名

    # 前端静态文件
    location / {
        root /var/www/blog/frontend/build;
        try_files $uri $uri/ /index.html;
        
        # 缓存静态资源
        location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
            expires 1y;
            add_header Cache-Control "public, immutable";
        }
    }

    # API 反向代理
    location /api/ {
        proxy_pass http://localhost:3001/api/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }

    # 上传的图片
    location /uploads/ {
        alias /var/www/blog/backend/public/uploads/;
        expires 1y;
        add_header Cache-Control "public";
    }
}
```

启用配置：
```bash
sudo ln -s /etc/nginx/sites-available/blog /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

#### 3. 使用 PM2 管理后端进程

```bash
# 安装 PM2
npm install -g pm2

# 启动后端服务
cd backend
pm2 start app.js --name blog-backend

# 设置开机自启
pm2 startup
pm2 save
```

PM2 常用命令：
```bash
pm2 list              # 查看进程列表
pm2 logs blog-backend # 查看日志
pm2 restart blog-backend # 重启服务
pm2 stop blog-backend    # 停止服务
pm2 delete blog-backend  # 删除进程
```

#### 4. 配置 SSL (HTTPS)

使用 Let's Encrypt 免费证书：

```bash
# 安装 certbot
sudo apt install certbot python3-certbot-nginx

# 获取证书并自动配置 Nginx
sudo certbot --nginx -d bestpossible.space

# 测试自动续期
sudo certbot renew --dry-run
```

### 方法二：Docker 部署

#### 1. 创建 Dockerfile (后端)

在 `backend/` 目录创建 `Dockerfile`:

```dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY . .

RUN mkdir -p public/uploads

EXPOSE 3001

CMD ["node", "app.js"]
```

#### 2. 创建 Dockerfile (前端)

在 `frontend/` 目录创建 `Dockerfile`:

```dockerfile
FROM node:18-alpine as build

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

FROM nginx:alpine
COPY --from=build /app/build /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

#### 3. 创建 docker-compose.yml

在项目根目录创建：

```yaml
version: '3.8'

services:
  mysql:
    image: mysql:8.0
    environment:
      MYSQL_ROOT_PASSWORD: ${DB_PASSWORD}
      MYSQL_DATABASE: ${DB_NAME}
    volumes:
      - mysql_data:/var/lib/mysql
      - ./DATABASE_SCHEMA.sql:/docker-entrypoint-initdb.d/init.sql
    ports:
      - "3306:3306"

  backend:
    build: ./backend
    environment:
      DB_HOST: mysql
      DB_USER: ${DB_USER}
      DB_PASSWORD: ${DB_PASSWORD}
      DB_NAME: ${DB_NAME}
      JWT_SECRET: ${JWT_SECRET}
      PORT: 3001
      NODE_ENV: production
    ports:
      - "3001:3001"
    depends_on:
      - mysql
    volumes:
      - ./backend/public/uploads:/app/public/uploads

  frontend:
    build: ./frontend
    ports:
      - "80:80"
    depends_on:
      - backend

volumes:
  mysql_data:
```

#### 4. 启动服务

```bash
docker-compose up -d
```

## 🔐 安全加固

### 1. 修改默认密码

```bash
# 登录 MySQL
mysql -u root -p blog

# 生成新的密码哈希（使用 Node.js）
node -e "console.log(require('bcryptjs').hashSync('your_new_password', 10))"

# 更新管理员密码
UPDATE users SET password='<新的哈希>' WHERE username='admin';
```

### 2. 配置防火墙

```bash
# 只开放必要端口
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 22/tcp
sudo ufw enable
```

### 3. 限制文件上传

在 Nginx 配置中添加：
```nginx
client_max_body_size 5M;
```

### 4. 添加安全响应头

在 Nginx 配置中添加：
```nginx
add_header X-Frame-Options "SAMEORIGIN" always;
add_header X-Content-Type-Options "nosniff" always;
add_header X-XSS-Protection "1; mode=block" always;
add_header Referrer-Policy "no-referrer-when-downgrade" always;
```

## 📊 监控和维护

### 日志管理

```bash
# PM2 日志
pm2 logs blog-backend

# Nginx 访问日志
tail -f /var/log/nginx/access.log

# Nginx 错误日志
tail -f /var/log/nginx/error.log
```

### 数据库备份

```bash
# 手动备份
mysqldump -u root -p blog > backup_$(date +%Y%m%d).sql

# 设置定时备份（crontab）
0 2 * * * mysqldump -u root -p<password> blog > /backup/blog_$(date +\%Y\%m\%d).sql
```

### 更新部署

```bash
# 拉取最新代码
git pull

# 更新后端
cd backend
npm install
pm2 restart blog-backend

# 更新前端
cd ../frontend
npm install
npm run build
```

## ❓ 常见问题

### 1. 数据库连接失败

检查：
- MySQL 服务是否运行
- .env 配置是否正确
- 防火墙是否阻止连接

### 2. 图片上传失败

检查：
- `backend/public/uploads/` 目录是否存在
- 目录权限是否正确（755）
- 磁盘空间是否充足

### 3. 前端无法访问后端 API

检查：
- 后端服务是否运行
- Nginx 反向代理配置是否正确
- CORS 配置是否允许前端域名

### 4. JWT Token 过期

Token 默认有效期 2 小时，过期后需要重新登录。
可以在 `backend/controllers/userController.js` 中修改 `expiresIn` 参数。

## 📞 技术支持

如有问题，请查看：
- 项目 Issues: <repository-issues-url>
- 在线文档: https://bestpossible.space

---

**最后更新**: 2024-10-27
