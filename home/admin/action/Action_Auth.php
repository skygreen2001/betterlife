<?php

/**
 * -----------| 控制器:访问授权 |-----------
 * @category Betterlife
 * @package web.admin.action
 * @author skygreen skygreen2001@gmail.com
 */
class Action_Auth extends ActionAdmin
{
    /**
     * 退出
     */
    public function logout()
    {
        HttpSession::remove("user_id");
        $this->redirect_url(Gc::$url_base . "index.php?go=admin.auth.login");
    }

    /**
     * 修改密码：当前账号已登录时可修改自己的登录密码
     */
    public function changepassword()
    {
        $this->view->set("message", "");
        $this->view->set("csrf_token", $this->changeCsrfToken());

        if (empty($_POST)) {
            return;
        }

        $sent = "";
        if (isset($_POST["csrf_token"])) {
            $sent = $_POST["csrf_token"];
        }
        if (!is_string($sent) || $sent === "" || !hash_equals($this->changeCsrfToken(), $sent)) {
            $this->view->set("message", "请求已过期，请刷新页面后重试");
            return;
        }

        $current = isset($_POST["current_password"]) ? (string)$_POST["current_password"] : "";
        $password = isset($_POST["password"]) ? (string)$_POST["password"] : "";
        $confirm  = isset($_POST["confirm"]) ? (string)$_POST["confirm"] : "";
        $adminId  = (int)HttpSession::get("user_id");
        $admin    = $adminId > 0 ? Admin::getById($adminId) : null;

        if (empty($admin)) {
            $this->view->set("message", "登录状态已失效，请重新登录");
            return;
        }
        if ($current === "" || $password === "" || $confirm === "") {
            $this->view->set("message", "请填写完整信息");
            return;
        }
        if (!self::passwordMatches($current, $admin->password)) {
            $this->view->set("message", "当前密码不正确");
            return;
        }
        if (strlen($password) < 5) {
            $this->view->set("message", "新密码至少需要 5 位");
            return;
        }
        if (strlen($password) > 64) {
            $this->view->set("message", "新密码不能超过 64 位");
            return;
        }
        if ($password !== $confirm) {
            $this->view->set("message", "两次输入的新密码不一致");
            return;
        }
        if (self::passwordMatches($password, $admin->password)) {
            $this->view->set("message", "新密码不能与当前密码相同");
            return;
        }

        $hash    = password_hash($password, PASSWORD_DEFAULT);
        $dao     = DataObject::dao();
        $hashSql = $dao && $dao->connection ? $dao->connection->real_escape_string($hash) : addslashes($hash);
        $updated = sqlExecute("UPDATE " . ConfigDb::orm("Admin") . " SET password='" . $hashSql . "' WHERE admin_id=" . $adminId);
        if (!$updated) {
            $this->view->set("message", "密码更新失败，请稍后重试");
            return;
        }

        // 改密后要求重新登录，避免旧会话继续使用
        HttpSession::remove("user_id");
        HttpSession::remove("username");
        HttpSession::remove("pwd_change_csrf");
        LogMe::log("管理员密码已修改: " . $admin->username . " (ID:" . $adminId . ")");
        $this->redirect("auth", "login", "changed=success");
        exit;
    }

    /**
     * 修改密码页面的 CSRF Token
     */
    private function changeCsrfToken()
    {
        $token = HttpSession::get("pwd_change_csrf");
        if (empty($token)) {
            $token = bin2hex(random_bytes(32));
            HttpSession::set("pwd_change_csrf", $token);
        }
        return $token;
    }

    /**
     * 登录
     */
    public function login()
    {
        $message = "";
        if (isset($_GET['reset']) && $_GET['reset'] === 'success') {
            $message = "密码重置成功，请使用新密码登录";
        } elseif (isset($_GET['changed']) && $_GET['changed'] === 'success') {
            $message = "密码修改成功，请使用新密码登录";
        }
        $this->view->set("message", $message);
        $this->view->set("redirect", $this->safeRedirectPath());
        if (HttpSession::isHave('user_id')) {
            $this->redirectAfterLogin();
        } elseif (!empty($_POST)) {
            $user     = $this->model->Admin;
            $userdata = Admin::getOne(array("username" => $user->username));
            $plain    = (string)$user->getPassword();
            $matched  = !empty($userdata) && self::passwordMatches($plain, $userdata->password);
            LogMe::log($userdata);
            if (!$matched) {
                $this->view->set("message", "用户名或者密码错误");
            } else {
                // 老的明文或 md5 密码登录成功后自动升级为哈希，库里逐步不再存明文
                self::upgradePassword($userdata->admin_id, $plain, $userdata->password);
                HttpSession::set('user_id', $userdata->admin_id);
                HttpSession::set('username', $user->username);
                $this->redirectAfterLogin();
            }
        }
    }

    /**
     * 校验密码：password_hash 生成的哈希优先，兼容历史 md5 与明文
     */
    private static function passwordMatches($plain, $stored)
    {
        if (!is_string($stored) || $stored === "") {
            return false;
        }
        $info = password_get_info($stored);
        if (!empty($info["algo"])) {
            return password_verify((string)$plain, $stored);
        }
        if (preg_match('/^[a-f0-9]{32}$/i', $stored)) {
            return hash_equals($stored, md5((string)$plain));
        }
        return hash_equals($stored, (string)$plain);
    }

    /**
     * 判断密码是否需要升级为哈希存储
     */
    private static function needsPasswordUpgrade($stored)
    {
        if (!is_string($stored) || $stored === "") {
            return false;
        }
        $info = password_get_info($stored);
        return empty($info["algo"]);
    }

    /**
     * 将明文或 md5 密码透明升级为 password_hash
     */
    private static function upgradePassword($adminId, $plain, $stored)
    {
        if (!self::needsPasswordUpgrade($stored)) {
            return;
        }
        $hash = password_hash((string)$plain, PASSWORD_DEFAULT);
        $dao  = DataObject::dao();
        $hashSql = $dao && $dao->connection ? $dao->connection->real_escape_string($hash) : addslashes($hash);
        sqlExecute("UPDATE " . ConfigDb::orm("Admin") . " SET password='" . $hashSql . "' WHERE admin_id=" . (int)$adminId);
        LogMe::log("管理员密码已升级为哈希存储: ID=" . $adminId);
    }

    /**
     * 找回密码：第一步页面
     */
    public function forgot()
    {
        ServicePasswordReset::clearSession();
        $this->view->set("message", "");
        $this->view->set("csrf_token", $this->resetCsrfToken());
    }

    /**
     * 找回密码：发送验证码
     */
    public function sendcode()
    {
        $result = $this->guardCsrf();
        if (!$result["success"]) {
            return $this->jsonResult($result);
        }
        $username = isset($_POST["username"]) ? $_POST["username"] : "";
        $email    = isset($_POST["email"]) ? $_POST["email"] : "";
        $ip       = isset($_SERVER["REMOTE_ADDR"]) ? $_SERVER["REMOTE_ADDR"] : "";
        return $this->jsonResult(ServicePasswordReset::requestCode($username, $email, $ip));
    }

    /**
     * 找回密码：校验验证码
     */
    public function verifycode()
    {
        $result = $this->guardCsrf();
        if (!$result["success"]) {
            return $this->jsonResult($result);
        }
        $code = isset($_POST["code"]) ? $_POST["code"] : "";
        return $this->jsonResult(ServicePasswordReset::verifyCode($code));
    }

    /**
     * 找回密码：设置新密码
     */
    public function resetpassword()
    {
        $result = $this->guardCsrf();
        if (!$result["success"]) {
            return $this->jsonResult($result);
        }
        $password = isset($_POST["password"]) ? $_POST["password"] : "";
        $confirm  = isset($_POST["confirm"]) ? $_POST["confirm"] : "";
        return $this->jsonResult(ServicePasswordReset::resetPassword($password, $confirm));
    }

    /**
     * 找回密码流程的 CSRF Token
     */
    private function resetCsrfToken()
    {
        $token = HttpSession::get("pwd_reset_csrf");
        if (empty($token)) {
            $token = bin2hex(random_bytes(32));
            HttpSession::set("pwd_reset_csrf", $token);
        }
        return $token;
    }

    /**
     * 校验找回密码接口的 CSRF Token
     */
    private function guardCsrf()
    {
        $sent = "";
        if (isset($_POST["csrf_token"])) {
            $sent = $_POST["csrf_token"];
        } elseif (isset($_SERVER["HTTP_X_CSRF_TOKEN"])) {
            $sent = $_SERVER["HTTP_X_CSRF_TOKEN"];
        }
        if (!is_string($sent) || $sent === "" || !hash_equals($this->resetCsrfToken(), $sent)) {
            return array("success" => false, "message" => "请求已过期，请刷新页面后重试", "expired" => true);
        }
        return array("success" => true);
    }

    /**
     * 统一输出 JSON
     */
    private function jsonResult($result)
    {
        header("Content-Type: application/json; charset=UTF-8");
        return json_encode($result, JSON_UNESCAPED_UNICODE);
    }

    /**
     * 注册
     */
    public function register()
    {
        $this->view->set("message", "");
        if (!empty($_POST)) {
            $user     = $this->model->Admin;
            $userdata = Admin::get(array("username" => $user->username));
            if (empty($userdata)) {
                $pass = $user->getPassword();
                $user->setPassword(password_hash($pass, PASSWORD_DEFAULT));
                $user->loginTimes = 0;
                $user->save();
                HttpSession::set('user_id', $user->admin_id);
                $this->redirect("index", "index");
            } else {
                $this->view->color = "red";
                $this->view->set("message", "该用户名已有用户注册!");
            }
        }
    }

    /**
     * 读取并校验登录回跳地址：仅允许同站绝对路径，避免开放跳转
     */
    private function safeRedirectPath()
    {
        $target = isset($_POST['redirect']) ? $_POST['redirect'] : (isset($_GET['redirect']) ? $_GET['redirect'] : '');
        if (empty($target) || !is_string($target)) {
            return '';
        }
        // 必须以 / 开头，且拒绝 //example.com 这类协议相对地址
        if (strpos($target, '/') !== 0 || strpos($target, '//') === 0) {
            return '';
        }
        // 拒绝反斜杠与控制字符，避免浏览器把路径解析成其他协议或主机
        if (strpos($target, '\\') !== false || preg_match('/[\x00-\x1F\x7F]/', $target)) {
            return '';
        }
        return $target;
    }

    /**
     * 登录成功后回跳来源页面；无合法回跳地址时进入后台首页
     */
    private function redirectAfterLogin()
    {
        $target = $this->safeRedirectPath();
        if (!empty($target)) {
            $scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
            $host   = isset($_SERVER['HTTP_HOST']) ? $_SERVER['HTTP_HOST'] : '';
            if (!empty($host)) {
                header('Location: ' . $scheme . '://' . $host . $target);
                exit;
            }
        }
        $this->redirect("index", "index");
    }
}
