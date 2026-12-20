/* ============================================================
   玄猫格致 InkWeave · 应用逻辑 v2
   模块：core → data → cloud → inspector → dict → term → ide →
         palette → nav → boot
   ============================================================ */
(function () {
  'use strict';

  /* ───────────── core ───────────── */
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
  const root = document.documentElement;
  const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const reduced = () => root.dataset.reduceMotion === 'true' || matchMedia('(prefers-reduced-motion: reduce)').matches;

  const store = {
    get(k, d) { try { const v = localStorage.getItem('inkweave.' + k); return v === null ? d : JSON.parse(v); } catch { return d; } },
    set(k, v) { try { localStorage.setItem('inkweave.' + k, JSON.stringify(v)); } catch { /* 隐私模式忽略 */ } },
  };

  function toast(msg, icon = 'check') {
    const box = $('#toasts');
    const el = document.createElement('div');
    el.className = 'toast';
    const ic = icon === 'check'
      ? '<svg class="ic" width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M20 6L9 17l-5-5"/></svg>'
      : '<svg class="ic" width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16.5v.5"/></svg>';
    el.innerHTML = ic + '<span>' + esc(msg) + '</span>';
    box.appendChild(el);
    setTimeout(() => { el.classList.add('out'); setTimeout(() => el.remove(), 220); }, 2200);
  }

  /* 弹簧滑块定位（segmented control / tabbar 共用） */
  function placeThumb(seg) {
    const thumb = $('.thumb', seg);
    const cur = $('[aria-selected="true"], [aria-current="page"]', seg);
    if (!thumb || !cur) return;
    thumb.style.width = cur.offsetWidth + 'px';
    thumb.style.transform = 'translateX(' + (cur.offsetLeft - (seg.firstElementChild === thumb ? 0 : 0)) + 'px)';
  }
  function syncThumbs() { $$('.seg, .tabbar-inner').forEach(placeThumb); }

  /* ───────────── data ───────────── */
  const SNAP = window.__INKWEAVE_SNAPSHOT__ || { catalog: { packs: [], totals: {} }, packs: {}, curated: [] };
  const state = {
    view: 'learn',
    packId: store.get('packId', 'core.seed'),
    topicId: store.get('topicId', ''),
    depth: store.get('depth', 2),
    inspTab: 'overview',
    done: store.get('done', {}),
    pack: null,
    byId: {},
    terms: [],
    examples: [],
    zoom: 1,
    panX: 0,
    panY: 0,
    focusedNode: null,
  };

  const REL_LABEL = { prerequisite: '前置', related: '相关', appliedIn: '应用', confusedWith: '对比' };
  const REL_ORDER = { prerequisite: 0, related: 1, appliedIn: 2, confusedWith: 3 };
  const LV_LABEL = { beginner: '入门', intermediate: '进阶', advanced: '高阶' };

  function packBase(id) { return id === 'core.seed' ? '../content/seed/core.seed' : '../content/packs/' + id; }

  async function loadPack(id) {
    if (SNAP.packs[id]) return SNAP.packs[id];
    // 未内嵌的知识包：尝试从本地预览服务加载
    const base = packBase(id);
    const [topics, edges, examples, terms, paths] = await Promise.all([
      fetch(base + '/content/topics.json').then((r) => r.json()),
      fetch(base + '/content/edges.json').then((r) => r.json()),
      fetch(base + '/content/examples.json').then((r) => r.json()),
      fetch(base + '/content/terms.json').then((r) => r.json()),
      fetch(base + '/content/paths.json').then((r) => r.json()).catch(() => []),
    ]);
    return {
      packId: id,
      version: '',
      topics: topics.map((t) => ({
        id: t.id, domain: t.domain, difficulty: t.difficulty,
        title: { 'zh-CN': t.title['zh-CN'], en: t.title.en || '' },
        summary: { 'zh-CN': t.summary['zh-CN'], en: t.summary.en || '' },
        objectives: (t.objectives || []).map((o) => o['zh-CN']),
        termIds: t.termIds || [], exampleIds: t.exampleIds || [], exerciseIds: t.exerciseIds || [],
        estimatedMinutes: t.estimatedMinutes || 10,
      })),
      edges, examples, paths,
      terms: terms.map((t) => ({
        id: t.id, termType: t.termType, displayName: t.displayName,
        aliases: (t.aliases || []).map((a) => a.text),
        definition: { 'zh-CN': (t.localizedDefinitions || {})['zh-CN'] || '', en: (t.localizedDefinitions || {}).en || '' },
        topicIds: t.topicIds || [],
      })),
      feed: {},
    };
  }

  function setPack(id) {
    const p = SNAP.packs[id];
    state.packId = id;
    state.pack = p;
    state.byId = Object.fromEntries(p.topics.map((t) => [t.id, t]));
    state.terms = p.terms;
    state.examples = p.examples;
    if (!state.byId[state.topicId]) state.topicId = p.topics[0].id;
    store.set('packId', id);
  }

  function topicDone(id) { return !!state.done[id]; }
  function packProgress() {
    const total = state.pack.topics.length;
    const done = state.pack.topics.filter((t) => state.done[t.id]).length;
    return { total, done, pct: total ? Math.round((done / total) * 100) : 0 };
  }
  function toggleDone(id) {
    if (state.done[id]) delete state.done[id]; else state.done[id] = Date.now();
    store.set('done', state.done);
    const t = state.byId[id];
    toast(state.done[id] ? `已掌握「${t.title['zh-CN']}」` : `已取消「${t.title['zh-CN']}」`);
    renderAll();
  }

  /* ───────────── 语法高亮 ───────────── */
  const KW = {
    python: 'def class return if elif else for while in not and or import from as pass break continue lambda yield with try except finally raise None True False global nonlocal assert del async await print len range sorted enumerate',
    javascript: 'const let var function return if else for while do break continue new this class extends super import export from default async await try catch finally throw typeof instanceof in of null undefined true false',
    typescript: 'const let var function return if else for while do break continue new this class extends implements interface type enum import export from default async await try catch finally throw typeof instanceof in of null undefined true false readonly public private protected',
    kotlin: 'fun val var class object interface return if else when for while do break continue data sealed enum import package as is in null true false val suspend override open abstract companion',
    rust: 'fn let mut const struct enum impl trait use mod pub return if else match for while loop break continue self Self crate super where as in ref move async await dyn unsafe',
    bash: 'if then else elif fi for while do done case esac function return export local echo cd ls cat clear help pwd',
    sql: 'select from where insert into values update set delete create table drop index join left right inner on group by order having limit distinct as and or not null primary key foreign references',
  };
  const TYP = {
    python: 'str int float bool list dict set tuple bytes object type',
    typescript: 'string number boolean void any unknown never Promise Record Array',
    kotlin: 'String Int Double Boolean List Map Set Unit Any',
    rust: 'String Vec Option Result i32 u32 usize bool f64',
  };

  function highlight(code, lang) {
    const kws = new Set((KW[lang] || KW.python).split(' '));
    const typs = new Set((TYP[lang] || '').split(' ').filter(Boolean));
    const isHash = lang === 'python' || lang === 'bash' || lang === 'yaml' || lang === 'dockerfile';
    const out = [];
    let i = 0;
    const push = (cls, txt) => out.push(cls ? '<span class="' + cls + '">' + esc(txt) + '</span>' : esc(txt));
    while (i < code.length) {
      const c = code[i];
      // 注释
      if (isHash && c === '#') { const j = code.indexOf('\n', i); const e = j === -1 ? code.length : j; push('tok-com', code.slice(i, e)); i = e; continue; }
      if ((lang === 'javascript' || lang === 'typescript' || lang === 'rust' || lang === 'kotlin' || lang === 'sql') && c === '/' && code[i + 1] === '/') {
        const j = code.indexOf('\n', i); const e = j === -1 ? code.length : j; push('tok-com', code.slice(i, e)); i = e; continue;
      }
      // 字符串
      if (c === '"' || c === "'" || c === '`') {
        let j = i + 1;
        while (j < code.length && code[j] !== c) { if (code[j] === '\\') j++; j++; }
        push('tok-str', code.slice(i, Math.min(j + 1, code.length))); i = j + 1; continue;
      }
      // 数字
      if (/[0-9]/.test(c) && !/[A-Za-z_]/.test(code[i - 1] || '')) {
        let j = i; while (j < code.length && /[0-9._xXa-fA-F]/.test(code[j])) j++;
        push('tok-num', code.slice(i, j)); i = j; continue;
      }
      // 标识符
      if (/[A-Za-z_@$]/.test(c)) {
        let j = i; while (j < code.length && /[A-Za-z0-9_$]/.test(code[j])) j++;
        const w = code.slice(i, j);
        const next = code[j];
        if (kws.has(w)) push('tok-kw', w);
        else if (typs.has(w)) push('tok-typ', w);
        else if (next === '(') push('tok-fn', w);
        else if (w.startsWith('@')) push('tok-dec', w);
        else push('', w);
        i = j; continue;
      }
      if ('=+-*/<>!&|%:;,.()[]{}'.includes(c)) { push('tok-op', c); i++; continue; }
      push('', c); i++;
    }
    return out.join('');
  }

  /* ───────────── cloud ───────────── */
  const cloud = { nodes: [], edges: [] };

  function neighborsOf(id) {
    const seen = new Map();
    state.pack.edges.forEach((e) => {
      let other = null;
      if (e.source === id) other = e.target; else if (e.target === id) other = e.source; else return;
      if (!state.byId[other]) return;
      const prev = seen.get(other);
      if (!prev || REL_ORDER[e.type] < REL_ORDER[prev]) seen.set(other, e.type);
    });
    return [...seen.entries()]
      .map(([nid, type]) => ({ node: state.byId[nid], type }))
      .sort((a, b) => REL_ORDER[a.type] - REL_ORDER[b.type] || a.node.id.localeCompare(b.node.id));
  }

  /* 稳定布局：-90° 起点、角度均分；同层按「关系优先级 → 稳定 ID」排序 */
  function layout(centerId, depth) {
    const center = state.byId[centerId];
    const ring1All = neighborsOf(centerId);
    const ring1 = ring1All.slice(0, 6);
    const ring1Rest = ring1All.length - ring1.length;
    const ring1Ids = new Set(ring1.map((r) => r.node.id));

    const ring2All = [];
    const seen2 = new Set([centerId, ...ring1Ids]);
    if (depth >= 2) {
      ring1.forEach((r) => {
        neighborsOf(r.node.id).forEach((n) => {
          if (seen2.has(n.node.id)) return;
          seen2.add(n.node.id);
          ring2All.push({ node: n.node, type: n.type, from: r.node.id });
        });
      });
    }
    const ring2 = ring2All.slice(0, 12);
    const ring2Rest = ring2All.length - ring2.length;

    const nodes = [{ id: center.id, kind: 'center', topic: center, ring: 0 }];
    const s1 = ring1.length + (ring1Rest > 0 ? 1 : 0);
    const s2 = ring2.length + (ring2Rest > 0 ? 1 : 0);
    ring1.forEach((r, i) => nodes.push({ id: r.node.id, kind: 'ring1', topic: r.node, rel: r.type, ring: 1, slot: i, slots: s1 }));
    ring2.forEach((r, i) => nodes.push({ id: r.node.id, kind: 'ring2', topic: r.node, rel: r.type, from: r.from, ring: 2, slot: i, slots: s2 }));
    if (ring1Rest > 0) nodes.push({ id: '__agg1', kind: 'agg', label: '+' + ring1Rest, ring: 1, slot: ring1.length, slots: s1, count: ring1Rest });
    if (ring2Rest > 0) nodes.push({ id: '__agg2', kind: 'agg', label: '+' + ring2Rest, ring: 2, slot: ring2.length, slots: s2, count: ring2Rest });
    return nodes;
  }

  /* 椭圆布局 + 碰撞松弛 + 边界收敛。
     同一数据与选中态重复进入时结果一致（固定迭代次数、稳定顺序、无随机量）。 */
  function place(nodes, W, H) {
    const pad = 20;
    const cx = W / 2, cy = H / 2;
    const groups = { 1: nodes.filter((n) => n.ring === 1), 2: nodes.filter((n) => n.ring === 2) };
    const maxW = { 1: Math.max(0, ...groups[1].map((n) => n.w)), 2: Math.max(0, ...groups[2].map((n) => n.w)) };
    const maxH = { 1: Math.max(0, ...groups[1].map((n) => n.h)), 2: Math.max(0, ...groups[2].map((n) => n.h)) };
    const fX = { 1: 0.60, 2: 1.0 }, fY = { 1: 0.62, 2: 1.0 };

    nodes.forEach((n) => {
      if (n.ring === 0) { n.tx = cx; n.ty = cy; return; }
      const rx = Math.max(48, (W / 2 - pad - maxW[n.ring] / 2) * fX[n.ring]);
      const ry = Math.max(40, (H / 2 - pad - maxH[n.ring] / 2) * fY[n.ring]);
      // 第二环错开半步，避免与第一环节点同角度堆叠
      const ang = -90 + (360 * (n.slot + (n.ring === 2 ? 0.5 : 0))) / Math.max(n.slots, 1);
      const a = (ang * Math.PI) / 180;
      n.tx = cx + rx * Math.cos(a);
      n.ty = cy + ry * Math.sin(a);
    });

    // 碰撞松弛：沿最小穿透轴分离，中心节点固定
    const GAP_X = 12, GAP_Y = 10;
    for (let pass = 0; pass < 60; pass++) {
      let moved = false;
      for (let i = 0; i < nodes.length; i++) {
        for (let j = i + 1; j < nodes.length; j++) {
          const a = nodes[i], b = nodes[j];
          const dx = b.tx - a.tx, dy = b.ty - a.ty;
          const ox = (a.w + b.w) / 2 + GAP_X - Math.abs(dx);
          const oy = (a.h + b.h) / 2 + GAP_Y - Math.abs(dy);
          if (ox <= 0 || oy <= 0) continue;
          moved = true;
          const aFixed = a.ring === 0, bFixed = b.ring === 0;
          if (aFixed && bFixed) continue;
          const wa = aFixed ? 0 : bFixed ? 1 : 0.5;
          const wb = bFixed ? 0 : aFixed ? 1 : 0.5;
          if (ox < oy) {
            const s = dx >= 0 ? 1 : -1;
            a.tx -= s * ox * wa; b.tx += s * ox * wb;
          } else {
            const s = dy >= 0 ? 1 : -1;
            a.ty -= s * oy * wa; b.ty += s * oy * wb;
          }
        }
      }
      // 边界收敛：节点完整留在舞台内
      nodes.forEach((n) => {
        if (n.ring === 0) return;
        n.tx = clamp(n.tx, pad + n.w / 2, W - pad - n.w / 2);
        n.ty = clamp(n.ty, pad + n.h / 2, H - pad - n.h / 2);
      });
      if (!moved) break;
    }
  }

  /* 矩形边界上的连线端点：让关系边停在胶囊外缘，不穿入文字 */
  function boundary(n, towardX, towardY) {
    const dx = towardX - n.tx, dy = towardY - n.ty;
    const len = Math.hypot(dx, dy) || 1;
    const ux = dx / len, uy = dy / len;
    const t = Math.min((n.w / 2) / Math.max(Math.abs(ux), 1e-6), (n.h / 2) / Math.max(Math.abs(uy), 1e-6));
    return { x: n.tx + ux * t, y: n.ty + uy * t, ux, uy };
  }

  function renderCloud(animate = true) {
    const stage = $('#cloud-stage');
    const edgesSvg = $('#cloud-edges');
    const nodesBox = $('#cloud-nodes');
    const W = stage.clientWidth || 800;
    const H = stage.clientHeight || 460;

    const nodes = layout(state.topicId, state.depth);
    cloud.nodes = nodes;

    // 先插入 DOM 再量尺寸
    nodesBox.innerHTML = '';
    nodes.forEach((n) => {
      const el = document.createElement('button');
      el.type = 'button';
      el.className = 'node ' + n.kind + (n.kind !== 'center' && topicDone(n.id) ? ' done' : '');
      el.dataset.id = n.id;
      el.dataset.ring = n.ring;
      el.setAttribute('aria-label', n.kind === 'agg'
        ? `聚合节点，还有 ${n.count} 个关系未展开`
        : `${n.topic.title['zh-CN']}，${n.kind === 'center' ? '当前节点' : REL_LABEL[n.rel] || '关联'}节点`);
      if (n.kind === 'agg') {
        el.innerHTML = '<span class="num">' + esc(n.label) + '</span>';
      } else {
        el.innerHTML = (n.kind === 'center' ? '' : '<span class="state-dot"></span>')
          + '<span>' + esc(n.topic.title['zh-CN']) + '</span>'
          + (n.kind === 'ring1' ? '<span class="rel">' + esc(REL_LABEL[n.rel] || '') + '</span>' : '');
      }
      if (animate && !reduced()) el.classList.add('enter');
      nodesBox.appendChild(el);
      n.el = el;
      n.w = el.offsetWidth || 100;
      n.h = el.offsetHeight || 52;
    });

    place(nodes, W, H);

    // 关系边
    const pos = Object.fromEntries(nodes.map((n) => [n.id, n]));
    const pathSet = new Set([state.topicId]);
    let edgesHtml = '';
    const mk = (n) => n.ring === 0 ? 'on-path' : '';
    const dim = (n) => (state.focusedNode && state.focusedNode !== n.id && n.id !== state.topicId ? 'dim' : '');
    nodes.forEach((n) => {
      if (n.kind === 'center' || n.kind === 'agg') return;
      const from = n.from ? pos[n.from] : pos[state.topicId];
      if (!from) return;
      // 关系边停在两端胶囊外缘，不穿入文字
      const s = boundary(from, n.tx, n.ty);
      const e = boundary(n, from.tx, from.ty);
      const sx = s.x + s.ux * 3, sy = s.y + s.uy * 3;
      const ex = e.x + e.ux * 4, ey = e.y + e.uy * 4;
      const ux = s.ux, uy = s.uy;
      const cls = [n.from ? 'ext' : '', mk(n), dim(n)].filter(Boolean).join(' ');
      const mid = `M${sx.toFixed(1)} ${sy.toFixed(1)} L${ex.toFixed(1)} ${ey.toFixed(1)}`;
      if (n.rel === 'confusedWith') {
        const ox = -uy * 2.2, oy = ux * 2.2;
        edgesHtml += `<path class="${cls}" d="M${(sx + ox).toFixed(1)} ${(sy + oy).toFixed(1)} L${(ex + ox).toFixed(1)} ${(ey + oy).toFixed(1)}"/>`;
        edgesHtml += `<path class="${cls}" d="M${(sx - ox).toFixed(1)} ${(sy - oy).toFixed(1)} L${(ex - ox).toFixed(1)} ${(ey - oy).toFixed(1)}"/>`;
      } else {
        edgesHtml += `<path class="${cls}" d="${mid}"/>`;
      }
      if (n.rel === 'prerequisite' && !n.from) {
        // 箭头落在当前节点一侧，指向当前节点
        const ax = sx, ay = sy;
        const k = 5.5;
        edgesHtml += `<path class="marker ${mk(n)} ${dim(n)}" d="M${ax.toFixed(1)} ${ay.toFixed(1)} L${(ax + ux * k - uy * k * 0.7).toFixed(1)} ${(ay + uy * k + ux * k * 0.7).toFixed(1)} L${(ax + ux * k + uy * k * 0.7).toFixed(1)} ${(ay + uy * k - ux * k * 0.7).toFixed(1)} Z"/>`;
      }
      if (n.rel === 'appliedIn') {
        const mx = (sx + ex) / 2, my = (sy + ey) / 2;
        edgesHtml += `<path class="marker ${mk(n)} ${dim(n)}" d="M${mx} ${my - 4.5} L${mx + 4.5} ${my} L${mx} ${my + 4.5} L${mx - 4.5} ${my} Z"/>`;
      }
    });
    edgesSvg.setAttribute('width', W);
    edgesSvg.setAttribute('height', H);
    edgesSvg.innerHTML = edgesHtml;

    // 应用变换：中心节点立即到位，其余从父节点方向弹簧进入
    nodes.forEach((n, i) => {
      const x = n.tx - n.w / 2, y = n.ty - n.h / 2;
      n.el.style.transform = `translate(${x.toFixed(1)}px, ${y.toFixed(1)}px)`;
      if (animate && !reduced() && n.kind !== 'center') {
        const from = n.from ? pos[n.from] : pos[state.topicId];
        const ox = from ? (from.tx - n.tx) * 0.42 : 0, oy = from ? (from.ty - n.ty) * 0.42 : 0;
        const delay = Math.min(i * 40, 160);
        n.el.style.transform = `translate(${(x + ox).toFixed(1)}px, ${(y + oy).toFixed(1)}px) scale(0.85)`;
        requestAnimationFrame(() => {
          setTimeout(() => {
            n.el.classList.remove('enter');
            n.el.style.transform = `translate(${x.toFixed(1)}px, ${y.toFixed(1)}px) scale(1)`;
          }, delay);
        });
      } else {
        n.el.classList.remove('enter');
      }
    });

    applyCamera();
    const center = state.byId[state.topicId];
    $('#cloud-focus-name').textContent = center.title['zh-CN'];
    const rels = neighborsOf(state.topicId);
    $('#cloud-focus-rel').textContent = `直接关系 ${rels.length} · 已展示 ${nodes.filter((n) => n.kind === 'ring1' || n.kind === 'ring2').length}`;
    const prog = packProgress();
    $('#cloud-stats').textContent = `${prog.done} / ${prog.total} 已掌握 · ${state.pack.edges.length} 条关系`;
  }

  function applyCamera() {
    const world = $('#cloud-world');
    world.style.transform = `translate(${state.panX.toFixed(1)}px, ${state.panY.toFixed(1)}px) scale(${state.zoom.toFixed(3)})`;
    $('#zoom-label').textContent = Math.round(state.zoom * 100) + '%';
  }

  function focusNode(id, keepCamera) {
    if (id === '__agg1' || id === '__agg2') {
      state.depth = 2;
      syncDepthSeg();
      renderCloud();
      toast('已展开全部关系');
      return;
    }
    if (!state.byId[id]) return;
    state.topicId = id;
    store.set('topicId', id);
    if (!keepCamera) { state.zoom = 1; state.panX = 0; state.panY = 0; }
    renderAll();
  }

  function syncDepthSeg() {
    const seg = $('#cloud-depth');
    $$('button', seg).forEach((b) => b.setAttribute('aria-selected', String(Number(b.dataset.depth) === state.depth)));
    placeThumb(seg);
  }

  /* 相机：滚轮缩放、拖拽平移、键盘导航 */
  function bindCloud() {
    const stage = $('#cloud-stage');
    let dragging = false, sx = 0, sy = 0, ox = 0, oy = 0, moved = false, downNode = null;

    stage.addEventListener('pointerdown', (e) => {
      if (e.target.closest('.cloud-zoom')) return;
      dragging = true; moved = false;
      downNode = e.target.closest('.node');
      sx = e.clientX; sy = e.clientY; ox = state.panX; oy = state.panY;
    });
    stage.addEventListener('pointermove', (e) => {
      if (!dragging) return;
      const dx = e.clientX - sx, dy = e.clientY - sy;
      if (!moved && (Math.abs(dx) > 3 || Math.abs(dy) > 3)) {
        moved = true;
        stage.classList.add('dragging');
        // 确认是拖拽后再捕获指针，避免点击事件被重定向到舞台
        try { stage.setPointerCapture(e.pointerId); } catch { /* 合成事件无捕获 */ }
      }
      if (!moved) return;
      state.panX = ox + dx; state.panY = oy + dy;
      applyCamera();
    });
    const end = () => { dragging = false; stage.classList.remove('dragging'); };
    stage.addEventListener('pointerup', end);
    stage.addEventListener('pointercancel', end);

    stage.addEventListener('wheel', (e) => {
      e.preventDefault();
      const rect = stage.getBoundingClientRect();
      const mx = e.clientX - rect.left, my = e.clientY - rect.top;
      const old = state.zoom;
      const next = clamp(old * (e.deltaY < 0 ? 1.08 : 0.926), 0.65, 2.5);
      // 以指针为中心缩放
      state.panX = mx - ((mx - state.panX) / old) * next;
      state.panY = my - ((my - state.panY) / old) * next;
      state.zoom = next;
      applyCamera();
    }, { passive: false });

    stage.addEventListener('click', (e) => {
      if (moved) return;
      const el = e.target.closest('.node') || downNode;
      if (!el || !el.isConnected) return;
      if (el.classList.contains('center')) {
        // 再次点击中心：进入完整学习页（切到示例标签）
        setInspTab('code');
        toast('已打开节点示例');
        return;
      }
      focusNode(el.dataset.id);
    });

    stage.addEventListener('pointerover', (e) => {
      const el = e.target.closest('.node');
      state.focusedNode = el ? el.dataset.id : null;
      $$('.node', stage).forEach((n) => n.classList.toggle('dim', !!state.focusedNode && n.dataset.id !== state.focusedNode && !n.classList.contains('center')));
      $$('path', $('#cloud-edges')).forEach((p) => { /* 边淡化由 class 控制，保持稳定 */ });
    });
    stage.addEventListener('pointerleave', () => {
      state.focusedNode = null;
      $$('.node', stage).forEach((n) => n.classList.remove('dim'));
    });

    stage.addEventListener('keydown', (e) => {
      const order = cloud.nodes.filter((n) => n.kind !== 'agg');
      const idx = order.findIndex((n) => n.id === state.topicId);
      if (e.key === 'ArrowRight' || e.key === 'ArrowDown') {
        e.preventDefault();
        focusNode(order[(idx + 1) % order.length].id);
      } else if (e.key === 'ArrowLeft' || e.key === 'ArrowUp') {
        e.preventDefault();
        focusNode(order[(idx - 1 + order.length) % order.length].id);
      } else if (e.key === 'Escape') {
        if (state.depth === 2) { state.depth = 1; syncDepthSeg(); renderCloud(); }
      } else if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        setInspTab('code');
      }
    });

    const zoomBy = (f) => {
      const rect = stage.getBoundingClientRect();
      const mx = rect.width / 2, my = rect.height / 2;
      const old = state.zoom, next = clamp(old * f, 0.65, 2.5);
      state.panX = mx - ((mx - state.panX) / old) * next;
      state.panY = my - ((my - state.panY) / old) * next;
      state.zoom = next; applyCamera();
    };
    $('#zoom-in').onclick = () => zoomBy(1.2);
    $('#zoom-out').onclick = () => zoomBy(1 / 1.2);
    $('#zoom-fit').onclick = () => { state.zoom = 1; state.panX = 0; state.panY = 0; applyCamera(); };
    $('#cloud-reset').onclick = () => { state.zoom = 1; state.panX = 0; state.panY = 0; renderCloud(); };

    $$('#cloud-depth button').forEach((b) => {
      b.onclick = () => {
        state.depth = Number(b.dataset.depth);
        store.set('depth', state.depth);
        syncDepthSeg();
        renderCloud();
      };
    });
  }

  /* ───────────── inspector ───────────── */
  function setInspTab(tab) {
    state.inspTab = tab;
    const seg = $('#insp-tabs');
    $$('button', seg).forEach((b) => b.setAttribute('aria-selected', String(b.dataset.insp === tab)));
    placeThumb(seg);
    renderInspector();
  }

  function exampleBlock(ex, badge) {
    if (!ex) return '<p class="insp-summary" style="color:var(--text-3);font-size:var(--fs-subhead)">该节点暂无示例。</p>';
    const code = highlight(ex.code, ex.language);
    const ann = (ex.annotations || []).length
      ? '<ul class="insp-objectives" style="margin-top:var(--sp-3)">' + ex.annotations.map((a) => `<li><span class="mk">i</span><span>${esc(a.zh)}</span></li>`).join('') + '</ul>'
      : '';
    return `
      <div class="code">
        <div class="code-head">
          <span class="dots" aria-hidden="true"><i></i><i></i><i></i></span>
          <span class="name">${esc(ex.title['zh-CN'])}</span>
          <span class="lang">${esc(ex.language)}</span>
        </div>
        <pre><code>${code}</code></pre>
      </div>
      <p style="margin-top:var(--sp-3);font-size:var(--fs-subhead);line-height:var(--lh-subhead);color:var(--text-2)">${esc(ex.explanation['zh-CN'])}</p>
      ${ann}
      <div style="margin-top:var(--sp-3)">
        <div style="font-size:11px;font-weight:600;letter-spacing:.05em;text-transform:uppercase;color:var(--text-3);margin-bottom:6px">预期输出</div>
        <div class="code"><pre><code>${esc(ex.expectedOutput || '（无输出）')}</code></pre></div>
      </div>
      <div style="margin-top:var(--sp-3);display:flex;gap:var(--sp-2);align-items:center">
        <span class="chip">${esc(badge)}</span>
        <span class="chip ghost">${esc(ex.title.en || '')}</span>
      </div>`;
  }

  function renderInspector() {
    const t = state.byId[state.topicId];
    if (!t) return;
    $('#insp-eyebrow').textContent = t.domain ? t.domain.replace(/[-.]/g, ' · ') : '当前节点';
    $('#insp-title').textContent = t.title['zh-CN'];
    $('#insp-en').textContent = t.title.en || '';
    const done = topicDone(t.id);
    $('#insp-tags').innerHTML =
      `<span class="chip lv lv-${t.difficulty}">${LV_LABEL[t.difficulty] || t.difficulty}</span>` +
      `<span class="chip"><svg class="ic" width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>${t.estimatedMinutes} 分钟</span>` +
      (done ? '<span class="chip solid">已掌握</span>' : '');

    const exs = state.examples.filter((e) => e.topicId === t.id);
    const demo = exs.find((e) => e.purpose === 'demo') || exs[0];
    const exercise = exs.find((e) => e.purpose === 'exercise');
    const terms = state.terms.filter((x) => t.termIds.includes(x.id));
    const rels = neighborsOf(t.id);
    const body = $('#insp-body');

    if (state.inspTab === 'overview') {
      body.innerHTML = `
        <div class="insp-block">
          <h3>核心概念</h3>
          <p class="insp-summary">${esc(t.summary['zh-CN'])}</p>
        </div>
        ${t.objectives.length ? `<div class="insp-block"><h3>学习目标</h3><ul class="insp-objectives">${t.objectives.map((o) => `<li><span class="mk"><svg width="10" height="10" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M20 6L9 17l-5-5"/></svg></span><span>${esc(o)}</span></li>`).join('')}</ul></div>` : ''}
        <div class="insp-block">
          <h3>关系 ${rels.length}</h3>
          <div class="insp-rel">${rels.map((r) => `<button type="button" data-rel="${esc(r.node.id)}"><span class="rel-kind">${REL_LABEL[r.type] || '关联'}</span><span class="rel-name">${esc(r.node.title['zh-CN'])}</span><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" style="color:var(--text-3)"><path d="M9 6l6 6-6 6"/></svg></button>`).join('') || '<p style="font-size:var(--fs-subhead);color:var(--text-3)">暂无关系</p>'}</div>
        </div>
        <div class="insp-block">
          <h3>English</h3>
          <p style="font-size:var(--fs-subhead);line-height:var(--lh-subhead);color:var(--text-2)">${esc(t.summary.en || '—')}</p>
        </div>`;
    } else if (state.inspTab === 'code') {
      body.innerHTML = `<div class="insp-block"><h3>双语语法示例</h3>${exampleBlock(demo, '演示')}</div>`;
    } else if (state.inspTab === 'exercise') {
      body.innerHTML = `<div class="insp-block"><h3>练习检查</h3>${exampleBlock(exercise, '练习')}</div>`;
    } else {
      body.innerHTML = `<div class="insp-block"><h3>关联术语 ${terms.length}</h3>
        ${terms.length ? terms.map((x) => `
          <div class="card card-pad" style="padding:var(--sp-4);margin-bottom:var(--sp-3)">
            <div style="display:flex;align-items:baseline;gap:var(--sp-2);flex-wrap:wrap">
              <strong style="font-family:var(--font-mono);font-size:var(--fs-subhead)">${esc(x.displayName)}</strong>
              <span style="font-size:var(--fs-caption);color:var(--text-3)">${esc(x.aliases.join(' / '))}</span>
            </div>
            <p style="margin-top:var(--sp-2);font-size:var(--fs-footnote);line-height:1.6;color:var(--text-2)">${esc(x.definition['zh-CN'])}</p>
            <p style="margin-top:var(--sp-2);font-size:var(--fs-caption);color:var(--text-3)">${esc(x.definition.en)}</p>
          </div>`).join('') : '<p style="font-size:var(--fs-subhead);color:var(--text-3)">该节点暂无术语。</p>'}
      </div>`;
    }

    $$('[data-rel]', body).forEach((b) => { b.onclick = () => focusNode(b.dataset.rel); });
    const mark = $('#insp-mark');
    mark.textContent = done ? '取消已掌握' : '标记为已掌握';
    mark.className = 'btn ' + (done ? 'btn-secondary' : 'btn-primary');
  }

  /* ───────────── paths ───────────── */
  function renderPaths() {
    const paths = state.pack.paths || [];
    const mk = (p) => {
      const steps = p.topicIds.map((id) => (state.done[id] ? 'done' : id === state.topicId ? 'cur' : ''));
      const doneCount = p.topicIds.filter((id) => state.done[id]).length;
      const pct = p.topicIds.length ? Math.round((doneCount / p.topicIds.length) * 100) : 0;
      return `
        <button class="card path-card" type="button" data-path="${esc(p.id)}">
          <div style="display:flex;align-items:center;gap:var(--sp-2);flex-wrap:wrap">
            <span class="chip lv lv-${p.difficulty}">${LV_LABEL[p.difficulty] || p.difficulty}</span>
            <span class="chip">${p.estimatedMinutes} 分钟</span>
            <span class="chip ghost num">${p.topicIds.length} 节点</span>
          </div>
          <div>
            <h3>${esc(p.title['zh-CN'])}</h3>
            <p style="margin-top:var(--sp-2)">${esc(p.summary['zh-CN'])}</p>
          </div>
          <div class="path-steps" aria-hidden="true">${steps.map((s) => `<i class="${s}"></i>`).join('')}</div>
          <div class="path-meta"><span class="num">${doneCount} / ${p.topicIds.length} 已掌握</span><span class="num">${pct}%</span></div>
        </button>`;
    };
    const html = paths.map(mk).join('') || `<div class="state"><svg class="art" viewBox="0 0 1024 1024"><use href="#ink-cat-mono"/></svg><h3>该知识包暂无路径</h3><p>可以直接从知识云图开始自由探索。</p></div>`;
    $('#paths-grid').innerHTML = html;
    $('#learn-paths').innerHTML = paths.slice(0, 3).map(mk).join('') || '<p style="color:var(--text-3);font-size:var(--fs-subhead)">该知识包暂无预设路径。</p>';
    $$('[data-path]').forEach((b) => {
      b.onclick = () => {
        const p = paths.find((x) => x.id === b.dataset.path);
        if (!p) return;
        const next = p.topicIds.find((id) => !state.done[id]) || p.topicIds[0];
        focusNode(next);
        go('learn');
        toast(`已定位到「${state.byId[next].title['zh-CN']}」`);
      };
    });
    $('#nav-path-count').textContent = paths.length;
  }

  /* ───────────── dictionary ───────────── */
  function renderDict(q) {
    const needle = q.trim().toLowerCase();
    const hits = state.terms.filter((t) => !needle
      || t.displayName.toLowerCase().includes(needle)
      || t.aliases.some((a) => a.toLowerCase().includes(needle))
      || t.definition['zh-CN'].toLowerCase().includes(needle));
    const mark = (s) => needle ? esc(s).replace(new RegExp('(' + needle.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + ')', 'ig'), '<mark class="hl">$1</mark>') : esc(s);
    $('#dict-count').textContent = needle ? `「${q}」的检索结果` : '全部术语';
    $('#dict-hint').textContent = `${hits.length} / ${state.terms.length}`;
    $('#dict-results').innerHTML = hits.length ? hits.map((t) => {
      const topic = state.byId[t.topicIds[0]];
      return `
        <button class="card dict-item" type="button" data-term-topic="${esc(topic ? topic.id : '')}">
          <div class="top">
            <span class="dict-term">${mark(t.displayName)}</span>
            <span class="aliases">${mark(t.aliases.join(' / '))}</span>
          </div>
          <p class="def">${mark(t.definition['zh-CN'])}</p>
          <div class="foot">
            <span class="chip">${esc(t.termType)}</span>
            ${topic ? `<span class="chip ghost">${esc(topic.title['zh-CN'])}</span>` : ''}
          </div>
        </button>`;
    }).join('') : `<div class="state"><svg class="art" viewBox="0 0 1024 1024"><use href="#ink-cat-mono"/></svg><h3>没有匹配的术语</h3><p>试试更短的关键词，或换用英文别名。</p><button class="btn btn-secondary btn-sm" id="dict-clear" type="button">清空检索</button></div>`;
    $$('[data-term-topic]', $('#dict-results')).forEach((b) => {
      b.onclick = () => { if (b.dataset.termTopic) { focusNode(b.dataset.termTopic); go('learn'); } };
    });
    const clr = $('#dict-clear');
    if (clr) clr.onclick = () => { $('#dict-input').value = ''; renderDict(''); };
  }

  /* ───────────── terminal ───────────── */
  const term = { history: [], hi: -1, allowed: ['help', 'ls', 'cat', 'clear', 'pwd', 'stats', 'open'] };
  function termPrint(html) {
    const body = $('#term-body');
    const div = document.createElement('div');
    div.className = 'term-line';
    div.innerHTML = html;
    body.appendChild(div);
    body.scrollTop = body.scrollHeight;
  }
  function termRun(raw) {
    const input = $('#term-input');
    const cmdline = raw.trim();
    if (!cmdline) return;
    term.history.unshift(cmdline); term.hi = -1;
    const [cmd, ...args] = cmdline.split(/\s+/);
    termPrint(`<span class="p">inky@sandbox</span> <span class="dim">›</span> <span class="cmd">${esc(cmdline)}</span>`);
    if (!term.allowed.includes(cmd)) {
      termPrint(`<span class="err">✕ 拦截越权命令：${esc(cmd)}</span>`);
      termPrint(`<span class="dim">允许列表：${term.allowed.join(' / ')}</span>`);
      return;
    }
    if (cmd === 'clear') { $('#term-body').innerHTML = ''; return; }
    if (cmd === 'help') {
      termPrint('<span class="info">白名单命令</span>');
      [['help', '显示命令列表'], ['ls', '列出当前知识包节点'], ['cat <节点ID>', '查看节点摘要'], ['open <节点ID>', '在云图中聚焦'], ['stats', '学习进度统计'], ['pwd', '当前知识包'], ['clear', '清空屏幕']]
        .forEach(([c, d]) => termPrint(`  <span class="ok">${esc(c.padEnd(18))}</span><span class="dim">${esc(d)}</span>`));
      return;
    }
    if (cmd === 'pwd') { termPrint(`<span class="dim">/content/${esc(state.packId)}</span>`); return; }
    if (cmd === 'ls') { state.pack.topics.forEach((t) => termPrint(`  <span class="${state.done[t.id] ? 'ok' : 'dim'}">${state.done[t.id] ? '✓' : '·'}</span> ${esc(t.id.padEnd(34))} <span class="dim">${esc(t.title['zh-CN'])}</span>`)); return; }
    if (cmd === 'stats') { const p = packProgress(); termPrint(`<span class="info">${esc(state.packId)}</span> <span class="dim">·</span> 已掌握 <span class="ok">${p.done}</span> / ${p.total} <span class="dim">(${p.pct}%)</span>`); return; }
    if (cmd === 'cat' || cmd === 'open') {
      const id = args[0];
      const t = state.byId[id] || state.pack.topics.find((x) => x.title['zh-CN'].includes(id || ''));
      if (!t) { termPrint(`<span class="warn">未找到节点：${esc(id || '(空)')}</span>`); return; }
      termPrint(`<span class="ok">${esc(t.title['zh-CN'])}</span> <span class="dim">${esc(t.title.en || '')}</span>`);
      termPrint(`<span class="dim">${esc(t.summary['zh-CN'])}</span>`);
      if (cmd === 'open') { focusNode(t.id); go('learn'); termPrint(`<span class="info">→ 已在云图中聚焦</span>`); }
      return;
    }
  }
  function bindTerm() {
    $('#term-chips').innerHTML = ['help', 'ls', 'stats', 'pwd', 'clear'].map((c) => `<button class="term-chip" type="button" data-cmd="${c}">${c}</button>`).join('');
    $$('#term-chips [data-cmd]').forEach((b) => { b.onclick = () => termRun(b.dataset.cmd); });
    $('#term-run').onclick = () => { termRun($('#term-input').value); $('#term-input').value = ''; };
    $('#term-input').addEventListener('keydown', (e) => {
      if (e.key === 'Enter') { e.preventDefault(); termRun(e.target.value); e.target.value = ''; }
      else if (e.key === 'ArrowUp') { e.preventDefault(); if (term.hi < term.history.length - 1) { term.hi++; e.target.value = term.history[term.hi]; } }
      else if (e.key === 'ArrowDown') { e.preventDefault(); if (term.hi > 0) { term.hi--; e.target.value = term.history[term.hi]; } else { term.hi = -1; e.target.value = ''; } }
    });
    termPrint('<span class="dim">玄猫格致安全终端 · 只读演示沙箱</span>');
    termPrint('<span class="dim">输入 </span><span class="ok">help</span><span class="dim"> 查看可用命令，越权命令会被拦截。</span>');
  }

  /* ───────────── IDE ───────────── */
  const ide = {
    files: {
      'main.py': 'def binary_search(arr, target):\n    lo, hi = 0, len(arr) - 1\n    while lo <= hi:\n        mid = (lo + hi) // 2\n        if arr[mid] == target:\n            return mid\n        if arr[mid] < target:\n            lo = mid + 1\n        else:\n            hi = mid - 1\n    return -1\n\nprint(binary_search([2, 5, 8, 12, 16], 12))',
      'test_solution.py': 'from main import binary_search\n\nassert binary_search([2, 5, 8, 12, 16], 12) == 3\nassert binary_search([2, 5, 8], 9) == -1\nprint("All unit tests passed!")',
      'notes.md': '# 学习笔记\n\n- 二分查找每次把搜索区间折半，时间复杂度 O(log N)\n- 注意 (lo + hi) // 2 与边界条件 lo <= hi\n- 找不到时返回 -1',
      'manifest.json': '{\n  "packId": "core.seed",\n  "version": "0.3.0",\n  "runtime": "python-sandbox"\n}',
    },
    active: 'main.py',
    font: 14,
    panel: 'output',
    breakpoints: new Set([4]),
    output: '点击「▶ 运行」或按 ⌘/Ctrl + Enter 执行当前缓冲区代码…',
    langOf: (f) => (f.endsWith('.py') ? 'python' : f.endsWith('.json') ? 'javascript' : 'javascript'),
  };
  ide.defaults = { ...ide.files };
  const IDE_PANELS = [['output', '输出'], ['terminal', '终端'], ['problems', '问题'], ['diff', '对比'], ['debug', '调试']];
  const IDE_SYMS = [['    ', 'Tab'], ['()', '()'], ['[]', '[]'], ['{}', '{}'], [':', ':'], ['=', '='], ['->', '->'], ['#', '#'], ['"', '"'], ["'", "'"]];
  const IDE_BUILTINS = ['def', 'return', 'while', 'print', 'len', 'enumerate', 'sorted', 'range', 'binary_search', 'assert', 'import'];

  function ideRenderFiles() {
    const names = Object.keys(ide.files);
    $('#ide-files').innerHTML = names.map((f) => `<button class="ide-file" type="button" data-f="${f}" ${f === ide.active ? 'aria-current="true"' : ''}><span class="ext">${f.split('.').pop().slice(0, 3)}</span><span>${f}</span>${ide.files[f] !== ide.defaults[f] ? '<span class="dirty" title="已修改"></span>' : ''}</button>`).join('');
    $('#ide-tabbar').innerHTML = names.map((f) => `<button class="ide-tab" type="button" role="tab" data-f="${f}" aria-selected="${f === ide.active}">${f}</button>`).join('');
    $$('[data-f]', $('#ide-files')).forEach((b) => { b.onclick = () => ideSwitch(b.dataset.f); });
    $$('[data-f]', $('#ide-tabbar')).forEach((b) => { b.onclick = () => ideSwitch(b.dataset.f); });
  }
  function ideRenderSymbar() {
    $('#ide-symbar').innerHTML = IDE_SYMS.map(([v, l]) => `<button class="ide-sym" type="button" data-sym="${esc(v)}">${esc(l)}</button>`).join('');
    $$('[data-sym]', $('#ide-symbar')).forEach((b) => {
      b.onclick = () => {
        const ta = $('#ide-editor');
        const s = ta.selectionStart, e = ta.selectionEnd, v = ta.value, ins = b.dataset.sym;
        ta.value = v.slice(0, s) + ins + v.slice(e);
        ta.selectionStart = ta.selectionEnd = s + ins.length;
        ideSync(); ta.focus();
      };
    });
  }
  function ideSyncGutter() {
    const ta = $('#ide-editor');
    const lines = ta.value.split('\n').length;
    const cur = ta.value.slice(0, ta.selectionStart).split('\n').length;
    $('#ide-gutter').innerHTML = Array.from({ length: lines }, (_, i) => {
      const ln = i + 1;
      return `<div data-bp="${ln}" class="${ln === cur ? 'cur' : ''}">${ide.breakpoints.has(ln) ? '<span class="bp"></span>' : ''}${ln}</div>`;
    }).join('');
    $('#ide-gutter').scrollTop = ta.scrollTop;
  }
  function ideSyncHighlight() {
    const ta = $('#ide-editor');
    const lang = ide.langOf(ide.active);
    const code = ta.value.endsWith('\n') ? ta.value + ' ' : ta.value;
    const pre = $('#ide-highlight');
    pre.innerHTML = highlight(code, lang);
    pre.scrollTop = ta.scrollTop; pre.scrollLeft = ta.scrollLeft;
  }
  function ideSyncOutline() {
    const syms = [];
    $('#ide-editor').value.split('\n').forEach((line, i) => {
      const m = line.match(/^\s*(def|class|fun|fn)\s+([A-Za-z_][A-Za-z0-9_]*)/) || line.match(/^(#{1,3})\s+(.+)/);
      if (m) syms.push({ k: m[1] === '#' ? 'H' : m[1], n: m[2], l: i + 1 });
    });
    $('#ide-outline').innerHTML = syms.length
      ? syms.map((s) => `<div class="ide-sym-item"><span class="k">${esc(s.k)}</span><span class="n">${esc(s.n)}</span><span class="l">${s.l}</span></div>`).join('')
      : '<div style="padding:0 8px;font-size:11px;color:var(--text-3)">无符号</div>';
  }
  function ideSyncCursor() {
    const ta = $('#ide-editor');
    const pre = ta.value.slice(0, ta.selectionStart).split('\n');
    $('#ide-cursor').textContent = `Ln ${pre.length}, Col ${pre[pre.length - 1].length + 1}`;
  }
  function ideSyncSuggest() {
    const ta = $('#ide-editor');
    const pos = ta.selectionStart;
    const m = ta.value.slice(0, pos).match(/([A-Za-z_][A-Za-z0-9_]*)$/);
    const bar = $('#ide-suggest');
    if (!m) { bar.innerHTML = '<span>IntelliSense · 输入字母触发补全 · 点击行号切换断点</span>'; return; }
    const prefix = m[1].toLowerCase();
    const hits = IDE_BUILTINS.filter((w) => w.startsWith(prefix) && w !== prefix).slice(0, 6);
    if (!hits.length) { bar.innerHTML = `<span>IntelliSense ·「${esc(prefix)}」无匹配项</span>`; return; }
    bar.innerHTML = '<span>补全</span>' + hits.map((h) => `<button type="button" data-comp="${h}">${h}</button>`).join('');
    $$('[data-comp]', bar).forEach((b) => {
      b.onclick = () => {
        const rest = b.dataset.comp.slice(prefix.length);
        ta.value = ta.value.slice(0, pos) + rest + ta.value.slice(pos);
        ta.selectionStart = ta.selectionEnd = pos + rest.length;
        ideSync(); ta.focus();
      };
    });
  }
  function ideRenderPanel() {
    $$('#ide-panel-tabs button').forEach((b) => b.setAttribute('aria-selected', String(b.dataset.p === ide.panel)));
    const out = $('#ide-panel-out');
    const code = $('#ide-editor').value;
    if (ide.panel === 'output') out.textContent = ide.output;
    else if (ide.panel === 'terminal') out.textContent = `$ python3 ${ide.active}\n${ide.output}`;
    else if (ide.panel === 'problems') out.textContent = code.includes('TODO') ? '⚠ 警告：检测到未完成 TODO 标记' : '✓ 0 Errors, 0 Warnings';
    else if (ide.panel === 'diff') out.textContent = `预期输出: 3\n实际输出: ${ide.output}\n${ide.output.trim() === '3' ? '✓ 输出一致' : '✕ 输出不一致'}`;
    else out.textContent = `Breakpoints: ${[...ide.breakpoints].sort((a, b) => a - b).join(', ') || '无（点击左侧行号设置）'}\nWatch: arr=[2,5,8,12,16], target=12, mid=2 -> 3`;
  }
  function ideSync() {
    ide.files[ide.active] = $('#ide-editor').value;
    ideSyncGutter(); ideSyncHighlight(); ideSyncOutline(); ideSyncCursor(); ideSyncSuggest();
    ideRenderFiles(); ideRenderPanel();
  }
  function ideSwitch(f) {
    ide.active = f;
    $('#ide-editor').value = ide.files[f];
    $('#ide-breadcrumb').textContent = f;
    $('#ide-lang').textContent = f.endsWith('.py') ? 'Python 3.11' : f.endsWith('.json') ? 'JSON' : 'Markdown';
    ideSync();
  }
  function ideRun() {
    const code = $('#ide-editor').value;
    const m = code.match(/print\((.+)\)/);
    ide.output = ide.active === 'test_solution.py' ? 'All unit tests passed!' : (m ? `[Sandbox Sim] stdout -> ${m[1]}` : '[Sandbox Sim] Exited with code 0');
    ide.panel = 'output';
    ideRenderPanel();
    toast('运行完成');
  }
  function bindIde() {
    const ta = $('#ide-editor');
    ideRenderFiles(); ideRenderSymbar();
    $('#ide-panel-tabs').innerHTML = IDE_PANELS.map(([k, l]) => `<button class="ide-ptab" type="button" role="tab" data-p="${k}" aria-selected="${k === ide.panel}">${l}</button>`).join('');
    $$('#ide-panel-tabs button').forEach((b) => { b.onclick = () => { ide.panel = b.dataset.p; ideRenderPanel(); }; });
    $('#ide-gutter').addEventListener('click', (e) => {
      const t = e.target.closest('[data-bp]');
      if (!t) return;
      const ln = Number(t.dataset.bp);
      if (ide.breakpoints.has(ln)) ide.breakpoints.delete(ln); else ide.breakpoints.add(ln);
      ideSyncGutter(); ideRenderPanel();
    });
    ta.addEventListener('input', ideSync);
    ta.addEventListener('click', () => { ideSyncCursor(); ideSyncGutter(); });
    ta.addEventListener('keyup', () => { ideSyncCursor(); ideSyncSuggest(); });
    ta.addEventListener('scroll', () => { $('#ide-highlight').scrollTop = ta.scrollTop; $('#ide-highlight').scrollLeft = ta.scrollLeft; $('#ide-gutter').scrollTop = ta.scrollTop; });
    ta.addEventListener('keydown', (e) => {
      if (e.key === 'Tab') {
        e.preventDefault();
        const s = ta.selectionStart;
        ta.value = ta.value.slice(0, s) + '    ' + ta.value.slice(ta.selectionEnd);
        ta.selectionStart = ta.selectionEnd = s + 4;
        ideSync();
      } else if ((e.metaKey || e.ctrlKey) && e.key === 'Enter') { e.preventDefault(); ideRun(); }
    });
    $('#ide-run').onclick = ideRun;
    $('#ide-reset').onclick = () => { ide.files[ide.active] = ide.defaults[ide.active]; ideSwitch(ide.active); toast('已重置缓冲区'); };
    const setFont = (d) => { ide.font = clamp(ide.font + d, 11, 20); ta.style.fontSize = ide.font + 'px'; $('#ide-highlight').style.fontSize = ide.font + 'px'; $('#ide-gutter').style.fontSize = ide.font + 'px'; };
    $('#ide-font-inc').onclick = () => setFont(1);
    $('#ide-font-dec').onclick = () => setFont(-1);
    $('#ide-palette-btn').onclick = () => openPalette();
    ideSwitch('main.py');
  }

  /* ───────────── command palette ───────────── */
  const palette = { open: false, items: [], sel: 0 };
  function paletteBuild(q) {
    const needle = q.trim().toLowerCase();
    const items = [];
    const push = (g, t, s, fn, kbd) => items.push({ g, t, s, fn, kbd });
    push('操作', '切换深色 / 浅色模式', '外观', () => $('#btn-theme').click(), '⌘⇧L');
    push('操作', '切换减少动效', '无障碍', () => $('#btn-motion').click());
    push('操作', '显示 / 隐藏检查器', '布局', () => $('#btn-inspector').click(), '⌘\\');
    push('操作', '运行当前代码', '工作台', () => { go('ide'); ideRun(); }, '⌘⏎');
    push('操作', '回到云图中心', '云图', () => { go('learn'); $('#cloud-reset').click(); });
    push('操作', '重置编辑器缓冲区', '工作台', () => { go('ide'); $('#ide-reset').click(); });
    ['learn', 'paths', 'dict', 'term', 'ide', 'packs'].forEach((v) => {
      const names = { learn: '知识云图', paths: '学习路径', dict: '中英词典', term: '安全终端', ide: '编程工作台', packs: '知识包' };
      push('前往', names[v], v, () => go(v));
    });
    state.pack.topics.forEach((t) => push('节点', t.title['zh-CN'], t.title.en || '', () => { focusNode(t.id); go('learn'); }));
    state.terms.forEach((t) => push('术语', t.displayName, t.aliases.join(' / '), () => { go('dict'); $('#dict-input').value = t.displayName; renderDict(t.displayName); }));
    SNAP.catalog.packs.slice(0, 60).forEach((p) => push('知识包', p.title['zh-CN'], p.packId, () => switchPack(p.packId)));
    if (!needle) return items.slice(0, 30);
    return items.filter((i) => i.t.toLowerCase().includes(needle) || (i.s || '').toLowerCase().includes(needle)).slice(0, 40);
  }
  function paletteRender() {
    const list = $('#palette-list');
    let html = '';
    let lastG = '';
    palette.items.forEach((it, i) => {
      if (it.g !== lastG) { html += `<div class="palette-group">${it.g}</div>`; lastG = it.g; }
      html += `<button class="palette-item" type="button" data-i="${i}" aria-selected="${i === palette.sel}"><span class="t">${esc(it.t)}</span><span class="s">${esc(it.s || '')}</span>${it.kbd ? `<kbd>${it.kbd}</kbd>` : ''}</button>`;
    });
    list.innerHTML = html || '<div class="palette-group">无匹配结果</div>';
    $$('.palette-item', list).forEach((b) => {
      b.onclick = () => { const it = palette.items[Number(b.dataset.i)]; closePalette(); it.fn(); };
      b.onpointerenter = () => { palette.sel = Number(b.dataset.i); $$('.palette-item', list).forEach((x) => x.setAttribute('aria-selected', String(x === b))); };
    });
    const cur = $('.palette-item[aria-selected="true"]', list);
    if (cur) cur.scrollIntoView({ block: 'nearest' });
  }
  function openPalette() {
    if (palette.open) return;
    palette.open = true; palette.sel = 0;
    const scrim = document.createElement('div');
    scrim.className = 'scrim'; scrim.id = 'palette-scrim';
    const box = document.createElement('div');
    box.className = 'palette'; box.id = 'palette';
    box.setAttribute('role', 'dialog'); box.setAttribute('aria-label', '命令面板');
    box.innerHTML = `
      <div class="palette-input">
        <svg class="ic" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
        <input id="palette-q" type="search" placeholder="搜索节点、术语、知识包或命令" autocomplete="off" aria-label="命令面板输入"/>
      </div>
      <div class="palette-list" id="palette-list" role="listbox"></div>
      <div class="palette-foot"><span><kbd>↑</kbd><kbd>↓</kbd> 移动</span><span><kbd>⏎</kbd> 选择</span><span><kbd>esc</kbd> 关闭</span></div>`;
    document.body.appendChild(scrim); document.body.appendChild(box);
    const q = $('#palette-q');
    palette.items = paletteBuild('');
    paletteRender();
    q.focus();
    scrim.onclick = closePalette;
    q.addEventListener('input', () => { palette.items = paletteBuild(q.value); palette.sel = 0; paletteRender(); });
    q.addEventListener('keydown', (e) => {
      if (e.key === 'ArrowDown') { e.preventDefault(); palette.sel = (palette.sel + 1) % Math.max(palette.items.length, 1); paletteRender(); }
      else if (e.key === 'ArrowUp') { e.preventDefault(); palette.sel = (palette.sel - 1 + palette.items.length) % Math.max(palette.items.length, 1); paletteRender(); }
      else if (e.key === 'Enter') { e.preventDefault(); const it = palette.items[palette.sel]; if (it) { closePalette(); it.fn(); } }
      else if (e.key === 'Escape') { e.preventDefault(); closePalette(); }
    });
  }
  function closePalette() {
    if (!palette.open) return;
    palette.open = false;
    $('#palette')?.remove(); $('#palette-scrim')?.remove();
  }

  /* ───────────── nav / views ───────────── */
  const VIEW_NAMES = { learn: '知识云图', paths: '学习路径', dict: '中英词典', term: '安全终端', ide: '编程工作台', packs: '知识包' };
  function go(view) {
    state.view = view;
    $$('.view').forEach((v) => { v.hidden = v.id !== 'view-' + view; });
    $$('[data-view]').forEach((b) => {
      if (b.classList.contains('nav-item') || b.closest('.tabbar')) {
        if (b.dataset.view === view) b.setAttribute('aria-current', 'page'); else b.removeAttribute('aria-current');
      }
    });
    $('#crumbs').innerHTML = `<span>玄猫格致</span><span class="sep">›</span><span>${esc(state.pack ? state.pack.topics.length + ' 节点' : '')}</span><span class="sep">›</span><span class="cur">${VIEW_NAMES[view]}</span>`;
    $('#scroll').scrollTop = 0;
    syncThumbs();
    if (view === 'learn') renderCloud(false);
  }

  function renderSidebar() {
    const p = state.pack;
    $('#nav-topic-count').textContent = p.topics.length;
    $('#nav-term-count').textContent = p.terms.length;
    $('#nav-pack-count').textContent = SNAP.catalog.packs.length;
    $('#side-pack-version').textContent = p.version ? 'v' + p.version : '';
    const cur = SNAP.curated.includes(state.packId) ? state.packId : null;
    $('#side-pack-list').innerHTML = SNAP.curated.map((id) => {
      const meta = SNAP.catalog.packs.find((x) => x.packId === id);
      return `<button class="nav-item pack-item" type="button" data-pack="${id}" ${id === cur ? 'aria-current="true"' : ''}><span class="dot"></span><span class="label">${esc(meta ? meta.title['zh-CN'] : id)}</span><span class="badge num">${meta ? meta.counts.topics : ''}</span></button>`;
    }).join('');
    $$('[data-pack]', $('#side-pack-list')).forEach((b) => { b.onclick = () => switchPack(b.dataset.pack); });
    const meta = SNAP.catalog.packs.find((x) => x.packId === state.packId);
    $('#learn-pack-name').textContent = meta ? meta.title['zh-CN'] : state.packId;
  }

  function renderHero() {
    const t = state.byId[state.topicId];
    const prog = packProgress();
    $('#hero-topic').textContent = t.title['zh-CN'];
    $('#hero-summary').textContent = t.summary['zh-CN'];
    const C = 2 * Math.PI * 52;
    const arc = $('#hero-ring-arc');
    arc.style.transition = 'stroke-dashoffset 900ms cubic-bezier(.16,1,.3,1)';
    arc.setAttribute('stroke-dashoffset', String(C * (1 - prog.pct / 100)));
    $('#hero-ring-pct').textContent = prog.pct + '%';
    const next = state.pack.topics.find((x) => !state.done[x.id]) || t;
    $('#hero-continue').dataset.next = next.id;
    const line = prog.pct === 100 ? '全部掌握，了不起' : prog.done === 0 ? '陪你安静探索' : `已掌握 ${prog.done} 个节点`;
    $('#inky-line').textContent = line;
  }

  function renderPacks(q = '') {
    const needle = q.trim().toLowerCase();
    const list = SNAP.catalog.packs.filter((p) => !needle || p.title['zh-CN'].toLowerCase().includes(needle) || p.packId.toLowerCase().includes(needle));
    const totals = SNAP.catalog.totals || {};
    $('#packs-total').textContent = SNAP.catalog.packs.length;
    $('#packs-stats').innerHTML = [
      ['知识包', totals.packs, '套'], ['节点', totals.topics, '个'], ['术语', totals.terms, '条'], ['示例', totals.examples, '份'],
    ].map(([k, v, u]) => `<div class="stat"><div class="k">${k}</div><div class="v num">${v}<small>${u}</small></div><div class="d">全量目录索引</div></div>`).join('');
    const shown = list.slice(0, 120);
    $('#packs-list').innerHTML = shown.map((p) => {
      const embedded = SNAP.curated.includes(p.packId);
      return `<button class="list-row" type="button" data-pack-open="${esc(p.packId)}">
        <span class="lead">${esc(p.packId.split('.').pop().slice(0, 3).toUpperCase())}</span>
        <span class="mid"><strong>${esc(p.title['zh-CN'])}</strong><span>${esc(p.packId)} · v${esc(p.version)}</span></span>
        <span class="trail">
          <span class="num">${p.counts.topics} 节点</span>
          <span class="chip ${embedded ? '' : 'ghost'}">${embedded ? '已内嵌' : '按需加载'}</span>
        </span>
      </button>`;
    }).join('') + (list.length > shown.length ? `<div class="list-row" style="justify-content:center;color:var(--text-3);font-size:var(--fs-footnote)">仅显示前 ${shown.length} 套，共 ${list.length} 套匹配 — 继续输入以缩小范围</div>` : '');
    $$('[data-pack-open]', $('#packs-list')).forEach((b) => { b.onclick = () => switchPack(b.dataset.packOpen); });
  }

  async function switchPack(id) {
    if (id === state.packId) { go('learn'); return; }
    try {
      const p = await loadPack(id);
      SNAP.packs[id] = p;
      state.topicId = '';
      setPack(id);
      renderAll();
      go('learn');
      toast(`已切换到「${SNAP.catalog.packs.find((x) => x.packId === id)?.title['zh-CN'] || id}」`);
    } catch (err) {
      toast('该知识包未内嵌，请运行 python3 scripts/preview_docs.py 后重试', 'warn');
    }
  }

  function renderAll() {
    renderSidebar();
    renderHero();
    renderCloud();
    renderInspector();
    renderPaths();
    renderDict($('#dict-input').value);
    syncThumbs();
  }

  /* ───────────── boot ───────────── */
  function bindChrome() {
    // 主题
    const applyTheme = (dark) => {
      root.dataset.theme = dark ? 'dark' : 'light';
      const b = $('#btn-theme');
      b.setAttribute('aria-pressed', String(dark));
      $('span', b).textContent = dark ? '浅色' : '深色';
    };
    const saved = store.get('theme', null);
    applyTheme(saved ? saved === 'dark' : matchMedia('(prefers-color-scheme: dark)').matches);
    $('#btn-theme').onclick = () => { const dark = root.dataset.theme !== 'dark'; applyTheme(dark); store.set('theme', dark ? 'dark' : 'light'); };

    // 减少动效
    const applyMotion = (red) => {
      root.dataset.reduceMotion = String(red);
      const b = $('#btn-motion');
      b.setAttribute('aria-pressed', String(red));
      $('span', b).textContent = red ? '标准动效' : '减少动效';
    };
    applyMotion(store.get('reduceMotion', matchMedia('(prefers-reduced-motion: reduce)').matches));
    $('#btn-motion').onclick = () => { const red = root.dataset.reduceMotion !== 'true'; applyMotion(red); store.set('reduceMotion', red); };

    // 降低透明度：材质退化为不透明表面
    const applyTransparency = (on) => {
      root.dataset.reduceTransparency = String(on);
      $('#btn-transparency').setAttribute('aria-pressed', String(on));
    };
    applyTransparency(store.get('reduceTransparency', matchMedia('(prefers-reduced-transparency: reduce)').matches));
    $('#btn-transparency').onclick = () => { const on = root.dataset.reduceTransparency !== 'true'; applyTransparency(on); store.set('reduceTransparency', on); };

    // 增强对比：描边与次级文字对比度上调
    const applyContrast = (on) => {
      root.dataset.increaseContrast = String(on);
      $('#btn-contrast').setAttribute('aria-pressed', String(on));
    };
    applyContrast(store.get('increaseContrast', matchMedia('(prefers-contrast: more)').matches));
    $('#btn-contrast').onclick = () => { const on = root.dataset.increaseContrast !== 'true'; applyContrast(on); store.set('increaseContrast', on); };

    // 检查器
    const setInspector = (open, byUser) => {
      $('#app').dataset.inspector = open ? 'open' : 'closed';
      $('#btn-inspector').setAttribute('aria-pressed', String(open));
      if (byUser) state.userOpenedInspector = open;
      if (open) setTimeout(() => renderCloud(false), 60);
    };
    const overlayMode = () => innerWidth <= 1040;
    $('#btn-inspector').onclick = () => setInspector($('#app').dataset.inspector === 'closed', true);
    $('#insp-close').onclick = () => setInspector(false, true);
    $('#insp-scrim').onclick = () => setInspector(false, true);
    // 窄屏默认收起检查器，避免遮挡内容
    if (overlayMode()) setInspector(false);
    addEventListener('resize', () => {
      const open = $('#app').dataset.inspector === 'open';
      if (!overlayMode() && !open) setInspector(true);
      if (overlayMode() && open && !state.userOpenedInspector) setInspector(false);
    });

    // 导航
    $$('[data-view]').forEach((b) => { b.onclick = () => go(b.dataset.view); });
    $$('[data-goto]').forEach((b) => { b.onclick = () => go(b.dataset.goto); });
    $$('#insp-tabs button').forEach((b) => { b.onclick = () => setInspTab(b.dataset.insp); });
    $('#insp-mark').onclick = () => toggleDone(state.topicId);
    $('#insp-open-ide').onclick = () => { go('term'); $('#term-input').focus(); };
    $('#hero-continue').onclick = (e) => { const id = e.currentTarget.dataset.next; if (id) focusNode(id); };
    $('#hero-open-code').onclick = () => setInspTab('code');
    $('#dict-input').addEventListener('input', (e) => renderDict(e.target.value));
    $('#packs-input').addEventListener('input', (e) => renderPacks(e.target.value));
    $('#global-search').addEventListener('focus', () => { openPalette(); $('#global-search').blur(); });

    // 墨迹眨眼彩蛋：连续点击 3 次
    let taps = 0;
    $('#inky-brand').onclick = () => {
      if (++taps >= 3) {
        taps = 0;
        const eyes = $('#inky-eyes');
        eyes.textContent = '^ ^';
        setTimeout(() => { eyes.textContent = '< >'; }, 240);
        toast('墨迹眨了眨眼');
      }
    };

    // 滚动时标题栏出现分隔线
    $('#scroll').addEventListener('scroll', (e) => {
      $('#titlebar').dataset.scrolled = String(e.target.scrollTop > 4);
    }, { passive: true });

    // 全局快捷键
    document.addEventListener('keydown', (e) => {
      const mod = e.metaKey || e.ctrlKey;
      if (mod && e.key.toLowerCase() === 'k') { e.preventDefault(); palette.open ? closePalette() : openPalette(); }
      else if (mod && e.shiftKey && e.key.toLowerCase() === 'p') { e.preventDefault(); openPalette(); }
      else if (mod && e.key.toLowerCase() === 'l') { e.preventDefault(); $('#btn-theme').click(); }
      else if (mod && e.key === '\\') { e.preventDefault(); $('#btn-inspector').click(); }
      else if (e.key === 'Escape' && palette.open) { closePalette(); }
    });

    let rz;
    addEventListener('resize', () => { clearTimeout(rz); rz = setTimeout(() => { renderCloud(false); syncThumbs(); }, 140); });
  }

  async function boot() {
    bindChrome();
    bindCloud();
    bindTerm();
    bindIde();
    setPack(SNAP.packs[state.packId] ? state.packId : SNAP.curated[0]);
    state.depth = Number(state.depth) === 1 ? 1 : 2;
    syncDepthSeg();
    renderAll();
    renderPacks('');
    go('learn');
    setTimeout(() => $('#splash')?.remove(), 1400);
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot); else boot();
})();
