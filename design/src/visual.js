/* 玄猫格致 InkWeave · 视觉规范页逻辑 v2 */
(function () {
  'use strict';
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
  const root = document.documentElement;
  const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const reduced = () => root.dataset.reduceMotion === 'true' || matchMedia('(prefers-reduced-motion: reduce)').matches;

  /* ── 主题与动效开关 ─────────────────────────────────── */
  const applyTheme = (dark) => {
    root.dataset.theme = dark ? 'dark' : 'light';
    const b = $('#theme-toggle');
    b.setAttribute('aria-pressed', String(dark));
    b.textContent = dark ? '浅色' : '深色';
  };
  const applyMotion = (red) => {
    root.dataset.reduceMotion = String(red);
    const b = $('#motion-toggle');
    b.setAttribute('aria-pressed', String(red));
    b.textContent = red ? '标准动效' : '减少动效';
  };
  applyTheme(matchMedia('(prefers-color-scheme: dark)').matches);
  applyMotion(matchMedia('(prefers-reduced-motion: reduce)').matches);
  $('#theme-toggle').onclick = () => applyTheme(root.dataset.theme !== 'dark');
  $('#motion-toggle').onclick = () => applyMotion(root.dataset.reduceMotion !== 'true');

  /* ── 分段控制器滑块 ─────────────────────────────────── */
  function placeThumb(seg) {
    const thumb = $('.thumb', seg);
    const cur = $('[aria-selected="true"]', seg);
    if (!thumb || !cur) return;
    thumb.style.width = cur.offsetWidth + 'px';
    thumb.style.transform = 'translateX(' + cur.offsetLeft + 'px)';
  }
  function bindSeg(seg, onPick) {
    $$('button', seg).forEach((b) => {
      b.addEventListener('click', () => {
        $$('button', seg).forEach((x) => x.setAttribute('aria-selected', String(x === b)));
        placeThumb(seg);
        if (onPick) onPick(b);
      });
    });
    placeThumb(seg);
  }

  /* ── 令牌演示 ───────────────────────────────────────── */
  const COLORS = [
    ['--bg', '页面背景', '最外层页面'], ['--surface', '一级表面', '卡片、面板、输入区'],
    ['--surface-2', '二级表面', '标签、次级节点、分组'], ['--fill-tertiary', '三级填充', '分段控制器、悬停态'],
    ['--text', '主文字', '标题与正文'], ['--text-2', '次文字', '补充说明'],
    ['--border', '边框', '分隔与控件边界'], ['--hairline', '发丝线', '材质边界、细分隔'],
    ['--accent', '强调', '主要操作（石墨色）'], ['--focus', '焦点', '键盘焦点与输入定位'],
    ['--success', '成功', '已掌握、通过'], ['--warning', '警告', '需注意'],
    ['--danger', '错误', '失败、拦截'], ['--info', '信息', '提示、链接'],
  ];
  $('#color-tokens').innerHTML = COLORS.map(([v, n, u]) => `
    <div class="token">
      <div class="chip-demo" style="background:var(${v})"></div>
      <strong>${n}</strong><code>${v}</code><span class="use">${u}</span>
    </div>`).join('');

  $('#spacing-scale').innerHTML = [4, 8, 12, 16, 24, 32, 48, 64].map((n) =>
    `<div class="scale-item"><i style="width:${Math.max(4, n / 2)}px;height:${Math.max(4, n / 2)}px"></i>${n}</div>`).join('');

  const RADII = [['6', 'XS'], ['10', 'SM'], ['16', 'MD'], ['24', 'LG']];
  $('#radius-scale').innerHTML = RADII.map(([r, n]) =>
    `<div class="radius-item"><i style="border-radius:${r}px"></i>${n} · ${r}</div>`).join('');

  /* ── 对比度实测 ─────────────────────────────────────── */
  function lum(hex) {
    const c = hex.replace('#', '');
    const v = [0, 2, 4].map((i) => parseInt(c.slice(i, i + 2), 16) / 255)
      .map((x) => (x <= 0.03928 ? x / 12.92 : Math.pow((x + 0.055) / 1.055, 2.4)));
    return 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2];
  }
  function ratio(a, b) {
    const la = lum(a), lb = lum(b);
    return ((Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05));
  }
  const PAIRS = [
    ['#1D1D1F', '#F5F5F7', '正文 / 背景', 4.5],
    ['#636366', '#FFFFFF', '次文字 / 表面', 4.5],
    ['#8E8E93', '#FFFFFF', '三级文字 / 表面', 3],
    ['#1D1D1F', '#FFFFFF', '强调 / 表面', 4.5],
    ['#0A84FF', '#FFFFFF', '焦点 / 表面', 3],
    ['#248A3D', '#FFFFFF', '成功 / 表面', 3],
    ['#D70015', '#FFFFFF', '错误 / 表面', 3],
    ['#F5F5F7', '#0B0B0D', '深色正文 / 背景', 4.5],
    ['#AEAEB2', '#1C1C1E', '深色次文字 / 表面', 4.5],
    ['#64D2FF', '#1C1C1E', '深色焦点 / 表面', 3],
  ];
  $('#contrast-grid').innerHTML = PAIRS.map(([fg, bg, name, need]) => {
    const r = ratio(fg, bg);
    const pass = r >= need;
    return `<div class="contrast-item" style="background:${bg};color:${fg}">
      ${esc(name)}<small>${r.toFixed(2)}:1 · 需 ${need}:1 · ${pass ? '✓ 通过' : '✕ 未过'}</small>
    </div>`;
  }).join('');

  /* ── 云图演示 ───────────────────────────────────────── */
  const DEMO = {
    '函数': { en: 'Function', rel: [['参数', 'prerequisite'], ['返回值', 'prerequisite'], ['闭包', 'related'], ['作用域', 'prerequisite']] },
    '参数': { en: 'Parameter', rel: [['函数', 'related'], ['默认值', 'prerequisite'], ['可变参数', 'prerequisite']] },
    '返回值': { en: 'Return Value', rel: [['函数', 'related'], ['多返回值', 'prerequisite']] },
    '闭包': { en: 'Closure', rel: [['作用域', 'prerequisite'], ['函数', 'related'], ['装饰器', 'appliedIn']] },
    '作用域': { en: 'Scope', rel: [['全局变量', 'prerequisite'], ['函数', 'related'], ['闭包', 'related']] },
    '默认值': { en: 'Default Value', rel: [['参数', 'related']] },
    '可变参数': { en: 'Variadic', rel: [['参数', 'related'], ['解包', 'prerequisite']] },
    '多返回值': { en: 'Multiple Returns', rel: [['返回值', 'related'], ['元组', 'prerequisite']] },
    '装饰器': { en: 'Decorator', rel: [['闭包', 'prerequisite'], ['函数', 'related']] },
    '全局变量': { en: 'Global Variable', rel: [['作用域', 'related']] },
    '解包': { en: 'Unpacking', rel: [['可变参数', 'related']] },
    '元组': { en: 'Tuple', rel: [['多返回值', 'related']] },
  };
  const REL_LABEL = { prerequisite: '前置', related: '相关', appliedIn: '应用', confusedWith: '对比' };
  const demo = { focus: '函数', depth: 2, nodes: [] };

  function demoLayout() {
    const center = demo.focus;
    const ring1All = DEMO[center].rel.slice().sort((a, b) => a[1].localeCompare(b[1]) || a[0].localeCompare(b[0]));
    const ring1 = ring1All.slice(0, 6);
    const ids = new Set([center, ...ring1.map((r) => r[0])]);
    const ring2 = [];
    if (demo.depth >= 2) {
      ring1.forEach((r) => {
        (DEMO[r[0]].rel || []).forEach((n) => {
          if (ids.has(n[0])) return;
          ids.add(n[0]);
          ring2.push({ name: n[0], rel: n[1], from: r[0] });
        });
      });
    }
    const nodes = [{ id: center, kind: 'center', ring: 0, slot: 0, slots: 1 }];
    ring1.forEach((r, i) => nodes.push({ id: r[0], kind: 'r1', ring: 1, rel: r[1], slot: i, slots: ring1.length }));
    ring2.slice(0, 12).forEach((r, i) => nodes.push({ id: r.name, kind: 'r2', ring: 2, rel: r.rel, from: r.from, slot: i, slots: Math.min(ring2.length, 12) }));
    return nodes;
  }

  function boundary(n, tx, ty) {
    const dx = tx - n.tx, dy = ty - n.ty;
    const len = Math.hypot(dx, dy) || 1;
    const ux = dx / len, uy = dy / len;
    const t = Math.min((n.w / 2) / Math.max(Math.abs(ux), 1e-6), (n.h / 2) / Math.max(Math.abs(uy), 1e-6));
    return { x: n.tx + ux * t, y: n.ty + uy * t, ux, uy };
  }

  function demoRender(animate = true) {
    const stage = $('#demo-stage');
    const box = $('#demo-nodes');
    const svg = $('#demo-edges');
    const W = stage.clientWidth || 900, H = stage.clientHeight || 460;
    const cx = W / 2, cy = H / 2;
    const nodes = demoLayout();
    demo.nodes = nodes;

    box.innerHTML = '';
    nodes.forEach((n) => {
      const el = document.createElement('button');
      el.type = 'button';
      el.className = 'dnode ' + n.kind;
      el.dataset.id = n.id;
      el.setAttribute('aria-label', `${n.id}，${n.kind === 'center' ? '当前节点' : REL_LABEL[n.rel] || '关联'}节点`);
      el.innerHTML = (n.kind === 'r1' ? `<span class="rel">${REL_LABEL[n.rel]}</span>` : '') + `<span>${esc(n.id)}</span>`;
      if (animate && !reduced()) el.classList.add('enter');
      box.appendChild(el);
      n.el = el; n.w = el.offsetWidth || 100; n.h = el.offsetHeight || 52;
    });

    const groups = { 1: nodes.filter((n) => n.ring === 1), 2: nodes.filter((n) => n.ring === 2) };
    const maxW = { 1: Math.max(0, ...groups[1].map((n) => n.w)), 2: Math.max(0, ...groups[2].map((n) => n.w)) };
    const maxH = { 1: Math.max(0, ...groups[1].map((n) => n.h)), 2: Math.max(0, ...groups[2].map((n) => n.h)) };
    const fX = { 1: 0.60, 2: 1.0 }, fY = { 1: 0.62, 2: 1.0 };
    const pad = 20;
    nodes.forEach((n) => {
      if (n.ring === 0) { n.tx = cx; n.ty = cy; return; }
      const rx = Math.max(48, (W / 2 - pad - maxW[n.ring] / 2) * fX[n.ring]);
      const ry = Math.max(40, (H / 2 - pad - maxH[n.ring] / 2) * fY[n.ring]);
      const ang = -90 + (360 * (n.slot + (n.ring === 2 ? 0.5 : 0))) / Math.max(n.slots, 1);
      const a = (ang * Math.PI) / 180;
      n.tx = cx + rx * Math.cos(a); n.ty = cy + ry * Math.sin(a);
    });
    for (let pass = 0; pass < 60; pass++) {
      let moved = false;
      for (let i = 0; i < nodes.length; i++) for (let j = i + 1; j < nodes.length; j++) {
        const a = nodes[i], b = nodes[j];
        const dx = b.tx - a.tx, dy = b.ty - a.ty;
        const ox = (a.w + b.w) / 2 + 12 - Math.abs(dx), oy = (a.h + b.h) / 2 + 10 - Math.abs(dy);
        if (ox <= 0 || oy <= 0) continue;
        moved = true;
        const af = a.ring === 0, bf = b.ring === 0;
        if (af && bf) continue;
        const wa = af ? 0 : bf ? 1 : 0.5, wb = bf ? 0 : af ? 1 : 0.5;
        if (ox < oy) { const s = dx >= 0 ? 1 : -1; a.tx -= s * ox * wa; b.tx += s * ox * wb; }
        else { const s = dy >= 0 ? 1 : -1; a.ty -= s * oy * wa; b.ty += s * oy * wb; }
      }
      nodes.forEach((n) => {
        if (n.ring === 0) return;
        n.tx = clamp(n.tx, pad + n.w / 2, W - pad - n.w / 2);
        n.ty = clamp(n.ty, pad + n.h / 2, H - pad - n.h / 2);
      });
      if (!moved) break;
    }

    const pos = Object.fromEntries(nodes.map((n) => [n.id, n]));
    let html = '';
    nodes.forEach((n) => {
      if (n.ring === 0) return;
      const from = n.from ? pos[n.from] : pos[demo.focus];
      if (!from) return;
      const s = boundary(from, n.tx, n.ty), e = boundary(n, from.tx, from.ty);
      const sx = s.x + s.ux * 3, sy = s.y + s.uy * 3, ex = e.x + e.ux * 4, ey = e.y + e.uy * 4;
      const cls = [n.from ? 'ext' : '', n.from ? '' : 'on'].filter(Boolean).join(' ');
      if (n.rel === 'confusedWith') {
        const ox = -s.uy * 2.2, oy = s.ux * 2.2;
        html += `<path class="${cls}" d="M${(sx + ox).toFixed(1)} ${(sy + oy).toFixed(1)} L${(ex + ox).toFixed(1)} ${(ey + oy).toFixed(1)}"/>`;
        html += `<path class="${cls}" d="M${(sx - ox).toFixed(1)} ${(sy - oy).toFixed(1)} L${(ex - ox).toFixed(1)} ${(ey - oy).toFixed(1)}"/>`;
      } else html += `<path class="${cls}" d="M${sx.toFixed(1)} ${sy.toFixed(1)} L${ex.toFixed(1)} ${ey.toFixed(1)}"/>`;
      if (n.rel === 'prerequisite' && !n.from) {
        const k = 5.5;
        html += `<path class="marker on" d="M${sx.toFixed(1)} ${sy.toFixed(1)} L${(sx + s.ux * k - s.uy * k * 0.7).toFixed(1)} ${(sy + s.uy * k + s.ux * k * 0.7).toFixed(1)} L${(sx + s.ux * k + s.uy * k * 0.7).toFixed(1)} ${(sy + s.uy * k - s.ux * k * 0.7).toFixed(1)} Z"/>`;
      }
      if (n.rel === 'appliedIn') {
        const mx = (sx + ex) / 2, my = (sy + ey) / 2;
        html += `<path class="marker" d="M${mx} ${my - 4.5} L${mx + 4.5} ${my} L${mx} ${my + 4.5} L${mx - 4.5} ${my} Z"/>`;
      }
    });
    svg.setAttribute('width', W); svg.setAttribute('height', H); svg.innerHTML = html;

    nodes.forEach((n, i) => {
      const x = n.tx - n.w / 2, y = n.ty - n.h / 2;
      n.el.style.transform = `translate(${x.toFixed(1)}px, ${y.toFixed(1)}px)`;
      if (animate && !reduced() && n.ring !== 0) {
        const from = n.from ? pos[n.from] : pos[demo.focus];
        const ox = (from.tx - n.tx) * 0.42, oy = (from.ty - n.ty) * 0.42;
        n.el.style.transform = `translate(${(x + ox).toFixed(1)}px, ${(y + oy).toFixed(1)}px) scale(0.85)`;
        requestAnimationFrame(() => setTimeout(() => {
          n.el.classList.remove('enter');
          n.el.style.transform = `translate(${x.toFixed(1)}px, ${y.toFixed(1)}px) scale(1)`;
        }, Math.min(i * 40, 160)));
      } else n.el.classList.remove('enter');
    });

    $('#demo-focus').textContent = demo.focus;
    $('#demo-sub').textContent = `当前节点 · 直接关系 ${DEMO[demo.focus].rel.length} · 已展示 ${nodes.length - 1}`;
  }

  $('#demo-nodes').addEventListener('click', (e) => {
    const el = e.target.closest('.dnode');
    if (!el) return;
    if (el.classList.contains('center')) return;
    if (!DEMO[el.dataset.id]) return;
    demo.focus = el.dataset.id;
    demoRender();
  });
  $('#demo-stage').addEventListener('keydown', (event) => {
    const order = demo.nodes.filter((n) => n.ring !== 0);
    const idx = order.findIndex((n) => n.id === demo.focus);
    if (event.key === 'ArrowRight' || event.key === 'ArrowDown') { event.preventDefault(); demo.focus = order[(idx + 1) % order.length].id; demoRender(); }
    else if (event.key === 'ArrowLeft' || event.key === 'ArrowUp') { event.preventDefault(); demo.focus = order[(idx - 1 + order.length) % order.length].id; demoRender(); }
    else if (event.key === 'Enter' || event.key === ' ') { event.preventDefault(); demo.depth = demo.depth === 1 ? 2 : 1; syncDepth(); demoRender(); }
    else if (event.key === 'Escape') { if (demo.depth === 2) { demo.depth = 1; syncDepth(); demoRender(); } }
  });
  $('#demo-reset').onclick = () => { demo.focus = '函数'; demoRender(); };
  function syncDepth() {
    $$('#demo-depth button').forEach((b) => b.setAttribute('aria-selected', String(Number(b.dataset.d) === demo.depth)));
    placeThumb($('#demo-depth'));
  }
  bindSeg($('#demo-depth'), (b) => { demo.depth = Number(b.dataset.d); demoRender(); });
  bindSeg($('#demo-seg'));

  /* ── 弹簧演示 ───────────────────────────────────────── */
  $('#play-springs').onclick = () => {
    $$('.spring-card').forEach((c, i) => {
      c.classList.remove('play');
      void c.offsetWidth;
      setTimeout(() => c.classList.add('play'), i * 90);
    });
  };

  /* ── 滚动揭示 ───────────────────────────────────────── */
  const io = new IntersectionObserver((entries) => {
    entries.forEach((en) => { if (en.isIntersecting) { en.target.classList.add('in'); io.unobserve(en.target); } });
  }, { threshold: 0.08 });
  $$('.reveal').forEach((el) => io.observe(el));

  addEventListener('scroll', () => { $('#nav').dataset.scrolled = String(scrollY > 8); }, { passive: true });
  let rz;
  addEventListener('resize', () => { clearTimeout(rz); rz = setTimeout(() => { demoRender(false); $$('.seg').forEach(placeThumb); }, 140); });

  syncDepth();
  demoRender(false);
  $$('.seg').forEach(placeThumb);
})();
