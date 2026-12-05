<?php

/**
 * -----------| 迁移脚本:后台管理员明文密码升级为哈希 |-----------
 *
 * 只处理仍是明文存储的账号；已经是 password_hash 哈希或旧 md5 的账号会跳过
 * （旧 md5 账号在下次登录成功时由 Action_Auth 自动升级）。
 *
 * 用法：php tools/migrate_admin_passwords.php
 *
 * @category Betterlife
 * @package tools
 */
require_once dirname(__DIR__) . "/init.php";

$dao   = DataObject::dao();
$table = ConfigDb::orm("Admin");
$esc   = function ($value) use ($dao) {
    if ($dao && $dao->connection) {
        return $dao->connection->real_escape_string((string)$value);
    }
    return addslashes((string)$value);
};

$rows    = sqlExecute("SELECT admin_id, username, password FROM " . $table);
$changed = 0;

if (!empty($rows) && is_array($rows)) {
    foreach ($rows as $row) {
        $stored = $row["password"];
        $info   = password_get_info($stored);
        if (!empty($info["algo"])) {
            echo "跳过 {$row['username']}：已是哈希存储\n";
            continue;
        }
        if (preg_match('/^[a-f0-9]{32}$/i', $stored)) {
            echo "跳过 {$row['username']}：旧 md5 存储，将在登录时自动升级\n";
            continue;
        }
        $hash = password_hash($stored, PASSWORD_DEFAULT);
        $sql  = "UPDATE " . $table . " SET password='" . $esc($hash) . "' WHERE admin_id=" . (int)$row["admin_id"];
        if (sqlExecute($sql)) {
            $changed++;
            echo "已升级 {$row['username']}\n";
        } else {
            echo "升级失败 {$row['username']}\n";
        }
    }
}

echo "完成：{$changed} 个账号的明文密码已升级为哈希存储\n";
