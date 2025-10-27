-- 个人博客系统数据库建表脚本
-- 作者: [Your Name]
-- 创建时间: 2024-10-27
-- 数据库版本: MySQL 5.7+

-- 创建数据库
CREATE DATABASE IF NOT EXISTS blog_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE blog_db;

-- ============================================
-- 用户表
-- ============================================
CREATE TABLE IF NOT EXISTS users (
  id INT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
  username VARCHAR(50) UNIQUE NOT NULL COMMENT '用户名',
  password VARCHAR(255) NOT NULL COMMENT '密码（bcrypt加密）',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  INDEX idx_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ============================================
-- 文章表
-- ============================================
CREATE TABLE IF NOT EXISTS articles (
  id INT PRIMARY KEY AUTO_INCREMENT COMMENT '文章ID',
  title VARCHAR(200) NOT NULL COMMENT '文章标题',
  content LONGTEXT COMMENT '文章内容（HTML格式）',
  cover VARCHAR(500) DEFAULT NULL COMMENT '封面图URL',
  views INT DEFAULT 0 COMMENT '阅读量',
  likes INT DEFAULT 0 COMMENT '点赞数',
  category VARCHAR(50) DEFAULT NULL COMMENT '分类',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  INDEX idx_created_at (created_at),
  INDEX idx_views (views),
  INDEX idx_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章表';

-- ============================================
-- 访客日志表
-- ============================================
CREATE TABLE IF NOT EXISTS access_logs (
  id INT PRIMARY KEY AUTO_INCREMENT COMMENT '日志ID',
  ip VARCHAR(45) DEFAULT NULL COMMENT '访客IP地址',
  path VARCHAR(500) DEFAULT NULL COMMENT '访问路径',
  method VARCHAR(10) DEFAULT NULL COMMENT 'HTTP方法',
  user_agent TEXT COMMENT '浏览器UA',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '访问时间',
  INDEX idx_created_at (created_at),
  INDEX idx_ip (ip),
  INDEX idx_path (path(255))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='访客日志表';

-- ============================================
-- 个人资料表
-- ============================================
CREATE TABLE IF NOT EXISTS profile (
  id INT PRIMARY KEY AUTO_INCREMENT COMMENT '资料ID',
  nickname VARCHAR(50) DEFAULT NULL COMMENT '昵称',
  avatar VARCHAR(500) DEFAULT NULL COMMENT '头像URL',
  bio TEXT COMMENT '个人简介',
  email VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
  github VARCHAR(100) DEFAULT NULL COMMENT 'GitHub用户名',
  twitter VARCHAR(100) DEFAULT NULL COMMENT 'Twitter用户名',
  website VARCHAR(200) DEFAULT NULL COMMENT '个人网站',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='个人资料表';

-- ============================================
-- 插入默认数据
-- ============================================

-- 插入默认管理员账号 (密码: admin123)
-- 注意: 实际使用时需要通过注册接口创建，这里的密码hash仅作示例
INSERT INTO users (username, password) VALUES 
('admin', '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy')
ON DUPLICATE KEY UPDATE username=username;

-- 插入默认个人资料
INSERT INTO profile (nickname, bio) VALUES 
('博主', '欢迎来到我的个人博客')
ON DUPLICATE KEY UPDATE id=id;

-- ============================================
-- 视图（可选）
-- ============================================

-- 文章统计视图
CREATE OR REPLACE VIEW article_stats AS
SELECT 
  COUNT(*) as total_articles,
  SUM(views) as total_views,
  SUM(likes) as total_likes,
  MAX(created_at) as latest_article_date
FROM articles;

-- 访客统计视图
CREATE OR REPLACE VIEW visitor_stats AS
SELECT 
  COUNT(*) as total_visits,
  COUNT(DISTINCT ip) as unique_visitors,
  DATE(created_at) as visit_date,
  COUNT(*) as daily_visits
FROM access_logs
GROUP BY DATE(created_at)
ORDER BY visit_date DESC;

-- ============================================
-- 存储过程示例（可选）
-- ============================================

-- 清理旧日志数据（保留最近90天）
DELIMITER $$
CREATE PROCEDURE IF NOT EXISTS clean_old_logs()
BEGIN
  DELETE FROM access_logs 
  WHERE created_at < DATE_SUB(NOW(), INTERVAL 90 DAY);
END$$
DELIMITER ;

-- ============================================
-- 触发器示例（可选）
-- ============================================

-- 文章创建时自动初始化计数器
DELIMITER $$
CREATE TRIGGER IF NOT EXISTS before_article_insert
BEFORE INSERT ON articles
FOR EACH ROW
BEGIN
  IF NEW.views IS NULL THEN
    SET NEW.views = 0;
  END IF;
  IF NEW.likes IS NULL THEN
    SET NEW.likes = 0;
  END IF;
END$$
DELIMITER ;

-- ============================================
-- 性能优化建议
-- ============================================
-- 1. 为频繁查询的字段添加索引
-- 2. 定期清理访客日志表（可使用 clean_old_logs 存储过程）
-- 3. 考虑使用分区表处理大量日志数据
-- 4. 定期执行 ANALYZE TABLE 更新表统计信息
-- 5. 监控慢查询日志

-- ============================================
-- 备份建议
-- ============================================
-- 定期备份命令示例:
-- mysqldump -u root -p blog_db > backup_$(date +%Y%m%d).sql

-- 恢复命令示例:
-- mysql -u root -p blog_db < backup_20241027.sql
