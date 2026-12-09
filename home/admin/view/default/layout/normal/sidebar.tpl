            <div class="sidebar page-sidebar" data-panel="0">
              <div class="sidebar-content">

                <!-- 品牌区 -->
                <div class="sidebar-brand">
                  <span class="brand-logo"><i class="fa fa-compass"></i></span>
                  <span class="brand-name">Betterlife</span>
                </div>

                <!-- 双层图标轨（风格4用） -->
                <div class="sidebar-rail">
                  <a href="#" class="rail-btn active" data-panel="0" title="工作台"><i class="fa fa-th-large"></i></a>
                  <a href="#" class="rail-btn" data-panel="1" title="内容分类"><i class="fa fa-book"></i></a>
                  <a href="#" class="rail-btn" data-panel="2" title="其它"><i class="fa fa-compass"></i></a>
                </div>

                <div class="sidebar-main">
                  <ul class="navigation-header">
                    <li ><a href="#"><i class="fa fa-th-list" title="功能导航"></i></a></li>
                  </ul>

                  <div class="sidebar-scroll">
                    <ul class="sidebar-nav">

                      <!-- 组 0：工作台 -->
                      <li class="nav-group-title" data-group="0"><span>工作台</span></li>
                      <li data-group="0"><a href="{$url_base}index.php?go=admin.index.index"><i class="fa fa-dashboard"></i> <span>控制台</span></a></li>
                      <li data-group="0">
                        <a href="{$url_base}index.php?go=admin.blog.lists"><i class="fa fa-life-ring"></i> <span>博客</span></a>
                      </li>

                      <!-- 组 1：内容分类 -->
                      <li class="nav-group-title" data-group="1"><span>内容分类</span></li>
                      <li data-role="dropdown" data-group="1">
                        <a class="has-ul" href="#collapse-it" aria-expanded="false" aria-controls="collapse-it"><i class="fa fa-book"></i> <span>科技类</span><i class="glyphicon glyphicon-menu-right menu-right"></i></a>
                        <ul class="sub-menu" id="collapse-it">
                          <li><a href="https://wx.qq.com/" target="_blank">微信</a></li>
                          <li><a href="https://www.baidu.com/" target="_blank">百度</a></li>
                          <li><a href="https://www.aliyun.com/" target="_blank">阿里巴巴</a></li>
                          <li><a href="http://www.huawei.com/cn/" target="_blank">华为</a></li>
                          <li><a href="http://www.vivo.com.cn/" target="_blank">vivo</a></li>
                          <li><a href="https://www.mi.com/" target="_blank">小米</a></li>
                          <li role="separator" class="nav-splitter"></li>
                          <li><a href="https://www.jd.com/" target="_blank">京东</a></li>
                          <li><a href="http://www.10086.cn/" target="_blank">移动</a></li>
                          <li><a href="http://www.12306.com/" target="_blank">交通</a></li>
                        </ul>
                      </li>
                      <li data-group="1">
                        <a class="has-ul" href="#collapse-philosophy" aria-expanded="false" aria-controls="collapse-philosophy"><i class="fa fa-user"></i> <span>哲学类</span><i class="glyphicon glyphicon-menu-right menu-right"></i></a>
                        <ul class="sub-menu" id="collapse-philosophy">
                          <li><a href="https://baike.baidu.com/item/儒家思想/742125" target="_blank">儒家</a></li>
                          <li><a href="http://www.christiantimes.cn/" target="_blank">基督</a></li>
                          <li><a href="http://www.liaotuo.org/" target="_blank">佛教</a></li>
                          <li><a href="https://baike.baidu.com/item/伊斯兰教/242135?fr=aladdin" target="_blank">伊斯兰教</a></li>
                          <li><a href="https://baike.baidu.com/item/唯物主义" target="_blank">唯物主义</a></li>
                        </ul>
                      </li>
                      <li data-role="dropdown" data-group="1">
                        <a class="has-ul" href="#collapse-art" aria-expanded="false" aria-controls="collapse-art"><i class="fa fa-music"></i> <span>艺术类</span><i class="glyphicon glyphicon-menu-right menu-right"></i></a>
                        <ul class="sub-menu" id="collapse-art">
                          <li><a href="http://www.pengfu.com/" target="_blank"><span>生活</span></a></li>
                          <li><a href="https://y.qq.com/" target="_blank">音乐</a></li>
                          <li><a href="http://www.iqiyi.com/" target="_blank">电影</a></li>
                          <li><a href="https://www.douban.com/" target="_blank">文学</a></li>
                          <li><a href="https://zh.wikipedia.org/wiki/舞蹈" target="_blank">舞蹈</a></li>
                          <li><a href="http://image.baidu.com/" target="_blank">绘画</a></li>
                          <li><a href="https://www.62icon.com/blog/detail/世界上15個最令人印象深刻的雕塑藝術│sculpture.200" target="_blank">雕塑</a></li>
                        </ul>
                      </li>

                      <!-- 组 2：更多 -->
                      <li class="nav-group-title" data-group="2"><span>更多</span></li>
                      <li data-group="2">
                        <a href="http://www.cankaoxiaoxi.com/" target="_blank"><i class="fa fa-arrow-circle-o-right"></i> <span>军事类</span></a>
                      </li>
                      <li data-group="2">
                        <a href="http://www.toutiao.com/" target="_blank"><i class="fa fa-film"></i> <span>综合类</span></a>
                      </li>
                      <li data-group="2">
                        <a href="http://www.w3school.com.cn/index.html" target="_blank"><i class="fa fa-opera"></i> <span>其它</span></a>
                      </li>
                    </ul>
                  </div><!-- /.sidebar-scroll -->

                  <!-- 底部固定用户区 -->
                  <div class="sidebar-footer">
                    <span class="user-avatar"><i class="fa fa-user"></i></span>
                    <span class="user-meta">
                      <span class="user-name">{$smarty.session.username|default:'管理员'}</span>
                      <span class="user-role">后台管理员</span>
                    </span>
                    <a class="user-logout" href="{$url_base}index.php?go=admin.auth.logout" title="退出"><i class="fa fa-sign-out"></i></a>
                  </div>
                </div><!-- /.sidebar-main -->

              </div>
            </div>
