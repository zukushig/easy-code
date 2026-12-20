/* 玄猫格致 InkWeave · 资产总览看板逻辑 v2 */
(function () {
  'use strict';
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
  const root = document.documentElement;
  const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const SNAP = window.__INKWEAVE_SNAPSHOT__ || { catalog: { packs: [], totals: {} }, packs: {}, curated: [] };

  /* ── 主题与动效 ─────────────────────────────────────── */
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

  /* ── KPI ────────────────────────────────────────────── */
  const totals = SNAP.catalog.totals || {};
  const embeddedTopics = SNAP.curated.reduce((n, id) => n + (SNAP.packs[id]?.topics.length || 0), 0);
  const KPIS = [
    ['知识包', totals.packs || SNAP.catalog.packs.length, '套', `已内嵌完整内容 ${SNAP.curated.length} 套`, 100],
    ['知识节点', totals.topics || 0, '个', `内嵌快照覆盖 ${embeddedTopics} 个`, Math.round((embeddedTopics / (totals.topics || 1)) * 100)],
    ['双语示例', totals.examples || 0, '份', `每个节点配演示与练习`, 100],
    ['术语条目', totals.terms || 0, '条', `支持中英文与别名检索`, 100],
  ];
  $('#kpis').innerHTML = KPIS.map(([k, v, u, d, pct]) => `
    <div class="kpi">
      <div class="k">${k}</div>
      <div class="v num">${v}<small>${u}</small></div>
      <div class="bar" aria-hidden="true"><i style="width:${pct}%"></i></div>
      <div class="d">${d}</div>
    </div>`).join('');

  /* ── 知识包列表 ─────────────────────────────────────── */
  function renderPacks(q = '') {
    const needle = q.trim().toLowerCase();
    const list = SNAP.catalog.packs.filter((p) => !needle
      || p.title['zh-CN'].toLowerCase().includes(needle)
      || p.packId.toLowerCase().includes(needle));
    const shown = list.slice(0, 60);
    $('#pack-hint').textContent = `共 ${SNAP.catalog.packs.length} 套 · 匹配 ${list.length} 套`;
    $('#pack-list').innerHTML = shown.map((p) => {
      const embedded = SNAP.curated.includes(p.packId);
      return `<a class="list-row" href="inkweave-web-app.html#${esc(p.packId)}">
        <span class="lead">${esc(p.packId.split('.').pop().slice(0, 3).toUpperCase())}</span>
        <span class="mid"><strong>${esc(p.title['zh-CN'])}</strong><span>${esc(p.packId)} · v${esc(p.version)} · ETag ${esc(p.etag)}</span></span>
        <span class="trail">
          <span class="num">${p.counts.topics} 节点</span>
          <span class="num">${p.counts.examples} 示例</span>
          <span class="chip ${embedded ? 'ok' : 'ghost'}">${embedded ? '已内嵌' : '按需加载'}</span>
        </span>
      </a>`;
    }).join('') + (list.length > shown.length
      ? `<div class="list-row" style="justify-content:center;color:var(--text-3);font-size:13px">仅显示前 ${shown.length} 套，继续输入以缩小范围</div>`
      : '');
  }
  $('#pack-filter').addEventListener('input', (e) => renderPacks(e.target.value));
  renderPacks('');

  /* ── Android 模块 ───────────────────────────────────── */
  const MODULES = [
    ['主题与令牌', 'InkWeaveTokens.kt · InkWeaveTheme.kt · DynamicMaterialYouThemeSpec.kt', ['Compose 主题', '语义令牌', '动态取色']],
    ['数据与存储', 'InkWeaveModels.kt · InkWeaveDatabase.kt · InkWeaveStorageBackup.kt', ['Room 拆分', '迁移', '加密备份']],
    ['知识云图', 'KnowledgeCloudLayout.kt · TopicDependencyGraphValidator.kt', ['确定性 BFS', '预算控制', '稳定布局']],
    ['学习引擎', 'DictionarySearchEngine.kt · SafeTerminalEngine.kt · AiAssistantClient.kt', ['词典检索', '命令白名单', 'AI 直连']],
    ['同步与更新', 'LiveSyncRepository.kt · PackRollbackManager.kt · PackUpdateDiffBanner.kt', ['ETag 校验', '增量补丁', '回滚']],
    ['质量与发布', 'ApkSigningAndManifestValidator.kt · AndroidBaselineProfileVerifier.kt', ['签名校验', '基线配置', '16KB NDK']],
  ];
  $('#modules').innerHTML = MODULES.map(([n, files, tags]) => `
    <article class="card mod-card">
      <h3>${n}</h3>
      <p><code class="inline">${files}</code></p>
      <div class="row">${tags.map((t) => `<span class="chip">${t}</span>`).join('')}</div>
    </article>`).join('');

  /* ── 设计交付物 ─────────────────────────────────────── */
  const DELIVER = [
    ['设计令牌', 'design/tokens.json', '唯一机器可读来源：色彩、字体、间距、圆角、深度、动效、云图预算'],
    ['应用体验版', 'design/inkweave-web-app.html', '知识云图、词典、安全终端、编程工作台；内嵌数据快照，file:// 可直接打开'],
    ['视觉规范页', 'design/visual-language.html', '图标、令牌、材质、组件、云图扩散、弹簧动效、无障碍与重设计说明'],
    ['图标母版', 'design/icons/*.svg', '主图标、自适应前景、单色层共享同一轮廓'],
    ['状态插画', 'design/illustrations/*.svg', '空状态、离线、错误的单色墨猫'],
    ['构建脚本', 'scripts/build_design_pages.py', '把 design/src/ 组装为自包含页面；build_design_snapshot.py 生成数据快照'],
  ];
  $('#deliverables').innerHTML = DELIVER.map(([n, path, d]) => `
    <article class="card mod-card">
      <h3>${n}</h3>
      <p><code class="inline">${path}</code></p>
      <p>${d}</p>
    </article>`).join('');

  /* ── 预览资产 ───────────────────────────────────────── */
  const PREVIEWS = [
    ['app-home-light', '学习首页 · 浅色'], ['app-home-dark', '学习首页 · 深色'],
    ['app-topic-detail-light', '节点详情'], ['app-dictionary-light', '中英词典'],
    ['app-ai-assistant-light', 'AI 助手'], ['app-terminal-dark', '安全终端'],
    ['app-terminal-diagnostics-dark', '终端语法诊断'], ['app-packs-light', '知识包管理'],
    ['app-live-sync-light', '知识库实时更新'], ['app-update-channel-light', '更新渠道'],
    ['app-achievements-light', '成就与徽章'], ['app-onboarding-light', '首次启动引导'],
    ['app-tablet-split-light', '平板双栏联动'], ['app-motion-cloud-states', '云图四态'],
    ['app-splash-light', '开屏 · 浅色'], ['app-splash-dark', '开屏 · 深色'],
  ];
  $('#previews').innerHTML = PREVIEWS.map(([f, n]) => `
    <article class="card preview-card">
      <div class="ph"><img src="previews/${f}.png" alt="${esc(n)} 预览" loading="lazy" onerror="this.parentElement.textContent='预览缺失'"/></div>
      <strong>${esc(n)}</strong>
      <span>previews/${f}.png</span>
    </article>`).join('');

  /* ── 门禁 ───────────────────────────────────────────── */
  const GATES = [
    ['内容结构与 Schema 校验', 'validate_content.py'],
    ['工作流与契约校验', 'validate_workflows.py'],
    ['设计令牌与资产校验', 'validate_design.py'],
    ['种子示例可执行性验证', 'verify_seed_examples.py'],
    ['知识包健康检查', 'check_pack_health.py'],
    ['实时更新源构建', 'build_live_feed.py'],
  ];
  $('#gates').innerHTML = GATES.map(([n, s]) => `
    <div class="gate">
      <span class="mk"><svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M20 6L9 17l-5-5"/></svg></span>
      <strong>${n}</strong>
      <span>${s}</span>
    </div>`).join('');

  /* ── 滚动揭示 ───────────────────────────────────────── */
  const io = new IntersectionObserver((entries) => {
    entries.forEach((en) => { if (en.isIntersecting) { en.target.classList.add('in'); io.unobserve(en.target); } });
  }, { threshold: 0.06 });
  $$('.reveal').forEach((el) => io.observe(el));
  addEventListener('scroll', () => { $('#nav').dataset.scrolled = String(scrollY > 8); }, { passive: true });
})();
