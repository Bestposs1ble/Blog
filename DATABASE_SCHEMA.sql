-- 博客系统数据库表结构
-- 创建日期: 2024-10-27

-- 创建数据库
CREATE DATABASE IF NOT EXISTS blog DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE blog;

-- 用户表
CREATE TABLE IF NOT EXISTS `users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `username` VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
  `password` VARCHAR(255) NOT NULL COMMENT '密码哈希',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  INDEX idx_username (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 文章表
CREATE TABLE IF NOT EXISTS `articles` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `title` VARCHAR(255) NOT NULL COMMENT '文章标题',
  `content` LONGTEXT NOT NULL COMMENT '文章内容（HTML）',
  `cover` VARCHAR(500) DEFAULT NULL COMMENT '封面图片URL',
  `views` INT DEFAULT 0 COMMENT '浏览量',
  `likes` INT DEFAULT 0 COMMENT '点赞数',
  `category` VARCHAR(50) DEFAULT NULL COMMENT '文章分类',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  INDEX idx_created_at (`created_at`),
  INDEX idx_views (`views`),
  INDEX idx_category (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章表';

-- 个人信息表
CREATE TABLE IF NOT EXISTS `profile` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `avatar` VARCHAR(500) DEFAULT NULL COMMENT '头像URL',
  `nickname` VARCHAR(100) DEFAULT NULL COMMENT '昵称',
  `bio` TEXT DEFAULT NULL COMMENT '个人简介',
  `email` VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='个人信息表';

-- 访问日志表
CREATE TABLE IF NOT EXISTS `access_logs` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `ip` VARCHAR(45) NOT NULL COMMENT 'IP地址（支持IPv6）',
  `path` VARCHAR(500) NOT NULL COMMENT '访问路径',
  `method` VARCHAR(10) NOT NULL COMMENT 'HTTP方法',
  `user_agent` TEXT COMMENT '用户代理',
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '访问时间',
  INDEX idx_ip (`ip`),
  INDEX idx_created_at (`created_at`),
  INDEX idx_path (`path`(255))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='访问日志表';

-- 插入默认管理员账户（密码：admin123）
-- 注意：实际部署时请修改密码
INSERT INTO `users` (`username`, `password`) VALUES 
('admin', '$2a$10$YourHashedPasswordHere') -- 请使用 bcrypt 生成实际密码哈希
ON DUPLICATE KEY UPDATE username=username;

-- 插入默认个人信息
INSERT INTO `profile` (`nickname`, `bio`, `email`) VALUES 
('博主昵称', '这是一个个人博客系统，用于分享技术与生活。', 'example@example.com')
ON DUPLICATE KEY UPDATE id=id;

-- 示例文章数据
INSERT INTO `articles` (`title`, `content`, `cover`, `category`) VALUES 
(
  '欢迎来到我的博客',
  '<h2>欢迎！</h2><p>这是第一篇博客文章。在这里，我将分享我的技术学习心得、项目经验和生活感悟。</p><p>希望我的内容能够对你有所帮助！</p>',
  NULL,
  '随笔'
) ON DUPLICATE KEY UPDATE id=id;

-- 创建完成提示
SELECT 'Database schema created successfully!' AS status;
