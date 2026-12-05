-- ------------------------------------------------------------
-- 升级脚本：后台「忘记密码」邮箱验证码找回
-- 适用版本：已有 bb_user_admin 表但无 email 字段的旧库
-- 执行方式：mysql -h127.0.0.1 -uroot -proot bb < install/db/mysql/upgrade_password_reset.sql
-- ------------------------------------------------------------

-- 1. 管理员表增加邮箱字段，用于接收重置验证码
ALTER TABLE `bb_user_admin`
  ADD COLUMN `email` varchar(200) DEFAULT NULL COMMENT '邮箱地址' AFTER `realname`;

-- 1b. 密码列扩容，兼容 password_hash 生成的哈希串
ALTER TABLE `bb_user_admin`
  MODIFY COLUMN `password` varchar(255) NOT NULL COMMENT '密码';

-- 2. 已有账号先从用户表迁移邮箱（存在同名账号时）
UPDATE `bb_user_admin` AS a
  INNER JOIN `bb_user_user` AS u ON a.`username` = u.`username`
SET a.`email` = u.`email`
WHERE a.`email` IS NULL OR a.`email` = '';

-- 3. 重置验证码表：只保存验证码哈希，不保存明文
CREATE TABLE IF NOT EXISTS `bb_user_password_reset` (
  `reset_id`   int(11) NOT NULL AUTO_INCREMENT COMMENT '标识',
  `admin_id`   int(11) NOT NULL COMMENT '管理员标识',
  `username`   varchar(200) NOT NULL COMMENT '用户名',
  `email`      varchar(200) NOT NULL COMMENT '接收邮箱',
  `token`      varchar(64)  NOT NULL COMMENT '本次重置会话令牌',
  `code_hash`  varchar(255) NOT NULL COMMENT '验证码哈希',
  `expires_at` int(11) NOT NULL COMMENT '过期时间(Unix时间戳)',
  `verified_at` int(11) DEFAULT NULL COMMENT '校验通过时间(Unix时间戳)',
  `used_at`    int(11) DEFAULT NULL COMMENT '重置完成时间(Unix时间戳)',
  `attempts`   int(11) NOT NULL DEFAULT '0' COMMENT '校验失败次数',
  `created_at` int(11) NOT NULL COMMENT '创建时间(Unix时间戳)',
  `ip`         varchar(64) DEFAULT NULL COMMENT '请求来源IP',
  PRIMARY KEY (`reset_id`),
  UNIQUE KEY `uk_token` (`token`),
  KEY `idx_admin` (`admin_id`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COMMENT='管理员密码重置验证码';
