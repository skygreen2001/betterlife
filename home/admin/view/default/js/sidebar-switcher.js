/*!
 * Betterlife Admin — Sidebar Style Switcher
 * 依赖 jQuery（在 layout.js 之后加载）
 */
(function ($) {
  'use strict';

  var KEY = 'betterlife_sidebar_style';
  var STYLES = [
    { id: 0, label: '原版样式', desc: 'Original · 未经改动', prompt: '保持后台侧边栏的原始样式，不做任何改动：深色窄条，白色图标与文字，绿色激活项，顶部折叠按钮，点击展开子菜单。' },
    { id: 1, label: '悬浮岛式', desc: 'Floating Sidebar', prompt: '侧边栏改为浮动面板（Floating Sidebar），四边留 16 像素外边距，圆角 20，配一层低透明度的柔和投影。' },
    { id: 2, label: '深色重底', desc: 'Dark Rail', prompt: 'Sidebar 使用深色背景（Dark Rail），常规项用低对比浅灰文字，仅激活项使用高亮强调色。' },
    { id: 3, label: '磨砂玻璃', desc: 'Glassmorphism', prompt: '侧边栏应用毛玻璃效果（Glassmorphism），背景色半透明，背景模糊 24 像素，边缘用亮白描边 1 像素。' },
    { id: 4, label: '双层图标轨', desc: 'Rail + Panel', prompt: '采用双层导航（Rail + Panel），左侧 72 像素图标轨切换模块，右侧 240 像素面板展示二级菜单。' },
    { id: 5, label: '折叠展开式', desc: 'Hover Expand', prompt: '侧边栏支持悬停展开（Hover Expand），宽度从 72 平滑过渡到 240，文字延迟 80 毫秒淡入，缓动曲线用缓出（ease-out）。' },
    { id: 6, label: '分组留白', desc: 'Grouped + Footer', prompt: '侧边栏导航分组（Grouped Nav），组间距 32 像素，组标题 11 像素大写灰字；底部固定用户区（Sticky Footer），中间列表单独滚动。' }
  ];

  // 把当前风格的提示词渲染到控制台/预览页卡片（同文件内直接渲染，避免跨文件依赖）
  function renderPromptCard(n) {
    var s = STYLES[n];
    if (!s) return;
    $('#sp-num').text(s.id);
    $('#sp-title').text(s.label);
    $('#sp-desc').text(s.desc);
    $('#sp-prompt').text(s.prompt);
  }

  function readSaved() {
    try {
      var v = parseInt(window.localStorage.getItem(KEY), 10);
      return v >= 0 && v <= 6 ? v : 0;
    } catch (e) {
      return 1;
    }
  }

  function save(n) {
    try { window.localStorage.setItem(KEY, String(n)); } catch (e) { /* ignore */ }
  }

  /** 应用风格：更新 body 属性、清理旧折叠状态、同步切换器 UI */
  function apply(n, persist) {
    n = parseInt(n, 10);
    if (isNaN(n) || n < 0 || n > 6) n = 0;

    // 0 = 原版：移除属性，所有主题样式失效，原 common.css 完全生效
    if (n === 0) {
      $('body').removeAttr('data-sidebar-style');
    } else {
      $('body').attr('data-sidebar-style', n);
      // 清理原 layout.js 的 pin 折叠状态与内联样式，避免与主题样式冲突
      $('.page-sidebar').removeClass('pin');
      $('.content-wrapper').removeClass('pin');
      $('.sidebar-nav > li > a span').removeAttr('style');
      $('.sidebar-nav ul').removeAttr('style');
      $('.sidebar-nav li a i.menu-right').removeClass('rotated');
    }

    // 同步切换器状态
    $('.sb-switcher-item').removeClass('active').filter('[data-style="' + n + '"]').addClass('active');
    $('.sb-current').text(STYLES[n].label);

    // 同步控制台/预览页的提示词卡片
    renderPromptCard(n);

    // 保留事件，供其他页面扩展监听
    $(document).trigger('sidebar:stylechange', [n, STYLES[n]]);

    if (persist) save(n);
  }

  function buildSwitcher() {
    var items = $.map(STYLES, function (s) {
      return '<button type="button" class="sb-switcher-item" data-style="' + s.id + '">' +
               '<span class="sb-num">' + s.id + '</span>' +
               '<span class="sb-label">' + s.label +
                 '<span class="sb-desc">' + s.desc + '</span>' +
               '</span>' +
             '</button>';
    }).join('');

    return '<div class="sb-switcher">' +
             '<div class="sb-switcher-panel">' +
               '<div class="sb-switcher-title">侧边栏风格</div>' + items +
             '</div>' +
             '<button type="button" class="sb-switcher-toggle">' +
               '<i class="fa fa-paint-brush"></i>' +
               '<span class="sb-current">原版样式</span>' +
               '<i class="fa fa-chevron-up sb-toggle-arrow"></i>' +
             '</button>' +
           '</div>';
  }

  $(function () {
    // 前台无侧边栏菜单的页面（博客、发现等）不参与侧边栏主题：
    // 这些页面的 #sidebar 是空 div，套用主题会把空 sidebar 撑成固定栏，造成多余的左右分栏。
    // 没有 .sidebar-nav 即视为无侧边栏页面，直接跳过注入与主题应用，保持原版全宽布局。
    if (!$('#sidebar .sidebar-nav').length) return;

    // 注入切换器
    $('body').append(buildSwitcher());

    // 初始化：读取保存的风格（默认原版样式）
    apply(readSaved(), false);

    // 展开 / 收起切换器
    $(document).on('click', '.sb-switcher-toggle', function (e) {
      e.stopPropagation();
      $(this).closest('.sb-switcher').toggleClass('open');
    });

    // 选择风格
    $(document).on('click', '.sb-switcher-item', function (e) {
      e.stopPropagation();
      apply($(this).attr('data-style'), true);
      $(this).closest('.sb-switcher').removeClass('open');
    });

    // 点击空白处收起
    $(document).on('click', function (e) {
      if (!$(e.target).closest('.sb-switcher').length) {
        $('.sb-switcher').removeClass('open');
      }
    });

    // 双层图标轨：切换右侧面板模块
    $(document).on('click', '.sidebar-rail .rail-btn', function (e) {
      e.preventDefault();
      var panel = $(this).attr('data-panel');
      $(this).addClass('active').siblings().removeClass('active');
      $('.page-sidebar').attr('data-panel', panel);
    });

    // 覆盖移动端侧边栏开关（原 layout.js 用 display toggle，与主题样式冲突）
    $('#btn-toggle-sidebar').off('click').on('click', function (e) {
      e.preventDefault();
      $('.page-sidebar').toggleClass('open-mobile');
    });

    // 提示词卡片：一键复制
    function fallbackCopy(text, cb) {
      var ta = $('<textarea>').val(text).css({ position: 'fixed', left: '-9999px' }).appendTo('body');
      ta.select();
      try { document.execCommand('copy'); } catch (e) { /* ignore */ }
      ta.remove();
      cb();
    }
    $(document).on('click', '#sp-copy', function () {
      var text = $('#sp-prompt').text();
      var $btn = $(this);
      var done = function () {
        var old = $btn.html();
        $btn.html('<i class="fa fa-check"></i> 已复制');
        setTimeout(function () { $btn.html(old); }, 1600);
      };
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(done, function () { fallbackCopy(text, done); });
      } else {
        fallbackCopy(text, done);
      }
    });
  });
})(jQuery);
