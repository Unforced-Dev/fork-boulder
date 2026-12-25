// Results and the book of collapses, drawn from book.json. window.renderBook(openRun)
window.renderBook = async openRun => {
  const B = await fetch('book.json').then(r => r.json()), root = document.getElementById('book');
  const el = (t, a = {}, ...k) => { const e = document.createElement(t); for (const [n, v] of Object.entries(a)) n == 'class' ? e.className = v : n == 'style' ? e.style.cssText = v : n.startsWith('on') ? e[n] = v : e.setAttribute(n, v); e.append(...k); return e };
  const sec = (red, ...k) => { const i = el('div', { class: 'in' }, ...k), s = el('section', { class: 'band' + (red ? ' red' : '') }, i); root.append(s); return i };
  const see = (id, t) => el('button', { onclick: () => { openRun(id); document.getElementById('stage').scrollIntoView({ behavior: matchMedia('(prefers-reduced-motion:reduce)').matches ? 'auto' : 'smooth' }) } }, t);
  // ranking
  const tip = el('p', { class: 'tip', role: 'status' }, B.rankNote);
  sec(false, el('h2', {}, B.headline), el('p', { class: 'lede' }, B.lede), el('div', { class: 'rank' }, ...B.rank.map(r => el('div', { class: 'rk', tabindex: 0, onmouseenter: () => tip.textContent = r.hover, onfocus: () => tip.textContent = r.hover, onmouseleave: () => tip.textContent = B.rankNote },
    el('div', {}, el('b', {}, r.name), el('span', {}, r.idea)), el('div', { class: 'tr' }, el('i', { style: `width:${r.score}%` })), el('div', { class: 'nm' }, el('b', {}, r.score.toFixed(1)), el('span', {}, `${r.surv}% survived`))))), tip);
  // the merger
  if (B.union) { const U = B.union; sec(true, el('h2', {}, U.title), ...U.text.map(t => el('p', { class: 'lede' }, t)), el('div', { class: 'scroll' }, el('table', { class: 'duel' }, el('thead', {}, el('tr', {}, ...U.head.map(c => el('th', {}, c)))), el('tbody', {}, ...U.rows.map(r => el('tr', {}, ...r.map((c, i) => el(i ? 'td' : 'th', {}, c))))))), el('p', { class: 'lede' }, U.after), ...(U.run ? [see(U.run, U.button)] : [])); }
  // matrix
  const lo = B.matrix.lo, hi = B.matrix.hi, shade = v => Math.round(6 + 78 * Math.max(0, Math.min(1, (hi - v) / (hi - lo))));
  sec(false, el('h2', {}, B.matrix.title), el('p', { class: 'lede' }, B.matrix.note), el('div', { class: 'scroll' }, el('table', { class: 'heat' }, el('thead', {}, el('tr', {}, el('th', {}, ''), ...B.matrix.cols.map(c => el('th', {}, c)))),
    el('tbody', {}, ...B.matrix.rows.map(r => el('tr', {}, el('th', {}, r.name), ...r.v.map((v, i) => { const p = shade(v); return el('td', { title: `${r.name}, ${B.matrix.cols[i]}: ${v.toFixed(1)}`, class: p > 48 ? 'hot' : '', style: `--p:${p}%` }, v.toFixed(0)) })))))));
  // book
  sec(true, el('h2', {}, 'The book of collapses'), el('p', { class: 'lede' }, B.bookNote), el('div', { class: 'chap' }, ...B.chapters.map(c => el('article', {}, el('h3', {}, c.title), el('p', { class: 'when' }, c.when), ...c.text.map(t => el('p', {}, t)), ...(c.run ? [see(c.run, c.button)] : [])))));
  sec(false, el('h2', {}, 'Why the winners won'), el('div', { class: 'cards' }, ...B.lessons.map(c => el('div', {}, el('h3', {}, c[0]), el('p', {}, c[1])))));
  sec(false, el('h2', {}, 'How far to trust this'), el('div', { class: 'cards' }, ...B.limits.map(c => el('div', {}, el('h3', {}, c[0]), el('p', {}, c[1])))), el('p', { class: 'lede' }, 'Laws, villains, simulator, results and lab notebook: ', el('a', { href: 'https://github.com/Unforced-Dev/fork-boulder' }, 'github.com/Unforced-Dev/fork-boulder')), el('p', { class: 'src' }, B.credits));
};
