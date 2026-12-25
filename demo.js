// A simulation of NewRig for the website. It never touches the visitor's PC.
// Apps, tweaks and texts are read from NewRig.ps1, icons.json and tr.json, so the demo always matches the real tool.
window.startDemo = async root => {
  const get = async file => { const r = await fetch(file); if (!r.ok) throw Error(file); return r.text() };
  const [code, iconText, trText] = await Promise.all(['NewRig.ps1', 'icons.json', 'tr.json'].map(get));
  const json = s => JSON.parse(s.replace(/^\uFEFF/, ''));
  const icons = json(iconText), turkish = json(trText);

  // ---- Read the lists from the script ----
  const S = "'((?:[^'\\r\\n]|'')*)'", un = s => s.replace(/''/g, "'");
  const all = (re, f) => [...code.matchAll(re)].map(f);
  const list = name => {
    const m = code.match(RegExp('^\\$' + name + " = ((?:'(?:[^']|'')*',?\\s*)+)", 'm'));
    return m ? [...m[1].matchAll(/'((?:[^']|'')*)'/g)].map(x => un(x[1])) : [];
  };
  const version = code.match(/^\$Version = '([^']+)'/m)[1];
  const apps = all(RegExp(`^ +App ${S} ${S} ${S}`, 'gm'), m => ({ group: un(m[1]), name: un(m[2]), id: m[3] }));
  const builtIns = all(RegExp(`^ +BuiltIn ${S} ${S}`, 'gm'), m => ({ name: un(m[1]), id: m[2] }));
  const openSource = new Set(list('OpenSource')), recommended = new Set(list('RecommendedTweaks'));
  const starts = all(RegExp(`^ +Tweak ${S} ${S} ${S}`, 'gm'), m => m);
  const tweaks = starts.map((m, i) => {
    const end = i + 1 < starts.length ? starts[i + 1].index : m.index + 1500;
    const risk = code.slice(m.index, end).match(RegExp(`\\) ([23]) ${S}`));
    return { group: un(m[1]), name: un(m[2]), about: un(m[3]), risk: risk ? +risk[1] : 1, note: risk ? un(risk[2]) : '' };
  });
  const toolIcon = {};
  all(/^ +(Btn\w+) = '(#\w+)', '([^']+)'/gm, m => { toolIcon[m[1]] = [m[2], m[3]] });
  if (apps.length < 50 || tweaks.length < 20) throw Error('NewRig.ps1 could not be read');

  // ---- Small helpers ----
  const still = matchMedia('(prefers-reduced-motion:reduce)').matches;
  const wait = ms => new Promise(r => setTimeout(r, ms));
  const L = s => document.documentElement.lang === 'tr' && turkish[s] || s;
  const fill = (s, ...v) => L(s).replace(/\{(\d)[^}]*\}/g, (_, n) => v[n]);
  const live = [];
  const el = (tag, cls, ...kids) => { const e = document.createElement(tag); if (cls) e.className = cls; if (tag === 'button') e.type = 'button'; e.append(...kids); return e };
  const words = (tag, cls, key) => { const e = el(tag, cls); live.push(() => { e.textContent = L(key) }); return e };
  const button = (key, cls, click) => { const b = words('button', cls, key); b.onclick = click; return b };
  const NS = 'http://www.w3.org/2000/svg';
  const ruler = document.createElementNS(NS, 'svg');
  ruler.setAttribute('style', 'position:absolute;width:0;height:0;visibility:hidden'); root.append(ruler);
  const drawing = (color, d) => {
    const s = document.createElementNS(NS, 'svg'), p = document.createElementNS(NS, 'path');
    p.setAttribute('d', d.replace(/^F1\s*/, '')); p.setAttribute('fill', color);
    ruler.append(p); const b = p.getBBox(); s.append(p);
    s.setAttribute('viewBox', `${b.x} ${b.y} ${b.width} ${b.height}`); s.setAttribute('class', 'ic'); s.setAttribute('aria-hidden', 'true');
    return s;
  };
  const icon = name => {
    const i = icons[name];
    if (!i) return el('b', 'ic', name[0]);
    if (i[0] !== 'png') return drawing(i[0], i[1]);
    const m = el('img', 'ic'); m.alt = ''; m.src = 'data:image/png;base64,' + i[1]; return m;
  };
  const bars = level => el('span', 'risk r' + level, el('i'), el('i'), el('i'));

  // ---- Start in the console, like the real thing ----
  const con = el('pre', 'con'); root.append(con);
  const say = (text, cls) => { con.append(el('span', cls, text)); con.scrollTop = 1e6 };
  root.classList.add('run');
  root.querySelector('.poster').hidden = true;
  say('PS C:\\WINDOWS\\system32> ');
  for (const c of 'irm https://newrig.dev/win | iex') { say(c, 'y'); if (!still) await wait(16) }
  await wait(350);
  const banner = code.match(/@'\r?\n([\s\S]*?)\r?\n'@ -ForegroundColor Cyan/);
  con.textContent = ''; say((banner ? banner[1] : 'NEWRIG') + '\n', 'c');
  say('  Fresh Windows, one command.\n'); say('  https://newrig.dev\n\n', 'd');
  const stamp = () => { say(`[${new Date().toTimeString().slice(0, 8)}] `, 'd') };
  stamp(); say(`NewRig ${version}\n`); await wait(300);
  stamp(); say('Starting the window. Keep this console open while you use NewRig.\n'); await wait(750);

  // ---- The window ----
  const installed = new Set(), on = new Set(), present = new Set(builtIns.map(a => a.id));
  let busy = false;
  const win = el('div', 'win'), body = el('div', 'body'), pages = {}, tabs = {};
  const show = name => { for (const k in pages) { pages[k].hidden = k !== name; tabs[k].setAttribute('aria-pressed', k === name) } };
  const tabBar = el('div', 'tabs');
  for (const name of ['Apps', 'Tweaks', 'Windows apps', 'Tools']) {
    tabBar.append(tabs[name] = button(name, 'tab', () => show(name)));
    body.append(pages[name] = el('div', 'page'));
  }
  const language = el('button', 'btn lang'); language.onclick = () => document.querySelector('#l').click();
  live.push(() => { language.textContent = document.documentElement.lang === 'tr' ? 'EN' : 'TR' });
  tabBar.append(language);
  const logo = root.ownerDocument.querySelector('.m').cloneNode(true); logo.setAttribute('class', 'mini');
  win.append(el('div', 'bar', logo, `NewRig ${version}`, el('span', 'tag', 'Demo')), tabBar, body);

  const toggleCard = (item, extra) => {
    const mark = el('span', 'mark', '\u2713'), c = el('button', 'card', icon(item.name), el('span', 'name', item.name), mark);
    if (extra) c.append(el('span', 'dot'));
    c.setAttribute('aria-pressed', 'false');
    return { item, c, mark, get picked() { return c.getAttribute('aria-pressed') === 'true' }, set picked(v) { c.setAttribute('aria-pressed', v) } };
  };

  // Apps
  const count = el('b', 'count'), search = el('input', 'find'), chips = el('div', 'chips'), appList = el('div', 'scroll');
  search.type = 'search'; let category = 'All';
  const cards = [], groups = {};
  const groupOf = (name, box, cls) => { const g = el('section', cls), w = el('div', 'wrap'); g.append(words('h4', '', name), w); box.append(g); return { g, w } };
  for (const a of apps) {
    const card = toggleCard(a, openSource.has(a.name)); cards.push(card);
    (groups[a.group] ||= groupOf(a.group, appList)).w.append(card.c);
    card.c.onclick = () => { card.picked = !card.picked; refresh() };
  }
  const box = (key, checked, change) => { const i = el('input'); i.type = 'checkbox'; i.checked = checked; i.onchange = change; return [el('label', 'check', i, words('span', '', key)), i] };
  const [shortcutRow] = box('Desktop shortcuts', true);
  const [onlyRow, only] = box('Installed on this PC', false, () => { if (only.checked) hide.checked = false; refresh() });
  const [hideRow, hide] = box('Hide installed apps', false, () => { if (hide.checked) only.checked = false; refresh() });
  function refresh() {
    const q = search.value.trim().toLowerCase(), seen = {};
    for (const x of cards) {
      const has = installed.has(x.item.id); x.mark.hidden = !has;
      if (hide.checked && has) x.picked = false;
      const visible = (q ? x.item.name.toLowerCase().includes(q) : category === 'All' || category === x.item.group) && !(only.checked && !has) && !(hide.checked && has);
      x.c.hidden = !visible; if (visible) seen[x.item.group] = 1;
    }
    for (const k in groups) groups[k].g.hidden = !seen[k];
    for (const chip of chips.children) chip.setAttribute('aria-pressed', !q && chip.dataset.k === category);
    count.textContent = fill('{0} selected', cards.filter(x => x.picked).length);
  }
  for (const k of ['All', ...Object.keys(groups)]) {
    const chip = button(k, 'chip', () => { category = k; search.value = ''; refresh(); appList.scrollTop = 0 }); chip.dataset.k = k; chips.append(chip);
  }
  search.oninput = refresh; live.push(() => { search.setAttribute('aria-label', L('Search:').replace(':', '')); search.placeholder = L('Search:').replace(':', '') }, refresh);
  const clear = set => () => { set.forEach(x => { x.picked = false }); refresh() };
  const names = s => s.slice(0, 12).map(x => x.item.name).join('\n') + (s.length > 12 ? `\n+${s.length - 12}` : '');
  const pickedOr = async (set, message) => { const s = set.filter(x => x.picked); if (!s.length) await ask(L(message), true); return s.length ? s : null };
  pages.Apps.append(el('div', 'cols',
    el('div', 'side', count,
      button('Install selected', 'btn pri job', async () => {
        const s = await pickedOr(cards, 'Select at least one app first.');
        if (s && await ask(`${L('These will be installed, and you accept their license terms:')}\n\n${names(s)}\n\n${L('Continue?')}`))
          work(s, 'Installing {0}', 'Finished: {0} succeeded, {1} failed.', x => { installed.add(x.item.id) }, 1700);
      }), shortcutRow,
      button('Uninstall selected', 'btn job', async () => {
        const s = await pickedOr(cards, 'Select at least one app first.');
        if (s && await ask(`${L('These will be removed from your PC:')}\n\n${names(s)}\n\n${L('Are you sure?')}`))
          work(s, 'Uninstalling {0}', 'Finished: {0} succeeded, {1} failed.', x => { installed.delete(x.item.id) }, 900);
      }),
      button('Clear selection', 'btn', clear(cards)),
      button('Update installed apps', 'btn job', async () => {
        if (await ask(L('All installed apps that winget recognizes will be updated, and you accept their license terms. Continue?'))) work([], 'Updating apps', () => L('Update finished.'), null, 2600);
      }), onlyRow, hideRow,
      el('p', 'legend', el('span', 'dot'), words('span', '', 'Open source: anyone can read the code'))),
    el('div', 'main', search, chips, appList)));

  // Tweaks
  const tweakList = el('div', 'scroll two'), rows = [], tweakGroups = {};
  for (const t of tweaks) {
    const i = el('input'), name = el('b'), text = el('span', 'txt', name, words('small', '', t.about));
    i.type = 'checkbox'; if (t.note) text.append(words('small', 'n' + t.risk, t.note));
    (tweakGroups[t.group] ||= groupOf(t.group, tweakList)).w.append(el('label', 'tweak', i, bars(t.risk), text));
    rows.push({ item: t, get picked() { return i.checked }, set picked(v) { i.checked = v } });
    live.push(() => { name.textContent = L(t.name) + (on.has(t.name) ? L('  (on)') : ''); name.classList.toggle('on', on.has(t.name)) });
  }
  const [restoreRow, restore] = box('Create a restore point first', true);
  pages.Tweaks.append(
    el('div', 'top', restoreRow, el('div', 'row',
      button('Select recommended', 'btn', () => rows.forEach(x => { if (recommended.has(x.item.name)) x.picked = true })),
      button('Clear selection', 'btn', clear(rows)),
      button('Apply selected', 'btn pri job', async () => {
        const s = await pickedOr(rows, 'Select at least one tweak first.'); if (!s) return;
        const risky = s.filter(x => x.item.risk === 3).map(x => `${L(x.item.name)}\n${L(x.item.note)}`);
        if (risky.length && !await ask(`${L('You picked risky tweaks:')}\n\n${risky.join('\n\n')}\n\n${L('Apply them anyway?')}`)) return;
        work(s, 'Applied: {0}', 'Finished: {0} applied, {1} failed.', x => { on.add(x.item.name) }, 220, restore.checked && 'Creating restore point');
      }),
      button('Undo selected', 'btn job', async () => {
        const s = await pickedOr(rows, 'Select the tweaks you want to undo first.');
        if (s) work(s, 'Undone: {0}', 'Finished: {0} undone, {1} failed.', x => { on.delete(x.item.name) }, 220);
      }))),
    el('div', 'legend risks', bars(1), words('span', '', 'Safe'), bars(2), words('span', '', 'Has a side effect'), bars(3), words('span', '', 'Can cost you something')),
    tweakList);

  // Windows apps
  const winCards = builtIns.map(a => { const x = toggleCard(a); x.c.onclick = () => { x.picked = !x.picked }; live.push(() => { x.mark.hidden = !present.has(a.id) }); return x });
  pages['Windows apps'].append(
    el('div', 'top', words('span', 'legend', 'Apps that come with Windows. A check mark means it is on this PC. You can get them back from the Microsoft Store.'), el('div', 'row',
      button('Clear selection', 'btn', clear(winCards)),
      button('Remove selected', 'btn pri job', async () => {
        const s = await pickedOr(winCards, 'Select at least one app first.');
        if (s && await ask(`${L('These will be removed from your PC:')}\n\n${names(s)}\n\n${L('Are you sure?')}`))
          work(s, 'Removing {0}', 'Finished: {0} removed, {1} failed.', x => { present.delete(x.item.id) }, 700);
      }))),
    el('div', 'scroll', el('div', 'wrap', ...winCards.map(x => x.c))));

  // Tools
  const tool = (id, key, status, done, question) => {
    const b = el('button', 'btn tool job', ...(toolIcon[id] ? [drawing(...toolIcon[id])] : []), words('span', '', key));
    b.onclick = async () => { if (!question || await ask(L(question))) work([], status, typeof done === 'string' ? () => L(done) : done, null, 1800) };
    return b;
  };
  const dns = 'This replaces the DNS settings of your active connections. Continue?';
  const undoAll = tool('BtnUndoAll', 'Undo all tweaks');
  undoAll.onclick = async () => {
    if (!on.size) return void ask(L('Nothing to undo. NewRig has not changed any settings.'), true);
    if (await ask(L('Every setting NewRig changed goes back to how it was. Continue?')))
      work(rows.filter(x => on.has(x.item.name)), 'Undone: {0}', 'Finished: {0} undone, {1} failed.', x => { on.delete(x.item.name) }, 150);
  };
  pages.Tools.append(el('div', 'scroll tools',
    tool('BtnClean', 'Clean temporary files', 'Cleaning temporary files', () => fill('{0} files deleted, {1:N1} MB freed. Files in use were skipped.', 1284, '962.4'), 'Temporary files older than 1 day will be permanently deleted. Continue?'),
    tool('BtnDns', 'Clear DNS cache', 'Working', 'DNS cache cleared.'),
    tool('BtnSfc', 'Scan and repair system files', 'Scanning system files', () => fill('Scan finished (exit code {0}). Details: C:\\Windows\\Logs\\CBS\\CBS.log', 0)),
    tool('BtnExplorer', 'Restart File Explorer', 'Working', 'File Explorer restarted.', 'Open folder windows will close. Continue?'),
    undoAll,
    tool('BtnRestorePoint', 'Create a restore point', 'Creating restore point', 'Restore point created.'),
    words('h4', '', 'DNS server'),
    tool('BtnDnsCloudflare', 'Cloudflare (1.1.1.1)', 'Working', () => fill('DNS set to: {0}', 'Cloudflare'), dns),
    tool('BtnDnsGoogle', 'Google (8.8.8.8)', 'Working', () => fill('DNS set to: {0}', 'Google'), dns),
    tool('BtnDnsAuto', 'Automatic (default)', 'Working', () => fill('DNS set to: {0}', L('Automatic')), dns)));

  // Progress
  const status = el('b'), number = el('span', 'num'), line = el('i'), slot = el('span', 'slot'), log = el('pre', 'log');
  log.hidden = true;
  const close = button('Close', 'btn', () => { card.hidden = true; log.hidden = true });
  const card = el('div', 'prog', slot, el('div', 'mid', el('div', 'st', status, number), el('div', 'line', line)),
    button('Details', 'btn', () => { log.hidden = !log.hidden; log.scrollTop = 1e6 }), close);
  // Shown after the first finished job: how to get the real NewRig
  const site = s => document.documentElement.lang === 'tr' && (window.STRINGS || {})[s] || s;
  const pitch = el('span'), copy = el('button', 'btn pri'), offer = el('div', 'cta', pitch, copy);
  let copied = 0;
  live.push(() => { pitch.textContent = site('Like it? Run the real one on your PC.'); copy.textContent = site(copied ? 'Copied' : 'Copy the command') });
  copy.onclick = () => { document.querySelector('#k').click(); copied++; update(); setTimeout(() => { copied--; update() }, 1600) };
  offer.hidden = true;
  card.hidden = true; status.setAttribute('role', 'status'); win.append(card, log, offer);
  const note = text => { log.append(`[${new Date().toTimeString().slice(0, 8)}] ${text}\n`); log.scrollTop = 1e6 };

  async function work(set, doing, finished, change, pace, first) {
    if (busy) return; busy = true;
    const jobs = win.querySelectorAll('.job'); jobs.forEach(b => { b.disabled = true });
    card.hidden = false; close.hidden = true; slot.replaceChildren(); number.textContent = ''; line.style.width = '0';
    if (first) { status.textContent = L(first); note(L(first)); await wait(900) }
    if (!set.length) {
      status.textContent = L(doing); note(L(doing)); await wait(100);
      line.style.transitionDuration = pace + 'ms'; line.style.width = '100%'; await wait(pace);
    }
    for (const [i, x] of set.entries()) {
      const text = fill(doing, L(x.item.name)), time = pace * (.7 + Math.random() * .6);
      status.textContent = text; number.textContent = `${i + 1} / ${set.length}`; note(text);
      slot.replaceChildren(...(x.item.id ? [icon(x.item.name)] : []));
      await wait(20); line.style.transitionDuration = time + 'ms'; line.style.width = (i + 1) / set.length * 100 + '%'; await wait(time);
      change(x); x.picked = false; update();
    }
    const end = typeof finished === 'function' ? finished() : fill(finished, set.length, 0);
    status.textContent = end; number.textContent = ''; slot.replaceChildren(); note(end);
    jobs.forEach(b => { b.disabled = false }); close.hidden = false; offer.hidden = false; busy = false;
  }

  // Message box
  function ask(text, info) {
    return new Promise(done => {
      const from = document.activeElement, tr = document.documentElement.lang === 'tr';
      const end = v => { shade.remove(); from && from.focus({ preventScroll: true }); done(v) };
      const yes = el('button', 'btn pri', info ? (tr ? 'Tamam' : 'OK') : tr ? 'Evet' : 'Yes'), no = el('button', 'btn', tr ? 'Hay\u0131r' : 'No');
      const message = el('p', '', text), shade = el('div', 'shade', el('div', 'msg', message, el('div', 'row', yes, ...(info ? [] : [no]))));
      shade.setAttribute('role', 'alertdialog'); shade.setAttribute('aria-label', 'NewRig');
      yes.onclick = () => end(true); no.onclick = () => end(false); shade.onkeydown = e => { if (e.key === 'Escape') end(false) };
      win.append(shade); yes.focus({ preventScroll: true });
    });
  }

  const update = () => live.forEach(f => f());
  addEventListener('lang', update); show('Apps'); update();
  root.append(win); ruler.remove();
};
