/* @ds-bundle: {"format":4,"namespace":"Wristband","components":[{"name":"Band"},{"name":"BandStack"},{"name":"NightCard"},{"name":"Slip"},{"name":"ShareCard"},{"name":"Pass"},{"name":"FacePicker"},{"name":"Stats"},{"name":"YearGrid"},{"name":"DitherPhoto"},{"name":"NightPhoto"},{"name":"StageFrame"},{"name":"Window"},{"name":"Sheet"},{"name":"AppBar"},{"name":"TabBar"},{"name":"Dialog"},{"name":"ListRow"},{"name":"ScrollPane"},{"name":"Button"},{"name":"IconButton"},{"name":"Segmented"},{"name":"Toggle"},{"name":"Checkbox"},{"name":"Chip"},{"name":"Field"},{"name":"StarRating"},{"name":"RatingBars"},{"name":"BlockProgress"},{"name":"Avatar"},{"name":"AvatarRow"},{"name":"Grille"},{"name":"Sprite"},{"name":"Icon"}]} */
(function () {
  var React = window.React, h = React.createElement;
  var ICONS = {"plus":"M11 4h2v7h7v2h-7v7h-2v-7H4v-2h7V4z","close":"M5 5h2v2H5V5zm4 4H7V7h2v2zm2 2H9V9h2v2zm2 0h-2v2H9v2H7v2H5v2h2v-2h2v-2h2v-2h2v2h2v2h2v2h2v-2h-2v-2h-2v-2h-2v-2zm2-2v2h-2V9h2zm2-2v2h-2V7h2zm0 0V5h2v2h-2z","check":"M18 6h2v2h-2V6zm-2 4V8h2v2h-2zm-2 2v-2h2v2h-2zm-2 2h2v-2h-2v2zm-2 2h2v-2h-2v2zm-2 0v2h2v-2H8zm-2-2h2v2H6v-2zm0 0H4v-2h2v2z","search":"M6 2h8v2H6V2zM4 6V4h2v2H4zm0 8H2V6h2v8zm2 2H4v-2h2v2zm8 0v2H6v-2h8zm2-2h-2v2h2v2h2v2h2v2h2v-2h-2v-2h-2v-2h-2v-2zm0-8h2v8h-2V6zm0 0V4h-2v2h2z","home":"M14 2h-4v2H8v2H6v2H4v2H2v2h2v10h7v-6h2v6h7V12h2v-2h-2V8h-2V6h-2V4h-2V2zm0 2v2h2v2h2v2h2v2h-2v8h-3v-6H9v6H6v-8H4v-2h2V8h2V6h2V4h4z","calendar":"M15 2h2v2h4v18H3V4h4V2h2v2h6V2zM5 8h14V6H5v2zm0 2v10h14V10H5z","clock":"M19 3H5v2H3v14h2v2h14v-2h2V5h-2V3zm0 2v14H5V5h14zm-8 2h2v6h4v2h-6V7z","map":"M8 2h2v2h2v2h-2v10H8V6H6V4h2V2zM4 8V6h2v2H4zm2 10v2H4v2H2V8h2v10h2zm0 0h2v-2H6v2zm6 0h-2v-2h2v2zm2-10V6h-2v2h2zm2 0h-2v10h-2v2h2v2h2v-2h2v-2h2v-2h2V2h-2v2h-2v2h-2v2zm0 0h2V6h2v10h-2v2h-2V8z","music":"M8 4h12v16h-8v-8h6V8h-8v12H2v-8h6V4zm0 10H4v4h4v-4zm10 0h-4v4h4v-4z","heart":"M9 2H5v2H3v2H1v6h2v2h2v2h2v2h2v2h2v2h2v-2h2v-2h2v-2h2v-2h2v-2h2V6h-2V4h-2V2h-4v2h-2v2h-2V4H9V2zm0 2v2h2v2h2V6h2V4h4v2h2v6h-2v2h-2v2h-2v2h-2v2h-2v-2H9v-2H7v-2H5v-2H3V6h2V4h4z","bookmark":"M18 2H6v2h12v16h-2v-2h-2v-2h-4v2H8v2H6V2H4v20h4v-2h2v-2h4v2h2v2h4V2h-2z","upload":"M11 5V3h2v2h2v2h2v2h-2V7h-2v10h-2V7H9v2H7V7h2V5h2zM3 15v6h18v-6h-2v4H5v-4H3z","camera":"M9 3H7v2H2v16h20V5h-5V3H9zm8 4h3v12H4V7h5V5h6v2h2zm-7 2h4v2h-4V9zm4 6h-4v2h4v-2h2v-4h-2v4zm-6-4h2v4H8v-4z","image":"M4 3H2v18h20V3H4zm16 2v14H4V5h16zm-6 4h-2v2h-2v2H8v2H6v2h2v-2h2v-2h2v-2h2v2h2v2h2v-2h-2v-2h-2V9zM8 7H6v2h2V7z","edit":"M18 2h-2v2h-2v2h-2v2h-2v2H8v2H6v2H4v2H2v6h6v-2h2v-2h2v-2h2v-2h2v-2h2v-2h2V8h2V6h-2V4h-2V2zm0 8h-2v2h-2v2h-2v2h-2v2H8v-2H6v-2h2v-2h2v-2h2V8h2V6h2v2h2v2zM6 16H4v4h4v-2H6v-2z","trash":"M16 2v4h6v2h-2v14H4V8H2V6h6V2h8zm-2 2h-4v2h4V4zm0 4H6v12h12V8h-4zm-5 2h2v8H9v-8zm6 0h-2v8h2v-8z","user":"M15 2H9v2H7v6h2V4h6V2zm0 8H9v2h6v-2zm0-6h2v6h-2V4zM4 16h2v-2h12v2H6v4h12v-4h2v6H4v-6z","users":"M11 0H5v2H3v6h2v2h6V8H5V2h6V0zm0 2h2v6h-2V2zM0 14h2v4h12v2H0v-6zm2 0h12v-2H2v2zm14 0h-2v6h2v-6zM15 0h4v2h-4V0zm4 8h-4v2h4V8zm0-6h2v6h-2V2zm5 12h-2v4h-4v2h6v-6zm-6-2h4v2h-4v-2z","user-plus":"M18 2h-6v2h-2v6h2V4h6V2zm0 8h-6v2h6v-2zm0-6h2v6h-2V4zM7 16h2v-2h12v2H9v4h12v-4h2v6H7v-6zM3 8h2v2h2v2H5v2H3v-2H1v-2h2V8z","bulletlist":"M2 11V5h6v6H2zm4-2V7H4v2h2zm16-4H10v2h12V5zm0 4H10v2h12V9zm-12 4h12v2H10v-2zm12 4H10v2h12v-2zM2 13v6h6v-6H2zm4 2v2H4v-2h2z","notification":"M14 4V2h-4v2H5v2h14V4h-5zm5 12H5v-4H3v6h5v4h2v-4h4v2h-4v2h6v-4h5v-6h-2V6h-2v8h2v2zM5 6v8h2V6H5z","sliders":"M17 4h2v10h-2V4zm0 12h-2v2h2v2h2v-2h2v-2h-4zm-4-6h-2v10h2V10zm-8 2H3v2h2v6h2v-6h2v-2H5zm8-8h-2v2H9v2h6V6h-2V4zM5 4h2v6H5V4z","more-horizontal":"M1 9h6v6H1V9zm2 2v2h2v-2H3zm6-2h6v6H9V9zm2 2v2h2v-2h-2zm6-2h6v6h-6V9zm2 2v2h2v-2h-2z","chevron-left":"M16 5v2h-2V5h2zm-4 4V7h2v2h-2zm-2 2V9h2v2h-2zm0 2H8v-2h2v2zm2 2v-2h-2v2h2zm0 0h2v2h-2v-2zm4 4v-2h-2v2h2z","chevron-right":"M8 5v2h2V5H8zm4 4V7h-2v2h2zm2 2V9h-2v2h2zm0 2h2v-2h-2v2zm-2 2v-2h2v2h-2zm0 0h-2v2h2v-2zm-4 4v-2h2v2H8z","chevron-down":"M7 8H5v2h2v2h2v2h2v2h2v-2h2v-2h2v-2h2V8h-2v2h-2v2h-2v2h-2v-2H9v-2H7V8z","arrow-left":"M20 11v2H8v2H6v-2H4v-2h2V9h2v2h12zM10 7H8v2h2V7zm0 0h2V5h-2v2zm0 10H8v-2h2v2zm0 0h2v2h-2v-2z","arrow-right":"M4 11v2h12v2h2v-2h2v-2h-2V9h-2v2H4zm10-4h2v2h-2V7zm0 0h-2V5h2v2zm0 10h2v-2h-2v2zm0 0h-2v2h2v-2z","external-link":"M21 11V3h-8v2h4v2h-2v2h-2v2h-2v2H9v2h2v-2h2v-2h2V9h2V7h2v4h2zM11 5H3v16h16v-8h-2v6H5V7h6V5z","download":"M13 17V3h-2v10H9v-2H7v2h2v2h2v2h2zm8 2v-4h-2v4H5v-4H3v6h18v-2zm-8-6v2h2v-2h2v-2h-2v2h-2z","flag":"M3 2h10v2h8v14H11v-2H5v6H3V2zm2 12h8v2h6V6h-8V4H5v10z","lock":"M15 2H9v2H7v4H4v14h16V8h-3V4h-2V2zm0 2v4H9V4h6zm-6 6h9v10H6V10h3zm4 3h-2v4h2v-4z","message":"M20 2H2v20h2V4h16v12H6v2H4v2h2v-2h16V2h-2z","undo":"M8 4h2v2H8V4zm10 6V8H8V6H6v2H4v2h2v2h2v2h2v-2H8v-2h10zm0 8v-8h2v8h-2zm0 0v2h-6v-2h6z","cellular-signal-3":"M16 4h6v16h-6V4ZM2 14h6v6H2v-6Zm13-4H9v10h6V10Z","battery-full":"M18 5H2v14h18v-4h2V9h-2V5h-2zm0 2v10H4V7h14zM8 9H6v6h2V9zm2 0h2v6h-2V9zm6 0h-2v6h2V9z","link":"M4 6h7v2H4v8h7v2H2V6h2zm16 0h-7v2h7v8h-7v2h9V6h-2zm-3 5H7v2h10v-2z","heart-full":"M9 2H5v2H3v2H1v6h2v2h2v2h2v2h2v2h2v2h2v-2h2v-2h2v-2h2v-2h2v-2h2V6h-2V4h-2V2h-4v2h-2v2h-2V4H9V2z"};
  var SPRITES = {"home":[".......KK.......","......KLLK......",".....KLLLLK.....","....KLLLLLLK....","...KLLLLLLLLK...","..KLLLLLLLLLLK..",".KKKKKKKKKKKKKK.","..KCCCCCCCCCCK..","..KCKKKCCKKKCK..","..KCKYKCCKVKCK..","..KCKKKCCKVKCK..","..KCCCCCCKVKCK..","..KCCCCCCKVKCK..","..KKKKKKKKKKKK..","................","................"],"lens":[".....KKKKK......","...KKMMMMMKK....","..KMMWWMMMMMK...","..KMWWMMMMMMK...",".KMMWMMMMMMMMK..",".KMMMMMMMMMMMK..",".KMMMMMMMMMMMK..",".KMMMMMMMMMMMK..","..KMMMMMMMWMK...","..KMMMMMMWMMK...","...KKMMMMMKKK...",".....KKKKKKYYK..","...........KYYK.","............KYYK",".............KKK","................"],"band":["................","....KKKKKKKK....","..KKLLLLLLLLKK..",".KLLKKKKKKKKLLK.",".KLK........KLK.",".KLLKKKKKKKKLLK.",".KLLLLLLLLLLLLK.",".KLLWWWWWWLLLLK.",".KVLWKWKKWLYYLK.",".KVLWWWWWWLYYLK.",".KVVLLLLLLLLLLK.","..KKVVVVVVVVKK..","....KKKKKKKK....","................","................","................"],"pass":["................","................","KKKKKKKKKKKKKKKK","KLLLLLLLLLLLLLLK","KLWWWWLLLLLLLLLK","KLWKKWLKKKKKLLLK","KLWKKWLLLLLLLLLK","KLWWWWLKKKLLLLLK","KLLLLLLLLLLLYYLK","KLVVVVVVVVVLYYLK","KLLLLLLLLLLLLLLK","KKKKKKKKKKKKKKKK","................","................","................","................"],"disc":["......DDDD......","....DDKKKKDD....","..DDKKKKKGKKDD..","..DKKKKKKKGGKD..",".DKKKKKKKKKGGKD.",".DKKKKLLLLKKGKD.","DKKKKLLLLLLKKGKD","DKKKKLLKKLLKKKKD","DKKKKLLKKLLKKKKD","DKGKKLLLLLLKKKKD",".DKGKKLLLLKKKKD.",".DKGGKKKKKKKKKD.","..DKGGKKKKKKKD..","..DDKKGKKKKKDD..","....DDKKKKDD....","......DDDD......"],"mic":["..........KKKK..",".........KGWGGK.","........KGWGGGGK","........KWGGGDGK","........KGGGDDGK","........KLKGGGK.",".......KLVLKKK..","......KYVVKK....",".....KYYVK......","....KYYYK.......","...KYYYK........","..KYYYK.........",".KYYYK..........",".KYYK...........",".KKK............","................"],"tent":[".......KK.......",".......KRR......",".......K........","......KKKK......",".....KMWWMK.....","....KMMWWMMK....","...KMMWWWWMMK...","..KMMMWWWWMMMK..",".KMMMWWWWWWMMMK.","KKKKKKKKKKKKKKKK",".KWMMWKKKKWMMWK.",".KWMMWKVVKWMMWK.",".KWMMWKVVKWMMWK.",".KWMMWKVVKWMMWK.",".KKKKKKKKKKKKKK.","................"],"mask":["................",".KKK........KKK.",".KRRKKKKKKKKRRK.",".KRRRRRRRRRRRRK.",".KRRRRRRRRRRRRK.",".KRKKKRRRRKKKRK.",".KRRWKRRRRWKRRK.",".KRRRRRRRRRRRRK.",".KRRRRRRRRRRRRK.",".KRRKRRRRRRKRRK.","..KRKWWWWWWKRK..","..KRRKKWWKKRRK..","...KRRRKKRRRK...","....KKRRRRKK....","......KKKK......","................"],"floppy":[".KKKKKKKKKKKKK..",".KVKWWWWWWWKVVK.",".KVKWWWWKKWKVVK.",".KVKWWWWKKWKVVK.",".KVKWWWWWWWKVVK.",".KVVKKKKKKKVVVK.",".KVVVVVVVVVVVVK.",".KVKKKKKKKKKKVK.",".KVKCCCCCCCCKVK.",".KVKCGGGGGGCKVK.",".KVKCCCCCCCCKVK.",".KVKCGGGGCCCKVK.",".KVKCCCCCCCCKVK.",".KKKKKKKKKKKKKK.","................","................"]};
  var PAL = {"K":"#000000","W":"#FFFFFF","C":"#F5EFE7","G":"#A9A5B8","D":"#6F6B80","V":"#5B58B8","L":"#9896FF","Y":"#FFDF75","M":"#8FE0C4","R":"#F5826E"};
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
