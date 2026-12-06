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
                            <form class="form-horizontal" method="post" action="{$url_base}index.php?go=admin.auth.changepassword">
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
                                        <button type="submit" class="btn btn-success">保存密码</button>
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
{/block}
