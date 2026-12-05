<?php

/**
 * -----------| 服务类:后台管理员密码找回 |-----------
 *
 * 流程：用户名+邮箱 -> 发送验证码 -> 校验验证码 -> 设置新密码。
 * 验证码只以哈希形式入库，且与 Session 中的令牌绑定；
 * 未配置 SMTP 时，开发环境会在页面上直接展示验证码，方便本地联调。
 *
 * @category Betterlife
 * @package services
 * @author skygreen skygreen2001@gmail.com
 */
class ServicePasswordReset
{
    /**
     * 读取找回密码配置
     */
    public static function config($key)
    {
        $defaults = array(
            "code_length"     => 6,
            "code_ttl"        => 900,
            "resend_interval" => 60,
            "max_attempts"    => 5,
            "verify_window"   => 600
        );
        $config = isset(Gc::$password_reset_config) ? Gc::$password_reset_config : array();
        if (isset($config[$key])) {
            return $config[$key];
        }
        return isset($defaults[$key]) ? $defaults[$key] : null;
    }

    /**
     * 重置码表名
     */
    private static function table()
    {
        return ConfigDb::$table_prefix . 'user_password_reset';
    }

    /**
     * SQL 字符串转义
     */
    private static function esc($value)
    {
        $dao = DataObject::dao();
        if ($dao && $dao->connection) {
            return $dao->connection->real_escape_string((string)$value);
        }
        return addslashes((string)$value);
    }

    private static function fail($message, $extra = array())
    {
        return array_merge(array("success" => false, "message" => $message), $extra);
    }

    private static function ok($message, $extra = array())
    {
        return array_merge(array("success" => true, "message" => $message), $extra);
    }

    /**
     * 邮箱脱敏显示
     */
    public static function maskEmail($email)
    {
        $parts = explode("@", (string)$email, 2);
        if (count($parts) != 2) {
            return "***";
        }
        $name   = $parts[0];
        $domain = $parts[1];
        if (strlen($name) <= 2) {
            $masked = substr($name, 0, 1) . "***";
        } else {
            $masked = substr($name, 0, 2) . "***" . substr($name, -1);
        }
        return $masked . "@" . $domain;
    }

    /**
     * 清理本次找回流程的会话状态
     */
    public static function clearSession()
    {
        HttpSession::remove("pwd_reset_token");
        HttpSession::remove("pwd_reset_verified");
    }

    /**
     * 第一步：校验用户名与邮箱，生成并发送验证码
     * @return array
     */
    public static function requestCode($username, $email, $ip = "")
    {
        $username = trim((string)$username);
        $email    = trim((string)$email);
        if ($username === "" || $email === "") {
            return self::fail("请填写用户名和邮箱");
        }
        if (strlen($username) > 200 || strlen($email) > 200) {
            return self::fail("输入内容过长");
        }
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            return self::fail("邮箱格式不正确");
        }

        $admin = Admin::getOne(array("username" => $username, "email" => $email));
        if (empty($admin)) {
            return self::fail("用户名或邮箱不正确");
        }

        $now     = time();
        $resend  = max(0, (int)self::config("resend_interval"));
        $last    = self::latestByAdmin((int)$admin->admin_id);
        $waiting = 0;
        if ($last && empty($last["used_at"])) {
            $waiting = $resend - ($now - (int)$last["created_at"]);
            if ($waiting > 0) {
                return self::fail("发送过于频繁，请 " . $waiting . " 秒后再试", array("retry_after" => $waiting));
            }
        }
        // 作废旧验证码，避免同时存在多个可用验证码
        self::invalidateByAdmin((int)$admin->admin_id, $now);

        $length = max(4, min(8, (int)self::config("code_length")));
        $code   = str_pad((string)random_int(0, (int)pow(10, $length) - 1), $length, "0", STR_PAD_LEFT);
        $token  = bin2hex(random_bytes(24));
        $ttl    = max(60, (int)self::config("code_ttl"));
        $hash   = password_hash($code, PASSWORD_DEFAULT);
        $table  = self::table();

        $sql = sprintf(
            "INSERT INTO %s (admin_id, username, email, token, code_hash, expires_at, attempts, created_at, ip) VALUES ('%d', '%s', '%s', '%s', '%s', '%d', 0, '%d', '%s')",
            $table,
            (int)$admin->admin_id,
            self::esc($username),
            self::esc($email),
            self::esc($token),
            self::esc($hash),
            $now + $ttl,
            $now,
            self::esc($ip)
        );
        $resetId = sqlExecute($sql);
        if (!$resetId) {
            return self::fail("验证码生成失败，请稍后重试");
        }

        HttpSession::set("pwd_reset_token", $token);
        HttpSession::set("pwd_reset_verified", false);

        $subject = "Betterlife 后台 - 密码重置验证码";
        $content = "<p>您好 " . htmlspecialchars($username, ENT_QUOTES, "UTF-8") . "：</p>"
                 . "<p>您正在重置 Betterlife 后台密码，验证码是：</p>"
                 . "<p style='font-size:24px;font-weight:bold;letter-spacing:4px;'>" . $code . "</p>"
                 . "<p>验证码 " . ceil($ttl / 60) . " 分钟内有效，请勿转发给他人。</p>"
                 . "<p>若非本人操作，请忽略此邮件。</p>";
        $from = isset(Gc::$email_config["sendmail_from"]) ? Gc::$email_config["sendmail_from"] : "noreply@example.com";

        $devCode = null;
        if (UtilEmailer::isConfigured() || !Gc::$dev_debug_on) {
            $result = UtilEmailer::sendEmail($from, Gc::$site_name, $email, $username, $subject, $content);
            if (empty($result["success"])) {
                self::markUsed((int)$resetId, $now);
                self::clearSession();
                return self::fail("验证码邮件发送失败：" . $result["info"]);
            }
        } else {
            // 本地未配置 SMTP：不真正发信，把验证码回显给页面用于测试
            $devCode = $code;
        }

        return self::ok("验证码已发送，请查收邮箱", array(
            "email"      => self::maskEmail($email),
            "expires_in" => $ttl,
            "dev_code"   => $devCode
        ));
    }

    /**
     * 第二步：校验验证码
     */
    public static function verifyCode($code)
    {
        $token = HttpSession::get("pwd_reset_token");
        if (empty($token)) {
            return self::fail("请先获取验证码", array("expired" => true));
        }
        $row = self::byToken($token);
        if (empty($row)) {
            return self::fail("验证码记录不存在，请重新获取", array("expired" => true));
        }

        $now = time();
        $max = max(1, (int)self::config("max_attempts"));
        if (!empty($row["used_at"])) {
            return self::fail("本次重置已完成，请重新申请", array("expired" => true));
        }
        if ((int)$row["expires_at"] < $now) {
            return self::fail("验证码已过期，请重新获取", array("expired" => true));
        }
        if ((int)$row["attempts"] >= $max) {
            return self::fail("错误次数过多，请重新获取验证码", array("expired" => true));
        }
        if (!empty($row["verified_at"])) {
            HttpSession::set("pwd_reset_verified", true);
            return self::ok("验证码校验通过");
        }

        $code = trim((string)$code);
        if ($code === "" || !password_verify($code, $row["code_hash"])) {
            $attempts = (int)$row["attempts"] + 1;
            sqlExecute("UPDATE " . self::table() . " SET attempts=" . $attempts . " WHERE reset_id=" . (int)$row["reset_id"]);
            $left = $max - $attempts;
            if ($left <= 0) {
                return self::fail("错误次数过多，请重新获取验证码", array("expired" => true));
            }
            return self::fail("验证码不正确，还可尝试 " . $left . " 次", array("remaining" => $left));
        }

        sqlExecute("UPDATE " . self::table() . " SET verified_at=" . $now . " WHERE reset_id=" . (int)$row["reset_id"]);
        HttpSession::set("pwd_reset_verified", true);
        return self::ok("验证码校验通过");
    }

    /**
     * 第三步：设置新密码
     */
    public static function resetPassword($password, $confirm)
    {
        $password = (string)$password;
        if (strlen($password) < 6) {
            return self::fail("新密码至少需要 6 位");
        }
        if (strlen($password) > 64) {
            return self::fail("新密码不能超过 64 位");
        }
        if ($password !== (string)$confirm) {
            return self::fail("两次输入的密码不一致");
        }

        $token    = HttpSession::get("pwd_reset_token");
        $verified = HttpSession::get("pwd_reset_verified");
        if (empty($token) || !$verified) {
            return self::fail("请先完成验证码校验", array("expired" => true));
        }
        $row = self::byToken($token);
        if (empty($row) || empty($row["verified_at"]) || !empty($row["used_at"])) {
            return self::fail("重置链接已失效，请重新申请", array("expired" => true));
        }
        $now    = time();
        $window = max(60, (int)self::config("verify_window"));
        if ($now - (int)$row["verified_at"] > $window) {
            return self::fail("确认超时，请重新获取验证码", array("expired" => true));
        }

        $hash  = password_hash($password, PASSWORD_DEFAULT);
        $admin = ConfigDb::orm("Admin");
        $sql   = sprintf(
            "UPDATE %s SET password='%s' WHERE admin_id='%d'",
            $admin,
            self::esc($hash),
            (int)$row["admin_id"]
        );
        if (!sqlExecute($sql)) {
            return self::fail("密码更新失败，请稍后重试");
        }

        self::markUsed((int)$row["reset_id"], $now);
        self::clearSession();
        LogMe::log("管理员密码已通过找回流程重置: " . $row["username"] . " (ID:" . $row["admin_id"] . ")");
        return self::ok("密码重置成功，请使用新密码登录");
    }

    /**
     * 按管理员查找最新一条重置记录
     */
    private static function latestByAdmin($adminId)
    {
        $sql = "SELECT * FROM " . self::table() . " WHERE admin_id=" . (int)$adminId . " ORDER BY created_at DESC LIMIT 1";
        $rows = sqlExecute($sql);
        return !empty($rows) ? $rows[0] : null;
    }

    /**
     * 按令牌查找重置记录
     */
    private static function byToken($token)
    {
        $sql = "SELECT * FROM " . self::table() . " WHERE token='" . self::esc($token) . "' LIMIT 1";
        $rows = sqlExecute($sql);
        return !empty($rows) ? $rows[0] : null;
    }

    /**
     * 将某管理员此前未使用的验证码置为已使用
     */
    private static function invalidateByAdmin($adminId, $now)
    {
        sqlExecute("UPDATE " . self::table() . " SET used_at=" . (int)$now . " WHERE admin_id=" . (int)$adminId . " AND used_at IS NULL");
    }

    /**
     * 标记某条验证码已使用
     */
    private static function markUsed($resetId, $now)
    {
        sqlExecute("UPDATE " . self::table() . " SET used_at=" . (int)$now . " WHERE reset_id=" . (int)$resetId);
    }
}
