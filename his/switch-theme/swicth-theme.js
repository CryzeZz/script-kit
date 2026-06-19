(function() {
  // 创建容器
  var container = document.createElement('div');
  container.id = '__theme-switcher__';
  container.style.cssText = [
    'position: fixed',
    'bottom: 20px',
    'left: 20px',
    'z-index: 9999999',
    'display: flex',
    'flex-direction: column',
    'gap: 8px'
  ].join(';');

  // 按钮配置
  var themes = [
    { label: '海蓝', theme: 'bgseablue', bg: '#E3E7FA', color: '#000000' },
    { label: '天蓝', theme: 'bgliteblue', bg: '#E6F1FF', color: '#000000' },
    { label: '夜间', theme: 'bgdark',     bg: '#20243E', color: '#ffffff' }
  ];

  themes.forEach(function(item) {
    var btn = document.createElement('button');
    btn.textContent = item.label;
    btn.style.cssText = [
      'padding: 6px 16px',
      'background: ' + item.bg,
      'color: ' + item.color,
      'border: none',
      'border-radius: 4px',
      'cursor: pointer',
      'font-size: 13px',
      'box-shadow: 0 2px 6px rgba(0,0,0,.3)',
      'transition: opacity .2s'
    ].join(';');
    btn.onmouseover = function() { this.style.opacity = '0.75'; };
    btn.onmouseout  = function() { this.style.opacity = '1';    };
    btn.onclick = function() { $.hisui.switchTheme(item.theme); };
    container.appendChild(btn);
  });

  // 避免重复注入
  var old = document.getElementById('__theme-switcher__');
  if (old) old.remove();

  document.body.appendChild(container);
})();