(function () {
  var React = window.React, h = React.createElement;
  var ICONS = __ICONS__;
  var SPRITES = __SPRITES__;
  var PAL = __PAL__;
  var CAT = { music: { word: 'Music', sprite: 'disc', rgb: [255, 143, 203] }, comedy: { word: 'Comedy', sprite: 'mic', rgb: [255, 223, 117] }, festival: { word: 'Festival', sprite: 'tent', rgb: [143, 224, 196] }, theatre: { word: 'Theatre', sprite: 'mask', rgb: [245, 130, 110] } };
  function cx() { return Array.prototype.filter.call(arguments, Boolean).join(' '); }
  function seedOf(s) { var n = 2166136261; s = String(s || ''); for (var i = 0; i < s.length; i++) { n ^= s.charCodeAt(i); n = Math.imul(n, 16777619); } return n >>> 0; }
  function rng(n) { return function () { n = Math.imul(n ^ (n >>> 15), 2246822519) + 0x6D2B79F5 | 0; return ((n ^ (n >>> 13)) >>> 0) / 4294967296; }; }
  function keyed(a) { return React.Children.toArray(a); }

  function Icon(p) {
    var s = p.size || 24;
    return h('svg', { className: 'wb-icon', viewBox: '0 0 24 24', width: s, height: s, shapeRendering: 'crispEdges', role: p.label ? 'img' : undefined, 'aria-label': p.label, 'aria-hidden': p.label ? undefined : true }, h('path', { d: ICONS[p.name] || ICONS.close, fill: 'currentColor' }));
  }
  function Sprite(p) {
    var s = p.size || 32, rows = SPRITES[p.name] || SPRITES.band, r = [];
    rows.forEach(function (row, y) { for (var x = 0; x < 16;) { var c = row[x], e = x + 1; while (e < 16 && row[e] === c) e++; if (c !== '.') r.push(h('rect', { key: x + '-' + y, x: x, y: y, width: e - x, height: 1, fill: PAL[c] })); x = e; } });
    return h('svg', { className: 'wb-sprite', viewBox: '0 0 16 16', width: s, height: s, shapeRendering: 'crispEdges', role: p.label ? 'img' : undefined, 'aria-label': p.label, 'aria-hidden': p.label ? undefined : true }, r);
  }

  function Button(p) {
    return h('button', { type: 'button', disabled: p.disabled, onClick: p.onClick, className: cx('wb-btn', 'wb-btn--' + (p.variant || 'default'), p.block && 'wb-btn--block', p.pressed && 'is-pressed') },
      p.icon && h(Icon, { name: p.icon, size: 24 }), h('span', null, p.children));
  }
  function IconButton(p) {
    return h('button', { type: 'button', disabled: p.disabled, 'aria-label': p.label, 'aria-pressed': p.on, onClick: p.onClick, className: cx('wb-btn wb-btn--icon', 'wb-btn--' + (p.variant || 'default'), (p.pressed || p.on) && 'is-pressed', p.icon === 'heart' && p.on && 'is-liked') }, h(Icon, { name: p.icon === 'heart' && p.on ? 'heart-full' : p.icon, size: 24 }));
  }
  function Segmented(p) {
    var st = React.useState(p.value), v = st[0];
    return h('div', { className: 'wb-seg', role: 'radiogroup', 'aria-label': p.label }, p.options.map(function (o) {
      var id = o.id || o, on = v === id;
      return h('button', { key: id, type: 'button', role: 'radio', 'aria-checked': on, 'aria-label': o.icon ? o.label || id : undefined, className: cx('wb-seg__b', on && 'is-on'), onClick: function () { st[1](id); p.onChange && p.onChange(id); } }, o.icon ? h(Icon, { name: o.icon }) : (o.label || id));
    }));
  }
  function Toggle(p) {
    var st = React.useState(!!p.on), on = st[0];
    return h('button', { type: 'button', role: 'switch', 'aria-checked': on, 'aria-label': p.children ? undefined : p.label, className: cx('wb-toggle', on && 'is-on'), onClick: function () { st[1](!on); p.onChange && p.onChange(!on); } },
      h('span', { className: 'wb-toggle__box' }, h('span', { className: 'wb-toggle__cap' }, on ? 'ON' : 'OFF'), h('span', { className: 'wb-toggle__led' })), p.children && h('span', { className: 'wb-toggle__t' }, p.children));
  }
  function Checkbox(p) {
    var st = React.useState(!!p.checked), on = st[0];
    return h('button', { type: 'button', role: 'checkbox', 'aria-checked': on, className: 'wb-check', onClick: function () { st[1](!on); p.onChange && p.onChange(!on); } },
      h('span', { className: 'wb-check__box' }, on && h(Icon, { name: 'check', size: 24 })), h('span', null, p.children));
  }
  function Chip(p) {
    var c = p.category && CAT[p.category];
    return h('button', { type: 'button', 'aria-pressed': !!p.selected, onClick: p.onClick, className: cx('wb-chip', p.selected && 'is-on') }, c && h('span', { className: 'wb-chip__sw wb-cat--' + p.category }), h('span', null, p.children || (c && c.word)));
  }
  function Field(p) {
    var id = React.useId();
    if (p.variant === 'area') return h('div', { className: cx('wb-line', p.error && 'is-err') }, h('label', { htmlFor: id, className: 'wb-line__l' }, p.label), h('textarea', { id: id, className: 'wb-field__in wb-field__area', rows: p.rows || 3, defaultValue: p.value, placeholder: p.placeholder }), (p.error || p.hint) && h('div', { className: 'wb-hint' }, p.error || p.hint));
    var input = h('input', { id: id, className: 'wb-field__in', type: p.type || 'text', defaultValue: p.value, placeholder: p.placeholder, disabled: p.disabled, 'aria-invalid': p.error ? true : undefined });
    if (p.variant === 'box') return h('div', { className: cx('wb-box', p.error && 'is-err') }, p.label && h('label', { htmlFor: id, className: 'wb-box__l' }, p.label), h('div', { className: 'wb-box__w' }, p.icon && h(Icon, { name: p.icon }), input), (p.error || p.hint) && h('div', { className: 'wb-hint' }, p.error || p.hint));
    return h('div', { className: cx('wb-line', p.error && 'is-err') }, h('label', { htmlFor: id, className: 'wb-line__l' }, p.label), h('div', { className: 'wb-line__w' }, input, (p.error || p.hint) && h('div', { className: 'wb-hint' }, p.error || p.hint)));
  }

  function Window(p) {
    var t = p.tone || 'ink';
    return h('section', { className: cx('wb-win', p.className), 'aria-label': p.title },
      p.title && h('header', { className: 'wb-win__bar wb-win__bar--' + t }, h('i', { className: 'wb-groove' }), h('h3', null, p.title), h('i', { className: 'wb-groove' }), p.onClose && h('button', { type: 'button', className: 'wb-win__x', 'aria-label': 'Close', onClick: p.onClose }, h(Icon, { name: 'close', size: 24 }))),
      h('div', { className: cx('wb-win__in', p.flush && 'is-flush') }, p.children), p.footer && h('footer', { className: 'wb-win__ft' }, p.footer));
  }
  function AppBar(p) {
    return h('header', { className: 'wb-appbar' }, h('div', { className: 'wb-appbar__s' }, p.left), h('i', { className: 'wb-groove' }), h('h1', p.title ? null : { className: 'wb-appbar__mark' }, p.title || 'wristband'), h('i', { className: 'wb-groove' }), h('div', { className: 'wb-appbar__s' }, p.right));
  }
  function Dialog(p) {
    return h('div', { className: 'wb-dialog', role: 'alertdialog', 'aria-label': p.title }, h(Window, { title: p.title, tone: 'active', onClose: p.onClose }, h('div', { className: 'wb-dialog__b' }, p.sprite && h(Sprite, { name: p.sprite, size: 48 }), h('div', null, p.children)), h('div', { className: 'wb-dialog__a' }, keyed(p.actions))));
  }
  function TabBar(p) {
    var st = React.useState(p.active), a = st[0], items = p.items || [{ id: 'home', label: 'Home', sprite: 'home' }, { id: 'explore', label: 'Explore', sprite: 'lens' }, { id: 'you', label: 'You', sprite: 'pass' }];
    return h('nav', { className: 'wb-tabs' }, h('div', { className: cx('wb-tabs__log', p.quiet && 'is-quiet') }, h(Button, { variant: p.quiet ? 'default' : 'primary', icon: 'plus', onClick: p.onLog }, 'Log')), items.map(function (i) {
      return h('button', { key: i.id, type: 'button', 'aria-current': a === i.id ? 'page' : undefined, className: cx('wb-tab', a === i.id && 'is-on'), onClick: function () { st[1](i.id); p.onChange && p.onChange(i.id); } }, h(Sprite, { name: i.sprite, size: 32 }), h('span', null, i.label));
    }), p.clock && h('div', { className: 'wb-clock' }, p.clock.map(function (l, n) { return h('span', { key: n }, l); })));
  }
  function ListRow(p) {
    return h('button', { type: 'button', onClick: p.onClick, 'aria-current': p.selected ? true : undefined, className: cx('wb-row', p.selected && 'is-on') }, p.leading, h('span', { className: 'wb-row__m' }, h('b', null, p.title), p.sub && h('small', null, p.sub)), p.value != null && h('span', { className: 'wb-row__v' }, p.value), p.chevron && h(Icon, { name: 'chevron-right', size: 24 }));
  }
  function ScrollPane(p) {
    var ref = React.useRef(null), st = React.useState({ t: 0, s: 1 }), m = st[0];
    function sync() { var e = ref.current; if (e) st[1]({ t: e.scrollTop / e.scrollHeight, s: Math.min(1, e.clientHeight / e.scrollHeight) }); }
    React.useEffect(function () { sync(); if (document.fonts) document.fonts.ready.then(sync); }, []);
    function by(n) { return function () { ref.current.scrollTop += n; }; }
    return h('div', { className: 'wb-scroll', style: { height: p.height || 200 } }, h('div', { ref: ref, className: 'wb-scroll__v', onScroll: sync, tabIndex: 0, role: 'region', 'aria-label': p.label }, p.children),
      h('div', { className: 'wb-scroll__t', 'aria-hidden': true }, h('button', { tabIndex: -1, type: 'button', onClick: by(-48) }, '▲'), h('div', { className: 'wb-scroll__r' }, h('i', { style: { top: m.t * 100 + '%', height: m.s * 100 + '%' } })), h('button', { tabIndex: -1, type: 'button', onClick: by(48) }, '▼')));
  }

  var STAR = ['.....KK.....', '.....KK.....', '....K##K....', '....K##K....', 'KKKKK##KKKKK', 'K##########K', '.K########K.', '..K######K..', '..K######K..', '.K###KK###K.', '.K##K..K##K.', '.KKK....KKK.'];
  function Star(p) {
    var r = [];
    STAR.forEach(function (row, y) { for (var x = 0; x < 12; x++) { var c = row[x]; if (c === '.') continue; r.push(h('rect', { key: x + '_' + y, x: x, y: y, width: 1, height: 1, className: c === 'K' ? 'wb-star__k' : (x < p.fill * 12 ? 'wb-star__f' : 'wb-star__e') })); } });
    return h('svg', { viewBox: '0 0 12 12', width: p.size, height: p.size, shapeRendering: 'crispEdges', 'aria-hidden': true }, r);
  }
  function StarRating(p) {
    var st = React.useState(p.value || 0), v = st[0], s = p.size || 24, edit = !!p.editable;
    function set(n) { n = Math.max(0, Math.min(5, n)); st[1](n); p.onChange && p.onChange(n); }
    var a = edit ? { role: 'slider', tabIndex: 0, 'aria-label': p.label || 'Your rating', 'aria-valuemin': 0, 'aria-valuemax': 5, 'aria-valuenow': v, 'aria-valuetext': v + ' of 5 stars', onKeyDown: function (e) { if (e.key === 'ArrowRight' || e.key === 'ArrowUp') { set(v + 0.5); e.preventDefault(); } if (e.key === 'ArrowLeft' || e.key === 'ArrowDown') { set(v - 0.5); e.preventDefault(); } } } : { role: 'img', 'aria-label': v + ' of 5 stars' };
    return h('span', Object.assign({ className: cx('wb-stars', edit && 'is-edit') }, a), [0, 1, 2, 3, 4].map(function (i) {
      return h('span', { key: i, onClick: edit ? function (e) { var b = e.currentTarget.getBoundingClientRect(); set(i + (e.clientX - b.left < b.width / 2 ? 0.5 : 1)); } : undefined }, h(Star, { size: s, fill: Math.max(0, Math.min(1, v - i)) }));
    }));
  }
  function RatingBars(p) {
    var max = Math.max.apply(null, p.counts), tot = p.counts.reduce(function (a, b) { return a + b; }, 0);
    return h('div', { className: 'wb-bars', role: 'img', 'aria-label': p.average + ' average from ' + tot + ' ratings' }, h('div', { className: 'wb-bars__n' }, h('b', null, p.average), h('small', null, tot + ' ratings')), h('div', { className: 'wb-bars__c' }, p.counts.map(function (c, i) { return h('i', { key: i, className: c === max ? 'is-max' : undefined, style: { height: Math.max(4, Math.round(c / max * 16) * 4) } }); })), h('div', { className: 'wb-bars__x' }, h('span', null, 'half a star'), h('span', null, 'five')));
  }

  function Band(p) {
    var word = (CAT[p.category] || CAT.music).word, lg = p.size === 'lg', act = p.act || '', n = act.length, f = lg ? (n <= 13 ? 'l' : 'm') : 's';
    return h('article', { className: cx('wb-band', 'wb-cat--' + (p.category || 'music'), lg && 'wb-band--lg', p.going && 'is-going', p.loose && 'is-loose'), 'aria-label': act + ', ' + p.venue + ', ' + p.date + (p.rating ? ', ' + p.rating + ' of 5 stars' : '') },
      h('div', { className: 'wb-band__tab' }, h('span', null, p.serial || '0001')),
      h('div', { className: 'wb-band__b' }, h('div', { className: 'wb-band__n wb-band__n--' + f }, act), lg ? h('div', { className: 'wb-band__m' }, h('span', null, p.venue), h('span', null, p.date)) : h('div', { className: 'wb-band__m' }, h('span', null, p.venue), h('span', null, p.date + ' · ' + word))),
      h('div', { className: 'wb-band__r' }, p.going ? h('b', null, 'GOING') : p.rating ? h('b', null, p.rating.toFixed(1)) : null, lg && h('small', null, word)),
      h('div', { className: 'wb-band__h', 'aria-hidden': true }));
  }
  function BandStack(p) {
    return h('div', { className: 'wb-arm' }, p.bands.map(function (b, i) { return h('div', { key: i, className: 'wb-arm__b' }, h(Band, b)); }), h('div', { className: 'wb-arm__e', 'aria-hidden': true }));
  }
  function faceOf(handle, face) { var sd = seedOf(handle + (face ? '#' + face : '')); return { seed: sd, cat: ['music', 'comedy', 'festival', 'theatre'][sd % 4] }; }
  function Avatar(p) {
    var s = p.size || 32, f = faceOf(p.handle, p.face), r = rng(f.seed), c = [];
    for (var y = 0; y < 8; y++) for (var x = 0; x < 4; x++) if (r() > 0.5) { c.push(h('rect', { key: x + '.' + y, x: x, y: y, width: 1, height: 1 })); c.push(h('rect', { key: 'm' + x + '.' + y, x: 7 - x, y: y, width: 1, height: 1 })); }
    return h('span', { className: 'wb-av wb-cat--' + f.cat, role: 'img', 'aria-label': p.handle, style: { width: s, height: s } }, h('svg', { viewBox: '-1 -1 10 10', shapeRendering: 'crispEdges', 'aria-hidden': true }, c));
  }
  function FacePicker(p) {
    var st = React.useState(p.value || 0), v = st[0];
    return h('div', { className: 'wb-faces', role: 'radiogroup', 'aria-label': p.label || 'Your face' }, [0, 1, 2, 3, 4, 5].map(function (n) { return h('button', { key: n, type: 'button', role: 'radio', 'aria-checked': v === n, 'aria-label': 'Face ' + (n + 1), className: cx('wb-faces__b', v === n && 'is-on'), onClick: function () { st[1](n); p.onChange && p.onChange(n); } }, h(Avatar, { handle: p.handle, face: n, size: 40 })); }));
  }
  function Pass(p) {
    var sm = p.size === 'sm', f = faceOf(p.handle, p.face), r = rng(f.seed ^ 77), bars = [], x = 0; while (x < 60) { var w = 1 + (r() * 3 | 0); bars.push(h('rect', { key: x, x: x, y: 0, width: Math.min(w, 60 - x), height: 8 })); x += w + 1 + (r() * 2 | 0); }
    function line(label, value, cls) { return p.editable ? h('label', { className: 'wb-pass__f ' + cls }, h('span', null, label), h('input', { className: 'wb-field__in', defaultValue: value })) : h(cls === 'is-name' ? 'h4' : 'p', { className: cls }, value); }
    return h('article', { className: cx('wb-pass', 'wb-cat--' + f.cat, sm && 'wb-pass--sm'), 'aria-label': 'Pass: ' + p.name + ', ' + p.handle }, h('i', { className: 'wb-pass__strap', 'aria-hidden': true }),
      h('div', { className: 'wb-pass__card' }, h('div', { className: 'wb-pass__top' }, h('i', { 'aria-hidden': true })), h('div', { className: 'wb-pass__face' }, h(Avatar, { handle: p.handle, face: p.face, size: sm ? 80 : 120 })),
        h('div', { className: 'wb-pass__id' }, line('Name', p.name, 'is-name'), p.editable ? h('div', { className: 'wb-pass__two' }, line('Handle', p.handle, 'is-small'), line('City', p.home, 'is-small')) : line('', p.handle + ' · ' + p.home, 'is-small')),
        h('div', { className: 'wb-pass__ft' }, h('svg', { viewBox: '0 0 60 8', shapeRendering: 'crispEdges', preserveAspectRatio: 'none', 'aria-hidden': true }, bars), h('span', null, 'No. ' + (p.serial || '000001')))));
  }
  function Stats(p) { return h('dl', { className: cx('wb-stats', p.stacked && 'is-stacked') }, p.items.map(function (s) { return h('div', { key: s[1] }, h('dd', null, s[0]), h('dt', null, s[1])); })); }
  function Slip(p) { return h('section', { className: 'wb-slip', 'aria-label': p.label || 'Fill in your band' }, h(Band, Object.assign({}, p.band, { size: 'lg' })), h('div', { className: 'wb-slip__tear', 'aria-hidden': true }), h('div', { className: 'wb-slip__in' }, p.children)); }
  function Sheet(p) { return h('div', { className: 'wb-sheet' }, h('div', { className: 'wb-sheet__scrim', 'aria-hidden': true }), h('div', { className: 'wb-sheet__w', role: 'dialog', 'aria-modal': true, 'aria-label': p.title }, h(Window, { title: p.title, tone: 'active', flush: true, onClose: p.onClose, footer: p.footer }, p.children))); }
  function NightCard(p) {
    return h('article', { className: 'wb-night' }, h('header', null, h(Avatar, { handle: p.handle, face: p.face }), h('div', null, h('b', null, p.name + ' went to'), h('small', null, p.handle + ' · ' + p.when)), h(IconButton, { icon: 'heart', label: p.liked ? 'Liked' : 'Like', on: p.liked }), h(IconButton, { icon: 'message', label: 'Reply' })),
      h(Band, p.band), p.note && h('div', { className: 'wb-night__n' }, h('p', { className: 'wb-note' }, p.note), p.photo !== false && h('div', { className: 'wb-night__p' }, h(DitherPhoto, Object.assign({ height: 84, category: p.band.category, seed: p.band.act, alt: 'Photo from ' + p.band.act }, p.photo)))));
  }
  function AvatarRow(p) {
    var max = p.max || 4, l = p.handles.slice(0, max), more = (p.total || p.handles.length) - l.length;
    return h('span', { className: 'wb-avs' }, l.map(function (x) { return h(Avatar, { key: x, handle: x, size: p.size || 32 }); }), more > 0 && h('span', { className: 'wb-avs__m' }, '+' + more));
  }

  var SCENES = { music: ['stage', 'booth', 'amps', 'hands'], comedy: ['mic', 'stool', 'tables'], festival: ['field', 'wheel', 'mainstage'], theatre: ['curtain', 'masks', 'seats'] };
  var BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
  function sceneFn(name, W, H, seed) {
    var r = rng(seed), i, heads = [], beams = [], stars = [];
    for (i = 0; i < W / 9 + 2; i++) heads.push({ x: i * 9 + r() * 5 - 4, y: H * 0.86 + r() * H * 0.08, r: 5 + r() * 3, a: r() > 0.72 ? 10 + r() * 14 : 0 });
    for (i = 0; i < 5; i++) beams.push({ x: W * (0.1 + 0.2 * i), s: (r() - 0.5) * 1.3, w: 0.07 + r() * 0.07 });
    for (i = 0; i < 40; i++) stars.push([r() * W | 0, r() * H * 0.5 | 0]);
    function crowd(x, y) { for (var k = 0; k < heads.length; k++) { var q = heads[k], dx = x - q.x, dy = y - q.y; if (dx * dx + dy * dy < q.r * q.r) return true; if (dy > 0 && Math.abs(dx) < q.r + 2 + dy * 0.3) return true; if (q.a && Math.abs(dx - 5 - dy * -0.12) < 1.4 && dy < 2 && dy > -q.a) return true; } return false; }
    function fig(x, y, cx0, base, sc) { var dx = (x - cx0) / sc, dy = (base - y) / sc; if (dy < 0 || dy > 34) return false; if (Math.hypot(dx, dy - 30) < 3.6) return true; if (dy > 12 && dy < 26 && Math.abs(dx) < 4.6 - (dy - 12) * 0.06) return true; if (dy <= 12 && Math.abs(Math.abs(dx) - 2 - (12 - dy) * 0.12) < 1.7) return true; return dy > 19 && dy < 24 && dx > 0 && dx < 8 && Math.abs(dy - 24 + dx * 0.4) < 1.6; }
    var brick = function (x, y) { var row = Math.floor(y / 7); return y % 7 === 0 || (x + (row % 2) * 8) % 16 === 0; };
    if (name === 'booth') return function (x, y) {
      if (crowd(x, y)) return 0; var cx0 = W / 2, dx = Math.abs(x - cx0);
      if (y > H * 0.64 && y < H * 0.9 && dx < W * 0.27) { if (y < H * 0.64 + 3) return 0.95; return x % 6 < 2 && (y | 0) % 5 < 2 ? (((x / 6 | 0) * 7 + (y / 5 | 0) * 3 + seed) % 4 ? 0.55 : 1) : 0.04; }
      if (y > H * 0.57 && y <= H * 0.64 && Math.abs(dx - W * 0.15) < 11) return Math.abs(dx - W * 0.15) < 8 && y < H * 0.6 ? 0.9 : 0;
      if (fig(x, y, cx0, H * 0.82, 1.5)) return 0;
      var d = Math.hypot(x - cx0, y - H * 0.4), R = H * 0.6; if (d < R) return Math.floor(d / 6) % 2 ? 0.9 - d / R * 0.35 : 0.5 - d / R * 0.2; return 0.12 + (Math.floor(Math.atan2(y - H * 0.4, x - cx0) * 5 + 40) % 2) * 0.2;
    };
    if (name === 'amps') return function (x, y) {
      var fl = H * 0.84, gx = W * 0.3, gy = H * 0.72; var l = Math.max(0.1, 1 - Math.hypot((x - W * 0.55) / (W * 0.5), (y - H * 0.45) / (H * 0.6)) * 0.75);
      var nk = gx + (gy - y) * 0.22; if (y < gy && y > H * 0.2 && Math.abs(x - nk) < 1.6) return 0; if (y <= H * 0.2 && y > H * 0.12 && Math.abs(x - nk) < 4) return 0;
      var b1 = Math.hypot(x - gx, (y - gy) * 1.1), b2 = Math.hypot(x - gx - 4, (y - gy + 12) * 1.2); if (b1 < 11 || b2 < 8) return Math.hypot(x - gx - 1, y - gy + 5) < 3.4 ? 0 : (b1 < 10 || b2 < 7) ? 0.97 : 0;
      if (y > fl) return 0.5 * l; var cw = W / 4, u = x % cw, top = H * 0.14; if (y < top) return 0.1; var rh = (fl - top) / 2, v = (y - top) % rh; if (u < 2 || v < 2) return 0; if (v < 9) return v > 3 && v < 7 && u % 6 < 3 && u > 5 ? 1 : 0.12;
      var dd = Math.hypot(u - cw / 2 - 1, v - 9 - (rh - 9) / 2), R = Math.min(cw, rh - 9) * 0.42; if (dd < R * 0.3) return 0.1; if (dd < R) return (0.35 + (dd / R) * 0.35) * l; return dd < R + 1.5 ? 0.02 : ((x + y) % 2 ? 0.62 : 0.36) * l;
    };
    if (name === 'hands') { var conf = []; for (i = 0; i < W * H / 320; i++) conf.push([r() * W, r() * H * 0.62, r()]); return function (x, y) {
      if (crowd(x / 1.7, H * 0.86 + (y - H * 0.74) / 1.7)) return 0; for (var k = 0; k < conf.length; k++) { var q = conf[k]; if (x >= q[0] && x < q[0] + 3 && y >= q[1] && y < q[1] + 2) return q[2] > 0.4 ? 1 : 0; }
      var a = Math.atan2(y + H * 0.15, x - W / 2), d = Math.hypot((x - W / 2) / W, (y + H * 0.1) / H); return (Math.floor(a * 9 + 30) % 2 ? 0.78 : 0.5) - d * 0.28;
    }; }
    if (name === 'stool') return function (x, y) {
      var cx0 = W * 0.52, fl = H * 0.82, dx = x - cx0, st = fl - 30;
      if (y >= st && y < st + 3 && Math.abs(dx) < 11) return 0; if (y >= st + 3 && y < fl + 3) { var k = (y - st) * 0.14; if (Math.abs(Math.abs(dx) - 6 - k) < 1.1) return 0; if (Math.abs(y - st - 18) < 1 && Math.abs(dx) < 9) return 0; }
      if (dx > -6 && dx < 0 && y >= st - 9 && y < st) return y > st - 6 ? 1 : (dx < -4.6 || dx > -1.4 ? 1 : 0.4);
      var m = x - cx0 - 26; if (Math.abs(m) < 1.2 && y > H * 0.3 && y < fl) return 0; if (Math.hypot(m + 2, (y - H * 0.28) * 0.8) < 4) return 0; if (y >= fl - 1 && y < fl + 2 && Math.abs(m) < 9) return 0;
      var e = Math.hypot((x - cx0 - 8) / (W * 0.3), (y - fl) / (H * 0.12)); if (e < 1 && y > fl - H * 0.1) return 0.97; if (y > fl) return 0.14; if (Math.abs(x - cx0 - 8 + (fl - y) * 0.25) < 5 + y * W * 0.0019) return 0.66 - y / H * 0.16; return brick(x, y) ? 0.04 : 0.17;
    };
    if (name === 'tables') return function (x, y) {
      var st = H * 0.5; if (fig(x, y, W * 0.5, st, 0.95)) return 0;
      var g = 0; for (var k = 0; k < 5; k++) { var tx = W * (0.08 + k * 0.21), ty = H * (k % 2 ? 0.9 : 0.74), d = Math.hypot(x - tx, (y - ty + 8)); if (Math.abs(x - tx) < 2.5 && y > ty - 9 && y < ty - 2) return 1; if (Math.hypot((x - tx) / 15, (y - ty) / 3.4) < 1) return 0.85; if (Math.abs(x - tx) < 1.2 && y > ty && y < ty + 16) return 0; for (var q = -1; q < 2; q += 2) { if (Math.hypot(x - tx - q * 17, y - ty + 5) < 4.4 || (Math.abs(x - tx - q * 17) < 6 && y > ty && y < ty + 15)) return 0; } g = Math.max(g, 0.6 - d / 34); }
      if (y > st && y < st + 3) return 0.95; if (y > st) return 0.08 + Math.max(0, g); if (Math.abs(x - W / 2) < 7 + y * 0.5) return 0.8; var f = 0.5 + 0.5 * Math.sin(x / 2.6); return 0.08 + f * 0.26;
    };
    if (name === 'wheel') return function (x, y) {
      if (crowd(x, y)) return 0; var X = W * 0.36, Y = H * 0.44, R = H * 0.36, dx = x - X, dy = y - Y, d = Math.hypot(dx, dy), a = Math.atan2(dy, dx);
      for (var k = 0; k < 10; k++) { var t = k * Math.PI / 5 + 0.2, px0 = X + Math.cos(t) * R, py = Y + Math.sin(t) * R; if (Math.abs(x - px0) < 4 && y > py && y < py + 7) return y < py + 2 ? 0 : k % 2 ? 1 : 0.02; if (d < R && Math.abs(Math.sin(a - t)) * d < 0.8 && Math.cos(a - t) > 0) return 0; }
      if (Math.abs(d - R) < 1.2 || Math.abs(d - R * 0.82) < 0.7 || d < 3) return 0; if (dy > 0 && Math.abs(Math.abs(dx) - dy * 0.42) < 1.4 && y < H * 0.9) return 0;
      for (k = 0; k < 3; k++) { var bx = W * (0.68 + k * 0.12), top = H * (0.6 - (k % 2) * 0.1), w = Math.abs(x - bx); if (y > top && y < top + 10 && w < (y - top) * 0.9 + 1) return Math.floor((x - bx + 60) / 3) % 2 ? 1 : 0.1; if (y >= top + 10 && y < H * 0.86 && w < 9) return 0.06; }
      for (k = 0; k < stars.length; k++) if ((x | 0) === stars[k][0] && (y | 0) === stars[k][1]) return 1; return 0.14 + Math.pow(y / H, 1.4) * 0.8;
    };
    if (name === 'mainstage') return function (x, y) {
      if (crowd(x, y)) return 0; var c0 = W / 2, dx = Math.abs(x - c0), st = H * 0.7, hw = W * 0.28, arch = H * 0.16 + Math.pow(dx / hw, 2) * H * 0.16;
      if (dx < hw && y > arch && y < st) { if (y < arch + 4) return (x | 0) % 4 < 2 ? 0.95 : 0; if (fig(x, y, c0, st, 0.8) || fig(x, y, c0 - 18, st, 0.7) || fig(x, y, c0 + 18, st, 0.7)) return 0; return dx < hw * 0.55 && y < st - 8 ? ((x >> 2) + (y >> 2)) % 2 ? 1 : 0.72 : 0.36; }
      if (Math.abs(dx - hw - 6) < 5 && y > H * 0.2 && y < H * 0.8) return ((x + y) % 6 < 1 || (x - y + 600) % 6 < 1) ? 0.9 : 0.02; if (y >= st && y < H * 0.8 && dx < hw + 2) return 0.04; if (y >= H * 0.8) return 0.2;
      var a = Math.atan2(H * 0.25 - y, x - c0); if (y < H * 0.5 && Math.floor(a * 7 + 30) % 3 === 0) return 0.8; return 0.2 + y / H * 0.4;
    };
    if (name === 'masks') return function (x, y) {
      function mask(mx, my, happy) { var u = (x - mx) / (H * 0.21), v = (y - my) / (H * 0.27); if (v < -0.9 || Math.abs(u) > 1 - Math.max(0, v) * Math.max(0, v) * 0.55 || v > 1) return -1; var ex = Math.abs(u) - 0.42; if (Math.hypot(ex * 1.1, (v + 0.22) * 1.7) < 0.25) return 0; if (Math.abs(v + 0.62 - (happy ? -0.1 : 0.12) * Math.cos(u * 4)) < 0.05 && Math.abs(ex) < 0.26) return 0; var mo = happy ? 0.52 - u * u * 0.7 : 0.36 + u * u * 0.7; if (Math.abs(u) < 0.55 && Math.abs(v - mo) < 0.13 - Math.abs(u) * 0.1) return 0; return u > 0.45 ? 0.6 : 0.98; }
      var m = mask(W / 2 + H * 0.2, H * 0.56, false); var n = mask(W / 2 - H * 0.2, H * 0.42, true); if (n >= 0) return n; if (m >= 0) return m * 0.75; var f = 0.5 + 0.5 * Math.sin(x / 3.4 + Math.sin(y / 24) * 0.7), d = Math.hypot((x - W / 2) / (W * 0.5), (y - H / 2) / (H * 0.7)); return Math.max(0.02, (0.16 + f * 0.5) * (1.1 - d * 0.6));
    };
    if (name === 'seats') return function (x, y) {
      for (var k = 4; k >= 0; k--) { var y0 = H * (0.54 + k * 0.1) + Math.pow((x - W / 2) / W, 2) * H * -0.14, w = 8 + k * 3, u = ((x - W / 2) % w + w) % w, top = y0 + (Math.abs(u - w / 2) > w * 0.36 ? 2.5 : 0); if (y >= top) { if (k > 1 && (Math.floor((x - W / 2) / w) * 7 + k * 5 + seed) % 5 === 0 && y < top + 9) return 0; return u < 1.2 ? 0.02 : y < top + 2 ? 0.8 - k * 0.08 : 0.38 - k * 0.05; } if (k > 1 && (Math.floor((x - W / 2) / w) * 7 + k * 5 + seed) % 5 === 0 && Math.hypot(u - w / 2, y - top + 3) < w * 0.3) return 0; }
      var dx = Math.abs(x - W / 2), pw = W * 0.24; if (dx < pw && y > H * 0.12 && y < H * 0.5) { if (y < H * 0.17) return (x | 0) % 6 < 3 ? 0.9 : 0.5; if (y > H * 0.45) return 1; return dx > pw * 0.6 ? 0.3 + 0.35 * (0.5 + 0.5 * Math.sin(x / 1.9)) : 0.9; } if (dx < pw + 4 && y > H * 0.07 && y < H * 0.52) return 0.5; return 0.07 + (dx > W * 0.34 && y % 16 < 3 ? 0.28 : 0);
    };
    if (name === 'mic') return function (x, y) {
      var cx0 = W * 0.5, d = Math.hypot((x - cx0) / (W * 0.34), (y - H * 0.44) / (H * 0.52)), b = d < 1 ? 0.78 - d * 0.28 : Math.max(0.06, 0.3 - (d - 1) * 0.5);
      var row = Math.floor(y / 7), mort = y % 7 === 0 || (x + (row % 2) * 8) % 16 === 0; if (mort) b *= 0.55;
      var dx = x - cx0; if (y > H * 0.34 && y < H * 0.9 && Math.abs(dx) < 1.3) return 0; if (y >= H * 0.88 && y < H * 0.91 && Math.abs(dx) < 15) return 0;
      var my = H * 0.28; if (Math.hypot(dx * 1.15, y - my) < 10) return Math.hypot(dx + 3, y - my + 3) < 3.5 ? 1 : ((x + y) % 3 === 0 ? 0.35 : 0.04); if (y > my + 8 && y < my + 20 && Math.abs(dx) < 4) return 0.02;
      return y > H * 0.9 ? b * 0.35 : b;
    };
    if (name === 'field') return function (x, y) {
      if (crowd(x, y)) return 0; var d = Math.hypot(x - W * 0.68, y - H * 0.5); var hill = H * 0.66 + Math.sin(x / 23) * 5 + Math.sin(x / 9) * 1.5;
      for (var t = 0; t < 3; t++) { var tx = W * (0.16 + t * 0.2), th = H * (0.26 + (t % 2) * 0.08), top = H * 0.74 - th, dx = Math.abs(x - tx); if (y > top && y < H * 0.76 && dx < (y - top) * 0.62 + 1) return Math.floor((x - tx + 100) / 5) % 2 ? 0.96 : 0.42; if (y > top - 8 && y <= top && dx < 1) return 0; }
      if (y > hill) return 0.2; if (d < H * 0.27) return 1; return 0.3 + (y / H) * 0.55;
    };
    if (name === 'curtain') return function (x, y) {
      if (crowd(x, y) && y > H * 0.82) return 0; if (fig(x, y, W * 0.44, H * 0.76, 1.15) || fig(x, y, W * 0.58, H * 0.76, 1.15)) return 0;
      var floor = Math.hypot((x - W / 2) / (W * 0.36), (y - H * 0.76) / (H * 0.09)); if (y > H * 0.7) return floor < 1 ? 1 : 0.16;
      var side = Math.abs(x - W / 2) / (W / 2), fold = 0.5 + 0.5 * Math.sin(x / 3.1 + Math.sin(y / 20) * 0.6); if (side > 0.42 + 0.1 * Math.sin(y / H * 3)) return 0.12 + fold * 0.55;
      var sp = Math.hypot((x - W / 2) / (W * 0.24), (y - H * 0.5) / (H * 0.42)); return sp < 1 ? 0.75 - sp * 0.2 : 0.14;
    };
    return function (x, y) {
      if (crowd(x, y)) return 0; var st = H * 0.68; if (y > st && y < st + 3) return 0.95;
      if (y <= st) { if (fig(x, y, W * 0.5, st, 1.2) || fig(x, y, W * 0.3, st, 1) || fig(x, y, W * 0.72, st, 1)) return 0; if ((x > W * 0.04 && x < W * 0.17 || x > W * 0.84 && x < W * 0.97) && y > st - 34) return (Math.hypot(x % 13 - 6, (y - st + 34) % 12 - 6) < 4) ? 0.3 : 0.03; }
      if (y < 5) return x % 10 < 5 ? 0.9 : 0; var b = 0.08 + (y / H) * 0.12; beams.forEach(function (q) { var d = Math.abs(x - q.x - q.s * y) / (2 + y * q.w * 2.2); if (d < 1) b += (1 - d * 0.4) * (0.62 - y / H * 0.35); }); return y > st ? b * 0.5 : b;
    };
  }
  function DitherPhoto(p) {
    var ref = React.useRef(null), H = p.height || 200, cat = p.category || 'music';
    React.useEffect(function () {
      var c = ref.current; if (!c) return; var last = 0;
      function paint(W, Hh, f) { var ctx = c.getContext('2d'); c.width = W; c.height = Hh; var im = ctx.createImageData(W, Hh), cols = [[22, 19, 43], CAT[cat].rgb, [245, 239, 231]]; for (var y = 0; y < Hh; y++) for (var x = 0; x < W; x++) { var g = Math.max(0, Math.min(0.999, f(x, y))) * 2, lo = Math.floor(g), q = (g - lo) > (BAYER[(y & 3) * 4 + (x & 3)] + 0.5) / 16 ? lo + 1 : lo, t = g - lo, n = p.original ? (Math.random() - 0.5) * 22 : 0, k = p.original ? cols[0].map(function (_, z) { var a = cols[lo][z], b = cols[Math.min(2, lo + 1)][z]; return a + (b - a) * t + n; }) : cols[q], o = (y * W + x) * 4; im.data[o] = k[0]; im.data[o + 1] = k[1]; im.data[o + 2] = k[2]; im.data[o + 3] = 255; } ctx.putImageData(im, 0, 0); }
      function draw() {
        var w = c.parentNode.clientWidth; if (!w || w === last) return; last = w; var px = p.original || w < 120 ? 1 : p.pixel || 2, W = Math.ceil(w / px), Hh = Math.ceil(H / px);
        if (!p.src) return paint(W, Hh, sceneFn(p.scene || SCENES[cat][seedOf(p.seed || p.alt || 'wristband') % SCENES[cat].length], W, Hh, seedOf(p.seed || p.alt || 'wristband')));
        var i = new Image(); i.crossOrigin = 'anonymous'; i.onload = function () { if (p.original) { c.width = w * 2; c.height = H * 2; var k = Math.max(c.width / i.width, c.height / i.height); c.getContext('2d').drawImage(i, (c.width - i.width * k) / 2, (c.height - i.height * k) / 2, i.width * k, i.height * k); return; } var t = document.createElement('canvas'); t.width = W; t.height = Hh; var x2 = t.getContext('2d'), s = Math.max(W / i.width, Hh / i.height); x2.drawImage(i, (W - i.width * s) / 2, (Hh - i.height * s) / 2, i.width * s, i.height * s); var d = x2.getImageData(0, 0, W, Hh).data; paint(W, Hh, function (x, y) { var o = (y * W + x) * 4; return Math.pow((d[o] * 0.3 + d[o + 1] * 0.59 + d[o + 2] * 0.11) / 255, 0.9); }); }; i.src = p.src;
      }
      draw(); var ro = new ResizeObserver(draw); ro.observe(c.parentNode); return function () { ro.disconnect(); };
    }, [p.src, p.scene, p.seed, cat, H, p.original]);
    return h('div', { className: cx('wb-photo', p.original && 'is-original'), style: { height: H }, role: 'img', 'aria-label': p.alt }, h('canvas', { ref: ref }));
  }
  function NightPhoto(p) {
    var st = React.useState(!p.hasOriginal), px = st[0];
    return h('div', { className: 'wb-nphoto' }, h(DitherPhoto, Object.assign({}, p, { height: p.height || 200, original: !px })), p.hasOriginal && h('div', { className: 'wb-nphoto__b' }, h(Button, { icon: px ? 'image' : 'sliders', onClick: function () { st[1](!px); } }, px ? 'See photo' : 'See pixels')));
  }
  function StageFrame(p) {
    return h('figure', { className: cx('wb-stage', p.big && 'wb-stage--big') }, h('figcaption', { className: 'wb-stage__t' }, h('b', null, p.title), h('span', null, (p.tags || []).map(function (t, i) { return h('i', { key: t, className: i === 1 ? 'is-fill' : undefined }, t); }))), h('div', { className: 'wb-stage__s' }, p.children), h('div', { className: 'wb-stage__f' }, h('u', null), h('span', null, p.foot)));
  }
  function Grille(p) { return h('div', { className: 'wb-grille' }, p.children && h('span', null, p.children)); }
  function BlockProgress(p) { var n = p.blocks || 20, on = Math.round(n * p.value); return h('div', { className: 'wb-prog' }, p.children && h('span', { className: 'wb-prog__l' }, p.children), h('div', { className: 'wb-prog__t', role: 'progressbar', 'aria-label': p.label || p.children, 'aria-valuenow': Math.round(p.value * 100) }, Array.from({ length: n }, function (_, i) { return h('i', { key: i, className: i < on ? 'is-on' : undefined }); }))); }
  function YearGrid(p) {
    var by = {}, tally = {}; p.nights.forEach(function (n) { by[n.m + '-' + n.d] = n; if (!n.going) tally[n.category] = (tally[n.category] || 0) + 1; });
    var rows = []; for (var m = 1; m <= 12; m++) { var cells = [h('b', { key: 'l' }, 'JFMAMJJASOND'[m - 1])], days = new Date(p.year, m, 0).getDate(); for (var d = 1; d <= 31; d++) { var n = by[m + '-' + d]; cells.push(h('i', { key: d, title: n ? n.act + ', ' + d + '/' + m : undefined, className: cx(d > days ? 'is-off' : n ? 'wb-cat--' + n.category : '', n && 'is-night', n && n.going && 'is-going') })); } rows.push(h('div', { key: m, className: 'wb-year__r' }, cells)); }
    return h('div', { className: 'wb-year' }, h('div', { role: 'img', 'aria-label': p.nights.filter(function (n) { return !n.going; }).length + ' nights in ' + p.year + ': ' + Object.keys(CAT).map(function (k) { return CAT[k].word + ' ' + (tally[k] || 0); }).join(', ') + (p.nights.some(function (n) { return n.going; }) ? '. Upcoming: ' + p.nights.filter(function (n) { return n.going; }).length : ''), className: 'wb-year__g' }, rows), h('ul', null, Object.keys(CAT).map(function (k) { return h('li', { key: k }, h('i', { className: 'wb-cat--' + k + ' is-night' }), CAT[k].word, ' ', h('b', null, tally[k] || 0)); }), h('li', null, h('i', { className: 'is-going is-night' }), 'Going')));
  }
  function ShareCard(p) {
    return h('div', { className: 'wb-share wb-cat--' + (p.band.category || 'music') }, h('div', { className: 'wb-share__h' }, h('i', { className: 'wb-groove' }), h('span', null, 'So I went to'), h('i', { className: 'wb-groove' })), h('div', { className: 'wb-share__p' }, h(DitherPhoto, { height: p.photoHeight || 290, scene: p.scene, src: p.src, category: p.band.category, seed: p.band.act, alt: 'Dithered photo from the night' })), h('div', { className: 'wb-share__b' }, h(Band, Object.assign({}, p.band, { size: 'lg', rating: undefined })), h('div', { className: 'wb-share__lap', 'aria-hidden': true }, h('span', null, p.band.serial))), p.note && h('p', null, p.note), p.band.rating && h('div', { className: 'wb-share__s' }, h(StarRating, { value: p.band.rating, size: 36 })), h('div', { className: 'wb-share__f' }, h('span', null, p.handle), h('span', null, 'wristband')));
  }
  function Phone(p) { return h('div', { className: 'wb-phone' }, h('div', { className: 'wb-phone__st' }, h('span', null, p.time || '23:48'), h('span', null, h(Icon, { name: 'cellular-signal-3' }), h(Icon, { name: 'battery-full' }))), h('div', { className: 'wb-phone__b' }, p.children), p.bar); }

  window.Wristband = { Icon: Icon, Sprite: Sprite, Button: Button, IconButton: IconButton, Segmented: Segmented, Toggle: Toggle, Checkbox: Checkbox, Chip: Chip, Field: Field, Window: Window, AppBar: AppBar, Dialog: Dialog, TabBar: TabBar, ListRow: ListRow, ScrollPane: ScrollPane, StarRating: StarRating, RatingBars: RatingBars, Band: Band, BandStack: BandStack, Pass: Pass, Avatar: Avatar, AvatarRow: AvatarRow, DitherPhoto: DitherPhoto, StageFrame: StageFrame, Grille: Grille, NightPhoto: NightPhoto, NightCard: NightCard, FacePicker: FacePicker, Stats: Stats, Slip: Slip, Sheet: Sheet, BlockProgress: BlockProgress, YearGrid: YearGrid, ShareCard: ShareCard, _Phone: Phone, _icons: Object.keys(ICONS), _sprites: Object.keys(SPRITES) };
})();
