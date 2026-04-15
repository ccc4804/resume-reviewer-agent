(function () {
  'use strict';

  // ── Utilities ─────────────────────────────────────────────────────────────

  function djb2(str) {
    var h = 5381;
    for (var i = 0; i < str.length; i++) {
      h = ((h << 5) + h) ^ str.charCodeAt(i);
      h = h >>> 0;
    }
    return h.toString(36);
  }

  function lsGet(key, fallback) {
    try { return localStorage.getItem(key) || fallback; } catch (e) { return fallback; }
  }

  function lsSet(key, val) {
    try { localStorage.setItem(key, val); } catch (e) {}
  }

  // Derive run_id from URL path segment (e.g. reviews/20240414_153022/report.html)
  function getRunId() {
    var parts = window.location.pathname.split('/');
    for (var i = parts.length - 1; i >= 0; i--) {
      if (/^\d{8}/.test(parts[i])) return parts[i];
    }
    return 'default';
  }

  // ── Clipboard helper (file:// fallback) ──────────────────────────────────

  function copyText(text, onSuccess, onFailure) {
    if (navigator.clipboard && window.isSecureContext !== false) {
      navigator.clipboard.writeText(text)
        .then(function() { if (onSuccess) onSuccess(); })
        .catch(function() { fallback(); });
    } else {
      fallback();
    }
    function fallback() {
      try {
        var ta = document.createElement('textarea');
        ta.value = text;
        ta.style.position = 'fixed';
        ta.style.left = '-9999px';
        document.body.appendChild(ta);
        ta.select();
        var ok = document.execCommand('copy');
        document.body.removeChild(ta);
        if (ok) { if (onSuccess) onSuccess(); }
        else { if (onFailure) onFailure(); }
      } catch (e) {
        if (onFailure) onFailure();
      }
    }
  }

  // ── Feature A: Severity filter pills ──────────────────────────────────────

  function applyFilter(key) {
    lsSet('severityFilter', key);
    document.querySelectorAll('.sev-pill').forEach(function(btn) {
      btn.classList.toggle('active', btn.dataset.filter === key);
    });

    var h3s = document.querySelectorAll('h3.critical, h3.major, h3.minor, h3.strength');
    h3s.forEach(function(h3) {
      var show = (key === 'all') || h3.classList.contains(key);
      // collect siblings until next h2/h3
      var nodes = [h3];
      var sib = h3.nextElementSibling;
      while (sib && sib.tagName !== 'H2' && sib.tagName !== 'H3') {
        nodes.push(sib);
        sib = sib.nextElementSibling;
      }
      nodes.forEach(function(n) {
        n.classList.toggle('sev-hidden', !show);
      });
    });
  }

  function initSeverityFilter() {
    var bar = document.getElementById('severity-filter-bar');
    if (!bar) return;

    // Count findings per severity
    var counts = { all: 0, critical: 0, major: 0, minor: 0, strength: 0 };
    document.querySelectorAll('h3.critical, h3.major, h3.minor, h3.strength').forEach(function(h) {
      ['critical', 'major', 'minor', 'strength'].forEach(function(k) {
        if (h.classList.contains(k)) {
          counts[k]++;
          counts.all++;
        }
      });
    });

    var pills = [
      { key: 'all',      label: '전체',    emoji: '📊' },
      { key: 'critical', label: 'CRITICAL', emoji: '🔴' },
      { key: 'major',    label: 'MAJOR',   emoji: '🟠' },
      { key: 'minor',    label: 'MINOR',   emoji: '🟡' },
      { key: 'strength', label: '강점',    emoji: '✅' }
    ];

    pills.forEach(function(p) {
      var btn = document.createElement('button');
      btn.className = 'sev-pill sev-pill-' + p.key;
      btn.dataset.filter = p.key;
      btn.innerHTML = p.emoji + ' ' + p.label + ' <span class="pill-count">' + counts[p.key] + '</span>';
      btn.addEventListener('click', function() {
        applyFilter(p.key);
        document.querySelectorAll('.sev-pill').forEach(function(b) { b.classList.remove('active'); });
        btn.classList.add('active');
        lsSet('severityFilter', p.key);
      });
      bar.appendChild(btn);
    });

    // Restore saved filter
    var saved = lsGet('severityFilter', 'all');
    var activePill = document.querySelector('[data-filter="' + saved + '"]');
    if (activePill) { activePill.classList.add('active'); applyFilter(saved); }
    else { var def = document.querySelector('[data-filter="all"]'); if (def) def.classList.add('active'); }
  }

  // ── Feature B: Collapsible sections ───────────────────────────────────────

  function initCollapsibleSections() {
    var body = document.querySelector('body');
    if (!body) return;

    var h2s = document.querySelectorAll('#content h2, article h2, body > h2');
    // Fallback: any h2 not inside nav#TOC
    if (!h2s.length) {
      h2s = Array.from(document.querySelectorAll('h2')).filter(function (h) {
        return !h.closest('nav#TOC');
      });
    }
    h2s = Array.from(h2s);
    if (h2s.length === 0) return;

    // "전체 접기/펼치기" toggle button
    var toggleBtn = document.createElement('button');
    toggleBtn.id = 'toggle-all-sections';
    toggleBtn.textContent = '전체 접기';
    h2s[0].parentNode.insertBefore(toggleBtn, h2s[0]);

    h2s.forEach(function (h2, idx) {
      // Skip if already wrapped
      if (h2.parentElement && h2.parentElement.tagName === 'SUMMARY') return;

      var details = document.createElement('details');
      details.open = true;

      // PRESERVE ORIGINAL h2 id on details wrapper for TOC anchor compat
      if (h2.id) {
        details.id = h2.id;
      }

      var summary = document.createElement('summary');
      // Keep original h2 inside summary (preserves styling, heading semantics, inner HTML)
      var h2Clone = h2.cloneNode(true);
      // Remove id from the cloned h2 to avoid duplicate IDs (id now on details)
      h2Clone.removeAttribute('id');
      summary.appendChild(h2Clone);
      details.appendChild(summary);

      // Move all following siblings until next h2 into details
      var node = h2.nextSibling;
      while (node) {
        var next = node.nextSibling;
        if (node.nodeType === 1 && node.tagName === 'H2') break;
        details.appendChild(node);
        node = next;
      }

      h2.parentNode.replaceChild(details, h2);

      // Persistence
      var stateKey = 'section-open-' + djb2(h2Clone.textContent + '-' + idx);
      details.open = true;  // default open, respect saved close only
      var saved = lsGet(stateKey, null);
      if (saved === 'false') details.open = false;  // only respect explicit close
      details.addEventListener('toggle', function () {
        lsSet(stateKey, String(details.open));
        updateToggleLabel();
      });
    });

    toggleBtn.addEventListener('click', function () {
      var allDetails = document.querySelectorAll('details');
      var anyOpen = Array.from(allDetails).some(function (d) { return d.open; });
      allDetails.forEach(function (d) { d.open = !anyOpen; });
      updateToggleLabel();
    });

    function updateToggleLabel() {
      var allDetails = document.querySelectorAll('details');
      var anyOpen = Array.from(allDetails).some(function (d) { return d.open; });
      toggleBtn.textContent = anyOpen ? '전체 접기' : '전체 펼치기';
    }
  }

  // ── Feature C: P0/P1/P2 action checklist ──────────────────────────────────

  function initActionChecklist() {
    var runId = getRunId();
    var h2s = Array.from(document.querySelectorAll('h2, details > summary'));
    var actionSection = null;
    h2s.forEach(function (el) {
      if (/Action Plan|P0|액션|action/i.test(el.textContent)) actionSection = el;
    });
    if (!actionSection) return;

    var container = actionSection.closest('details') || actionSection.parentNode;
    var lis = container.querySelectorAll('li');
    var p0Items = [];

    lis.forEach(function (li) {
      var text = li.textContent.trim();
      var id = djb2(text);
      var storageKey = 'checked-' + runId + '-' + id;
      var checked = lsGet(storageKey, 'false') === 'true';

      var cb = document.createElement('input');
      cb.type = 'checkbox';
      cb.checked = checked;
      cb.dataset.actionId = id;
      cb.style.marginRight = '6px';
      cb.addEventListener('change', function () { lsSet(storageKey, cb.checked ? 'true' : 'false'); });
      li.insertBefore(cb, li.firstChild);

      if (/P0/i.test(text)) p0Items.push(text.replace(/^[\s\u00a0]+/, ''));
    });

    if (p0Items.length > 0) {
      var copyBtn = document.createElement('button');
      copyBtn.textContent = 'P0 전체 복사';
      copyBtn.style.cssText = 'margin-top:8px;padding:4px 12px;font-size:13px;cursor:pointer;border:1px solid #d1d5db;border-radius:6px;background:#f9fafb;';
      copyBtn.addEventListener('click', function () {
        copyText(p0Items.join('\n'), function () {
          copyBtn.textContent = '복사되었습니다';
          setTimeout(function () { copyBtn.textContent = 'P0 전체 복사'; }, 2000);
        }, function () {
          alert('복사 실패: file:// 환경 제약일 수 있습니다. 수동 복사해주세요.');
        });
      });
      container.appendChild(copyBtn);
    }
  }

  // ── Feature D: Copy-to-clipboard per Before/After block ───────────────────

  function initCopyButtons() {
    var blocks = document.querySelectorAll('pre > code');
    blocks.forEach(function (code) {
      var pre = code.parentNode;
      pre.style.position = 'relative';
      var btn = document.createElement('button');
      btn.textContent = '복사';
      btn.style.cssText = [
        'position:absolute;top:6px;right:6px;padding:2px 8px;font-size:11px;',
        'cursor:pointer;border:1px solid #cbd5e1;border-radius:4px;background:rgba(255,255,255,.85);',
        'opacity:0;transition:opacity .15s;',
      ].join('');
      pre.appendChild(btn);

      pre.addEventListener('mouseenter', function () { btn.style.opacity = '1'; });
      pre.addEventListener('mouseleave', function () { btn.style.opacity = '0'; });

      btn.addEventListener('click', function (e) {
        e.stopPropagation();
        copyText(code.textContent, function () {
          btn.textContent = '복사되었습니다';
          setTimeout(function () { btn.textContent = '복사'; }, 2000);
        }, function () {
          alert('복사 실패: file:// 환경 제약일 수 있습니다. 수동 복사해주세요.');
        });
      });
    });
  }

  // ── Feature E: Line-ref title attribute ───────────────────────────────────

  function initLineRefTitles() {
    document.querySelectorAll('.line-ref').forEach(function (el) {
      el.title = '이력서 파일의 해당 라인 참조';
      el.style.cursor = 'help';
    });
  }

  // ── Feature F: Table overflow indicator ───────────────────────────────────

  function initTableOverflow() {
    document.querySelectorAll('.table-wrapper').forEach(function (tw) {
      if (tw.scrollWidth > tw.clientWidth) {
        tw.dataset.overflow = 'true';
      }
    });
  }

  // ── Feature G: Degraded run warning ───────────────────────────────────────

  function initDegradedWarning() {
    var bodyHtml = document.body ? document.body.innerHTML : '';
    var isDegraded = /critic retry/i.test(bodyHtml)
                  || /재시도/i.test(bodyHtml)
                  || /graceful degradation/i.test(bodyHtml)
                  || /retry_count\s*[>=]+\s*2/i.test(bodyHtml);
    if (!isDegraded) return;

    var banner = document.createElement('div');
    banner.style.cssText = [
      'position:sticky;top:0;z-index:200;background:#fef3c7;color:#78350f;',
      'padding:8px 16px;font-size:13px;border-bottom:2px solid #fde68a;text-align:center;',
    ].join('');
    banner.textContent = '⚠️ 검수 루프에서 재시도가 발생했거나 부분 결과일 수 있습니다.';
    document.body.insertBefore(banner, document.body.firstChild);
  }

  // ── Feature H: Scrollspy for TOC active state ─────────────────────────────

  function initScrollSpy() {
    var tocLinks = document.querySelectorAll('nav#TOC a[href^="#"]');
    if (!tocLinks.length) return;

    // Build id → link map for fast lookup
    var linkMap = {};
    tocLinks.forEach(function(a) {
      var id = a.getAttribute('href').slice(1);
      linkMap[id] = a;
    });

    // Observe all elements with TOC-linked IDs
    var observer = new IntersectionObserver(function(entries) {
      entries.forEach(function(entry) {
        var link = linkMap[entry.target.id];
        if (!link) return;
        if (entry.isIntersecting && entry.intersectionRatio > 0) {
          // Deactivate all, activate this one
          tocLinks.forEach(function(a) { a.classList.remove('toc-active'); });
          link.classList.add('toc-active');
        }
      });
    }, { rootMargin: '-20% 0px -70% 0px', threshold: 0 });

    Object.keys(linkMap).forEach(function(id) {
      var el = document.getElementById(id);
      if (el) observer.observe(el);
    });
  }

  // ── Feature I: TOC drawer toggle for mobile/mid ───────────────────────────

  function initTocToggle() {
    var toc = document.querySelector('nav#TOC');
    if (!toc) return;
    toc.classList.add('toc-drawer');

    var backdrop = document.createElement('div');
    backdrop.id = 'toc-backdrop';
    document.body.appendChild(backdrop);

    var btn = document.createElement('button');
    btn.id = 'toc-toggle';
    btn.setAttribute('aria-label', '목차 열기/닫기');
    btn.innerHTML = '☰ 목차';
    document.body.appendChild(btn);

    function openDrawer() {
      toc.classList.add('toc-open');
      backdrop.classList.add('visible');
      btn.innerHTML = '✕ 닫기';
      document.body.style.overflow = 'hidden';
    }
    function closeDrawer() {
      toc.classList.remove('toc-open');
      backdrop.classList.remove('visible');
      btn.innerHTML = '☰ 목차';
      document.body.style.overflow = '';
    }

    btn.addEventListener('click', function() {
      toc.classList.contains('toc-open') ? closeDrawer() : openDrawer();
    });
    backdrop.addEventListener('click', closeDrawer);

    toc.querySelectorAll('a').forEach(function(a) {
      a.addEventListener('click', closeDrawer);
    });

    document.addEventListener('keydown', function(e) {
      if (e.key === 'Escape' && toc.classList.contains('toc-open')) closeDrawer();
    });
  }

  // ── Feature J: Smooth scroll for TOC + auto-open collapsed details ─────────

  function initSmoothTocScroll() {
    document.querySelectorAll('a[href^="#"]').forEach(function(a) {
      a.addEventListener('click', function(e) {
        var id = a.getAttribute('href').slice(1);
        if (!id) return;
        var target = document.getElementById(id);
        if (!target) return;
        e.preventDefault();

        // Auto-open ancestor <details> elements
        var el = target;
        while (el && el !== document.body) {
          if (el.tagName === 'DETAILS' && !el.open) {
            el.open = true;
          }
          el = el.parentElement;
        }
        if (target.tagName === 'DETAILS' && !target.open) {
          target.open = true;
        }

        // Smooth scroll with offset
        var offset = 80; // sticky filter bar height
        var y = target.getBoundingClientRect().top + window.pageYOffset - offset;
        window.scrollTo({ top: y, behavior: 'smooth' });

        // Update hash without default jump
        history.pushState(null, '', '#' + id);
      });
    });
  }

  // ── Feature K: Back to top button ────────────────────────────────────────

  function initBackToTop() {
    var btn = document.createElement('button');
    btn.id = 'back-to-top';
    btn.setAttribute('aria-label', '맨 위로');
    btn.innerHTML = '↑';
    document.body.appendChild(btn);

    window.addEventListener('scroll', function() {
      if (window.pageYOffset > 400) {
        btn.classList.add('visible');
      } else {
        btn.classList.remove('visible');
      }
    }, { passive: true });

    btn.addEventListener('click', function() {
      window.scrollTo({ top: 0, behavior: 'smooth' });
    });
  }

  // ── Feature L: handle hashchange to auto-open details ────────────────────

  function initHashAutoOpen() {
    function openByHash() {
      var hash = location.hash.slice(1);
      if (!hash) return;
      var target = document.getElementById(hash);
      if (!target) return;
      var el = target;
      while (el && el !== document.body) {
        if (el.tagName === 'DETAILS' && !el.open) el.open = true;
        el = el.parentElement;
      }
      if (target.tagName === 'DETAILS' && !target.open) target.open = true;
    }
    window.addEventListener('hashchange', openByHash);
    // On initial load:
    openByHash();
  }

  // ── Feature M: Before/After badges on pre blocks ─────────────────────────

  function initBeforeAfterBadges() {
    document.querySelectorAll('pre').forEach(function(pre) {
      var heading = pre.previousElementSibling;
      var depth = 0;
      // Walk back up to 3 siblings to find heading
      while (heading && depth < 3 && !['H3', 'H4', 'P', 'STRONG'].includes(heading.tagName)) {
        heading = heading.previousElementSibling;
        depth++;
      }
      if (!heading) return;
      var text = heading.textContent || '';
      var badge = null;
      if (/수정 전|Before|BEFORE|변경 전/i.test(text)) {
        badge = { label: '수정 전', color: '#dc2626' };
      } else if (/수정 후|After|AFTER|변경 후/i.test(text)) {
        badge = { label: '수정 후', color: '#16a34a' };
      }
      if (!badge) return;

      pre.style.position = 'relative';
      var b = document.createElement('span');
      b.className = 'pre-badge';
      b.textContent = badge.label;
      b.style.cssText = [
        'position:absolute', 'top:0', 'left:0',
        'padding:3px 10px', 'font-size:10px', 'font-weight:700',
        'letter-spacing:0.06em', 'border-radius:0 0 6px 0',
        'background:' + badge.color, 'color:#fff',
        'font-family:inherit', 'z-index:1'
      ].join(';');
      pre.appendChild(b);
    });
  }

  // ── Boot ──────────────────────────────────────────────────────────────────

  document.addEventListener('DOMContentLoaded', function () {
    initSeverityFilter();
    initCollapsibleSections();
    initActionChecklist();
    initCopyButtons();
    initLineRefTitles();
    initTableOverflow();
    initDegradedWarning();
    initScrollSpy();
    initTocToggle();
    initSmoothTocScroll();
    initBackToTop();
    initHashAutoOpen();
    initBeforeAfterBadges();
  });

})();
