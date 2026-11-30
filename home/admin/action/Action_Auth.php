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
     * 登录
     */
    public function login()
    {
        $this->view->set("message", "");
        $this->view->set("redirect", $this->safeRedirectPath());
        if (HttpSession::isHave('user_id')) {
            $this->redirectAfterLogin();
        } elseif (!empty($_POST)) {
            $user     = $this->model->Admin;
            $userdata = Admin::getOne(
                array(
                                "username" => $user->username,
                                "password" => $user->getPassword()
                            )
            );
            LogMe::log($userdata);
            if (empty($userdata)) {
                $this->view->set("message", "用户名或者密码错误");
            } else {
                HttpSession::set('user_id', $userdata->admin_id);
                HttpSession::set('username', $user->username);
                $this->redirectAfterLogin();
            }
        }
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
                $user->setPassword(md5($user->getPassword()));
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
