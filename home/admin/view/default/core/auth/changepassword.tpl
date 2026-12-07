{extends file="$template_dir/layout/normal/layout.tpl"}
{block name=body}
    <div class="page-container">
        <div class="page-content">
            {include file="$template_dir/layout/normal/sidebar.tpl"}
            <div class="content-wrapper">
                <div class="main-content">
                    <div class="row">
                        <div class="breadcrumb-line">
                            <ul class="breadcrumb">
                                <li><a href="{$url_base}index.php?go=admin.index.index"><i class="icon-home2 position-left"></i> 首页</a></li>
                                <li class="active">修改密码</li>
                            </ul>
                        </div>
                    </div>

                    <div class="container-fluid edit">
                        <div class="row col-xs-12">
                            <form id="changePasswordForm" class="form-horizontal" method="post" action="{$url_base}index.php?go=admin.auth.changepassword">
                                <input type="hidden" name="csrf_token" value="{$csrf_token}">
                                {if $message}
                                <div class="form-group">
                                    <label class="col-sm-2 control-label error-msg">错误信息</label>
                                    <div class="col-sm-9 edit-view error-msg">{$message}</div>
                                </div>
                                {/if}
                                <div class="form-group">
                                    <label for="current_password" class="col-sm-2 control-label">当前密码</label>
                                    <div class="col-sm-9">
                                        <input id="current_password" name="current_password" type="password" class="form-control" placeholder="请输入当前密码" autocomplete="current-password">
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label for="password" class="col-sm-2 control-label">新密码</label>
                                    <div class="col-sm-9">
                                        <input id="password" name="password" type="password" class="form-control" placeholder="至少 5 位，不超过 64 位" autocomplete="new-password">
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label for="confirm" class="col-sm-2 control-label">确认新密码</label>
                                    <div class="col-sm-9">
                                        <input id="confirm" name="confirm" type="password" class="form-control" placeholder="请再次输入新密码" autocomplete="new-password">
                                    </div>
                                </div>
                                <div class="form-group">
                                    <div class="col-sm-9 col-sm-offset-2">
                                        <button id="btn-save-password" type="submit" class="btn btn-success">保存密码</button>
                                        <a class="btn btn-default" href="{$url_base}index.php?go=admin.index.index">取消</a>
                                    </div>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
            <div class="clearfix"></div>
        </div>
    </div>

    {include file="$template_dir/layout/normal/footer.tpl"}

    <div id="pwd-loading" class="pwd-loading" aria-hidden="true">
      <div class="pwd-loading-box">
        <span class="pwd-spinner"></span>
        <span>正在保存密码，请勿关闭页面…</span>
      </div>
    </div>

    <style type="text/css">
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
    </style>

    <script type="text/javascript">
      (function () {
        var form = $('#changePasswordForm');
        var btn = $('#btn-save-password');
        function hideLoading() {
          $('#pwd-loading').removeClass('is-active').attr('aria-hidden', 'true');
          $('body').removeClass('loading-open');
        }
        form.on('submit', function (e) {
          e.preventDefault();
          if (form.data('submitting')) return;
          form.data('submitting', true);
          btn.prop('disabled', true);
          $('#pwd-loading').addClass('is-active').attr('aria-hidden', 'false');
          $('body').addClass('loading-open');
          // 留一帧让浏览器绘制 loading，再提交表单
          setTimeout(function () { form[0].submit(); }, 100);
        });
        window.addEventListener('pageshow', function (e) {
          if (e.persisted) {
            hideLoading();
            form.data('submitting', false);
            btn.prop('disabled', false);
          }
        });
      })();
    </script>
{/block}
