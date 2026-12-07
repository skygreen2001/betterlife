{extends file="$template_dir/layout/layout_login.tpl"}
{block name=body}
<body class="login">
    <!--content begin-->
    <div class="page-container login-container">
      <main>
        <div class="content-wrapper">
          <div class="content">
            <div class="panel panel-body login-form">
              <div class="bb-icon">BB</div>

              <div class="text-center">
                <div class="icon-object border-warning-400 text-warning-400"><i class="fa fa-key"></i></div>
                <h5 class="content-group-lg">找回密码</h5>
                <p class="forgot-subtitle">通过注册邮箱接收验证码，重设后台登录密码</p>
              </div>

              <div class="steps">
                <div class="step active" data-step="1"><span>1</span><em>验证身份</em></div>
                <div class="step" data-step="2"><span>2</span><em>输入验证码</em></div>
                <div class="step" data-step="3"><span>3</span><em>设置新密码</em></div>
              </div>

              <input type="hidden" id="csrf_token" value="{$csrf_token}">

              <!-- step 1 -->
              <div class="forgot-step" id="step-1">
                <div class="form-group has-feedback has-feedback-left">
                  <input id="username" type="text" class="form-control" placeholder="用户名" autocomplete="username">
                  <div class="form-control-feedback"><i class="fa fa-user text-muted"></i></div>
                </div>
                <div class="form-group has-feedback has-feedback-left">
                  <input id="email" type="email" class="form-control" placeholder="注册邮箱" autocomplete="email">
                  <div class="form-control-feedback"><i class="fa fa-envelope text-muted"></i></div>
                </div>
                <p class="message" id="msg-1">{$message}</p>
                <div class="form-group">
                  <button type="button" class="btn bg-blue btn-block" id="btn-send">发送验证码 <i class="fa fa-chevron-circle-right"></i></button>
                </div>
              </div>

              <!-- step 2 -->
              <div class="forgot-step hidden" id="step-2">
                <p class="tip">验证码已发送至 <b id="masked-email"></b>，有效期 <span id="ttl">15</span> 分钟。</p>
                <div class="form-group has-feedback has-feedback-left">
                  <input id="code" type="text" class="form-control code-input" placeholder="6 位验证码" maxlength="6" inputmode="numeric" autocomplete="one-time-code">
                  <div class="form-control-feedback"><i class="fa fa-shield text-muted"></i></div>
                </div>
                <div id="dev-code-box" class="dev-code hidden">
                  开发环境未配置 SMTP，本次验证码：<b id="dev-code"></b>
                </div>
                <p class="message" id="msg-2"></p>
                <div class="form-group">
                  <button type="button" class="btn bg-blue btn-block" id="btn-verify">验证并继续 <i class="fa fa-chevron-circle-right"></i></button>
                </div>
                <div class="text-center resend-line">
                  <a href="javascript:;" id="btn-resend" class="disabled">重新发送 (<span id="countdown">60</span>s)</a>
                  <span class="sep">|</span>
                  <a href="javascript:;" class="back-step" data-from="2">修改邮箱</a>
                </div>
              </div>

              <!-- step 3 -->
              <div class="forgot-step hidden" id="step-3">
                <div class="form-group has-feedback has-feedback-left">
                  <input id="password" type="password" class="form-control" placeholder="新密码（至少 5 位）" autocomplete="new-password">
                  <div class="form-control-feedback"><i class="fa fa-lock text-muted"></i></div>
                </div>
                <div class="form-group has-feedback has-feedback-left">
                  <input id="confirm" type="password" class="form-control" placeholder="确认新密码" autocomplete="new-password">
                  <div class="form-control-feedback"><i class="fa fa-lock text-muted"></i></div>
                </div>
                <p class="message" id="msg-3"></p>
                <div class="form-group">
                  <button type="button" class="btn bg-blue btn-block" id="btn-reset">确认重置 <i class="fa fa-check-circle"></i></button>
                </div>
              </div>

              <!-- done -->
              <div class="forgot-step hidden" id="step-done">
                <div class="done-icon"><i class="fa fa-check"></i></div>
                <p class="done-text">密码重置成功</p>
                <p class="done-sub">现在可以用新密码登录后台了。</p>
                <div class="form-group">
                  <a class="btn bg-blue btn-block" href="{$url_base}index.php?go=admin.auth.login&amp;reset=success">返回登录 <i class="fa fa-chevron-circle-right"></i></a>
                </div>
              </div>

              <div class="login-back">
                <a href="{$url_base}index.php?go=admin.auth.login"><i class="fa fa-arrow-left"></i> 返回登录</a>
              </div>
            </div>
          </div>
        </div>
      </main>

      {include file="$template_dir/layout/normal/footer.tpl"}
    </div>

    <div id="pwd-loading" class="pwd-loading" aria-hidden="true">
      <div class="pwd-loading-box">
        <span class="pwd-spinner"></span>
        <span id="pwd-loading-text">正在处理，请稍候…</span>
      </div>
    </div>

    <style type="text/css">
      /* 统一主题色：与登录页背景 / BB 图标一致的绿色 #77CC6E */
      body.loading-open { overflow: hidden; }
      .pwd-loading { position: fixed; top: 0; right: 0; bottom: 0; left: 0; width: 100vw; height: 100vh;
        z-index: 2147483647; background: rgba(16,24,32,.55); -webkit-backdrop-filter: blur(2px); backdrop-filter: blur(2px);
        display: none; align-items: center; justify-content: center; }
      .pwd-loading.is-active { display: flex; }
      .pwd-loading-box { background: #fff; border: 1px solid rgba(255,255,255,.6); border-radius: 8px;
        padding: 22px 34px; min-width: 220px; box-shadow: 0 12px 40px rgba(0,0,0,.25);
        text-align: center; color: #333; font-size: 14px; }
      .pwd-loading-box .pwd-spinner { display: inline-block; width: 30px; height: 30px; margin-bottom: 12px;
        border: 3px solid rgba(119,204,110,.25); border-top-color: #77CC6E; border-radius: 50%;
        animation: pwd-spin .8s linear infinite; }
      @keyframes pwd-spin { to { transform: rotate(360deg); } }
      .forgot-subtitle { margin: 8px 0 0; color: #999; font-size: 12px; }
      .steps { display: flex; margin: 22px 0 18px; border-bottom: 1px solid #eee; padding-bottom: 12px; }
      .steps .step { flex: 1; text-align: center; color: #bbb; font-size: 12px; }
      .steps .step span { display: inline-block; width: 22px; height: 22px; line-height: 22px; border-radius: 50%;
        background: #eee; color: #999; margin-right: 5px; font-size: 12px; }
      .steps .step em { font-style: normal; }
      .steps .step.active { color: #77CC6E; font-weight: 600; }
      .steps .step.active span { background: #77CC6E; color: #fff; }
      .steps .step.done { color: #77CC6E; }
      .steps .step.done span { background: #77CC6E; color: #fff; }
      .forgot-step.hidden { display: none; }
      .forgot-step .message { min-height: 18px; margin: 2px 0 10px; color: #e74c3c; font-size: 12px; }
      .forgot-step .message.ok { color: #77CC6E; }
      .forgot-step .tip { color: #666; font-size: 13px; margin: 0 0 12px; }
      .forgot-step .btn.bg-blue, #step-done .btn.bg-blue { background-color: #77CC6E; border-color: #77CC6E; color: #fff; }
      .forgot-step .btn.bg-blue:hover, #step-done .btn.bg-blue:hover { background-color: #6BC062; border-color: #6BC062; color: #fff; }
      .code-input { letter-spacing: 8px; font-size: 18px; text-align: center; }
      .dev-code { background: #fff8e1; border: 1px dashed #ffb300; color: #8a6d3b; padding: 8px 10px;
        border-radius: 4px; font-size: 13px; margin-bottom: 10px; }
      .resend-line { font-size: 12px; color: #999; margin-top: 12px; }
      .resend-line a { color: #77CC6E; }
      .resend-line a.disabled { color: #bbb; pointer-events: none; }
      .resend-line .sep { margin: 0 8px; color: #ddd; }
      .login-back { text-align: center; margin-top: 16px; font-size: 12px; }
      .login-back a { color: #999; }
      .done-icon { width: 56px; height: 56px; line-height: 56px; border-radius: 50%; background: #77CC6E;
        color: #fff; font-size: 26px; margin: 6px auto 14px; text-align: center; }
      .done-text { text-align: center; font-size: 16px; font-weight: 600; margin: 0 0 6px; }
      .done-sub { text-align: center; color: #999; font-size: 12px; margin: 0 0 22px; }
    </style>

    <script src="{$template_url}js/common/bower/bower.min.js"></script>
    <script type="text/javascript">
      (function () {
        var csrf = $('#csrf_token').val();
        var endpoint = '{$url_base}index.php?go=admin.auth.';
        var currentStep = 1;
        var resendTimer = null;
        var lastRequest = { username: '', email: '' };
        var loadingLabels = {
          sendcode: '正在发送验证码，请勿关闭页面…',
          verifycode: '正在校验验证码，请勿关闭页面…',
          resetpassword: '正在重置密码，请勿关闭页面…'
        };

        function setLoading(text) {
          $('#pwd-loading-text').text(text || '正在处理，请稍候…');
          $('#pwd-loading').addClass('is-active').attr('aria-hidden', 'false');
          $('body').addClass('loading-open');
        }

        function clearLoading() {
          $('#pwd-loading').removeClass('is-active').attr('aria-hidden', 'true');
          $('body').removeClass('loading-open');
        }

        function showStep(step) {
          currentStep = step;
          var key = step === 4 ? 'done' : String(step);
          $('.forgot-step').addClass('hidden');
          $('#step-' + key).removeClass('hidden');
          $('.steps .step').each(function () {
            var s = Number($(this).data('step'));
            $(this).removeClass('active done');
            if (s === step) $(this).addClass('active');
            else if (s < step) $(this).addClass('done');
          });
          $('.steps').toggleClass('hidden', step === 4);
          $('.login-back').toggleClass('hidden', step === 4);
        }

        function message(id, text, ok) {
          $('#' + id).text(text || '').toggleClass('ok', !!ok);
        }

        function post(action, data, done) {
          data.csrf_token = csrf;
          setLoading(loadingLabels[action]);
          $.ajax({
            url: endpoint + action,
            type: 'POST',
            data: data,
            dataType: 'json',
            success: function (res) { done(res || {}); },
            error: function () { done({ success: false, message: '网络异常，请稍后重试' }); },
            complete: function () { clearLoading(); }
          });
        }

        function startCountdown(seconds) {
          if (resendTimer) clearInterval(resendTimer);
          var left = Number(seconds) || 60;
          var btn = $('#btn-resend');
          btn.addClass('disabled').find('span').text(left);
          resendTimer = setInterval(function () {
            left--;
            btn.find('span').text(Math.max(left, 0));
            if (left <= 0) {
              clearInterval(resendTimer);
              btn.removeClass('disabled');
            }
          }, 1000);
        }

        function afterCodeSent(res) {
          if (!res.success) {
            message('msg-1', res.message);
            if (res.expired) { showStep(1); }
            if (res.retry_after) startCountdown(res.retry_after);
            return;
          }
          $('#masked-email').text(res.email || lastRequest.email);
          $('#ttl').text(Math.ceil((res.expires_in || 900) / 60));
          if (res.dev_code) {
            $('#dev-code').text(res.dev_code);
            $('#dev-code-box').removeClass('hidden');
          } else {
            $('#dev-code-box').addClass('hidden');
          }
          message('msg-1', '', true);
          $('#code').val('').focus();
          showStep(2);
          startCountdown(60);
        }

        $('#btn-send').on('click', function () {
          var username = $.trim($('#username').val());
          var email = $.trim($('#email').val());
          if (!username || !email) { message('msg-1', '请填写用户名和邮箱'); return; }
          lastRequest = { username: username, email: email };
          var btn = $(this).prop('disabled', true);
          message('msg-1', '正在发送...', true);
          post('sendcode', lastRequest, function (res) {
            btn.prop('disabled', false);
            afterCodeSent(res);
          });
        });

        $('#btn-resend').on('click', function () {
          if ($(this).hasClass('disabled')) return;
          post('sendcode', lastRequest, function (res) { afterCodeSent(res); });
        });

        $('.back-step').on('click', function () {
          if (resendTimer) { clearInterval(resendTimer); resendTimer = null; }
          showStep(Number($(this).data('from')) - 1);
        });

        $('#btn-verify').on('click', function () {
          var code = $.trim($('#code').val());
          if (!code) { message('msg-2', '请输入验证码'); return; }
          var btn = $(this).prop('disabled', true);
          message('msg-2', '正在校验...', true);
          post('verifycode', { code: code }, function (res) {
            btn.prop('disabled', false);
            if (!res.success) {
              message('msg-2', res.message);
              if (res.expired) { showStep(1); }
              return;
            }
            if (resendTimer) { clearInterval(resendTimer); resendTimer = null; }
            message('msg-2', '', true);
            $('#password').val('').focus();
            showStep(3);
          });
        });

        $('#btn-reset').on('click', function () {
          var password = $('#password').val();
          var confirm = $('#confirm').val();
          if (!password || !confirm) { message('msg-3', '请填写并确认新密码'); return; }
          var btn = $(this).prop('disabled', true);
          message('msg-3', '正在重置...', true);
          post('resetpassword', { password: password, confirm: confirm }, function (res) {
            btn.prop('disabled', false);
            if (!res.success) {
              message('msg-3', res.message);
              if (res.expired) { showStep(1); }
              return;
            }
            showStep(4);
          });
        });

        $('#code, #password, #confirm').on('keydown', function (e) {
          if (e.keyCode !== 13) return;
          if (currentStep === 2) $('#btn-verify').click();
          if (currentStep === 3) $('#btn-reset').click();
        });

        $('.login-container').css('min-height', $(window).height());
        $(window).resize(function () { $('.login-container').css('min-height', $(window).height()); });
      })();
    </script>
</body>
{/block}
