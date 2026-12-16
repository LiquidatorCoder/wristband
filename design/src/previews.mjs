import fs from 'fs';const D=process.argv[2],C=D+'/project/components';
const B={
lanterns:`{act:'Paper Lanterns',venue:'Harbour Rooms, Lisbon',date:'12 DEC',category:'music',rating:4.5,serial:'0027'}`,
dev:`{act:'Dev Okafor: Soft Launch',venue:'Vale Street Social, Leeds',date:'3 DEC',category:'comedy',rating:4,serial:'0026'}`,
salt:`{act:'Saltwater Weekender',venue:'Pier Field, Cork',date:'AUG 14–16',category:'festival',rating:5,serial:'0019'}`,
under:`{act:'The Understudies',venue:'Kala Hall, Mumbai',date:'20 NOV',category:'theatre',rating:3.5,serial:'0025'}`,
mari:`{act:'Marigold Static',venue:'Harbour Rooms, Lisbon',date:'29 JAN',category:'music',going:true,serial:'0028'}`,
kite:`{act:'Kite Season',venue:'The Old Baths, Utrecht',date:'8 NOV',category:'music',rating:4,serial:'0024'}`};
const nights=`[[1,9,'music'],[1,24,'comedy'],[2,6,'music'],[2,14,'theatre'],[3,1,'music'],[3,20,'music'],[3,21,'comedy'],[4,11,'music'],[4,30,'theatre'],[5,8,'music'],[5,23,'music'],[6,5,'comedy'],[6,19,'music'],[7,3,'festival'],[7,4,'festival'],[7,25,'music'],[8,14,'festival'],[8,15,'festival'],[8,16,'festival'],[9,12,'music'],[9,26,'comedy'],[10,10,'music'],[10,17,'music'],[11,8,'music'],[11,20,'theatre'],[12,3,'comedy'],[12,12,'music']].map(function(n){return {m:n[0],d:n[1],category:n[2],act:'Night'};}).concat([{m:12,d:29,category:'music',act:'Marigold Static',going:true}])`;
const R=[];const add=(name,group,height,body,readme,attr='')=>R.push({name,group,height,body,readme,attr});
const row=x=>`h('div',{className:'wb-demo'},${x})`,col=x=>`h('div',{className:'wb-demo wb-demo--col'},${x})`,grid=x=>`h('div',{className:'wb-demo wb-demo--grid'},${x})`;
add('Band','The band',360,grid(`h('div',null,h(W.Band,Object.assign({},${B.lanterns},{size:'lg',date:'SAT 12 DEC 2026'}))),h('div',null,h(W.Band,Object.assign({},${B.dev},{size:'lg',date:'THU 3 DEC 2026'}))),h(W.Band,${B.salt}),h(W.Band,${B.under}),h(W.Band,${B.mari}),h(W.Band,${B.kite})`),
`A logged night, drawn as the wristband you wore to it. It is the app's one signature object: every log becomes one, everywhere a log appears.

You provide \`act\`, \`venue\`, \`date\` (already formatted for the reader's locale: day and month when small, the full date when large), \`category\`, \`serial\` and, once the night has happened, \`rating\`. \`going\` swaps to the unstamped version: white face, dashed edge, coloured tab only.

- **Small** (default) in feeds, stacks and lists. The act takes up to two lines, then the venue, then the date and category. Nothing a person needs is cut off.
- **\`size="lg"\`** once per screen, on the show page, the log flow and the share card. Act names over 13 characters wrap to two lines.
- Fill comes from \`music\`, \`comedy\`, \`festival\` or \`theatre\`; the word is always printed on the band.
- Print on a band is \`on-band\`, in Day and Night alike. The band is an object in the photo, so it does not change with the theme.
- Never rotate, curve, gloss or shadow a band. Never invent a barcode or a real venue's logo.`);
add('BandStack','The band',390,col(`h(W.Window,{title:'Bands',flush:true},h(W.BandStack,{bands:[${B.lanterns},${B.dev},${B.under},${B.kite}]}))`),
`A run of bands worn up an arm: newest at the top, bleeding off both sides of the window. Use it on You and on another person's profile.

You provide \`bands\`, newest first. Text lines up from band to band so the stack can be scanned. The dithered edges say the bands wrap around; do not add a drawing of an arm.`);
add('YearGrid','The band',270,col(`h(W.Window,{title:'2026.DSK',footer:h('span',{className:'wb-cap'},'27 nights out, 338 in')},h(W.YearGrid,{year:2026,nights:${nights}}))`),
`A year of nights as a disk map: one row per month, one cell per day, filled where you went out.

You provide \`year\` and \`nights\` (\`m\`, \`d\`, \`category\`, \`act\`, optional \`going\`). The legend counts each category in words, so colour is never the only key. Tapping a filled cell opens that band. Never scale cell shade by rating.`);
add('Pass','The band',500,row(`h(W.Pass,{name:'Noor Haddad',handle:'@noor',home:'Lisbon',serial:'004127'}),h(W.Pass,{size:'sm',name:'Noor Haddad',handle:'@noor',home:'Lisbon',serial:'004127'})`),
`Who you are: an upright backstage pass on a strap. Large and editable at sign-up, small at the top of a profile.

You provide \`name\`, \`handle\`, \`home\` (a city, never an address), \`serial\` (the member number) and \`face\`, 0 to 5. \`editable\` turns the print into fields, so people fill in the pass itself and there is no separate form. \`size="sm"\` is for profiles, next to Stats.

- The face, its colour and the printed strip all come from the handle, so no two passes match.
- The strip is a pattern, not a code to scan. Do not present it as one.
- No ranks, no badges, no "VIP".`);
add('FacePicker','The band',90,col(`h(W.FacePicker,{handle:'@noor',value:0})`),
`Six faces made from one handle. Use it under an editable Pass.

You provide \`handle\`, \`value\` and \`onChange\`. The first face is the default, so nobody has to choose.`);
add('Stats','The band',100,row(`h(W.Stats,{items:[['27','this year'],['112','all time'],['41','venues']]})`),
`A person's own counts, as \`[number, label]\`. Up to three.

Use \`stacked\` beside a small Pass; the first number is then the large one. Never compare people with each other.`);
add('Slip','The band',470,col(`h(W.Slip,{band:Object.assign({},${B.lanterns},{date:'SAT 12 DEC 2026',rating:undefined})},h(W.StarRating,{value:4.5,size:36,editable:true}),h(W.Field,{variant:'area',label:'What happened',value:'Cried at the second song. Would cry again.'}),h(W.Field,{label:'With',value:'Teo, Imogen'}))`),
`The band before it is printed: the large band on top, a tear line, and the blanks to fill in below. It is the whole log form.

You provide \`band\` and the fields as children, stars first and the note second. One Slip per screen. Printing tears the band off; the note and rating go with it.`);
add('NightCard','The band',290,col(`h(W.NightCard,{name:'Noor',handle:'@noor',when:'last night',liked:true,band:${B.lanterns},note:'Cried at the second song. Would cry again.',photo:{scene:'stage'}})`),
`One friend's night in the Home feed: who, the band, then their words beside a small picture.

You provide \`name\`, \`handle\`, \`when\`, \`band\`, and optionally \`note\`, \`photo\` (DitherPhoto props, or \`false\` for none) and \`liked\`. Notes stop after three lines; the rest is on the night's own page.

- Two cards fit on a phone. Do not add a title bar, a second rating or more buttons.
- The band is the only strong colour in the card.`);
add('ShareCard','The band',680,row(`h(W.ShareCard,{band:Object.assign({},${B.lanterns},{date:'SAT 12 DEC 2026'}),note:'Cried at the second song. Would cry again.',handle:'@noor'}),h(W.ShareCard,{band:${B.salt},scene:'field',note:'Three days, one pair of socks.',handle:'@noor'})`),
`The image a person posts to their Story: 9:16, the phrase on top, their photo in dither, the band strapped across it and stuck to itself at the right, where the serial prints again.

You provide the \`band\`, an optional \`src\` photo, \`note\` (one or two lines) and \`handle\`. With no photo it paints a scene that fits the category. The ground is the category colour. Export at 1080 × 1920, three times this size, so every pixel stays square. Nothing else goes on the card: no QR code, no store badge.`);
add('DitherPhoto','Pictures',1010,grid(`[['music','stage','Band on stage under light beams'],['music','booth','Someone behind the decks'],['music','amps','A guitar against a wall of amplifiers'],['music','hands','Hands up under confetti'],['comedy','mic','Microphone in a spotlight'],['comedy','stool','A stool with a glass of water'],['comedy','tables','A small room with lamps on the tables'],['festival','field','Tents at sunset'],['festival','wheel','A big wheel at dusk'],['festival','mainstage','The main stage from the crowd'],['theatre','curtain','Two actors in a spotlight'],['theatre','masks','Two masks on a curtain'],['theatre','seats','The stage from the back row']].map(function(x){return h(W.DitherPhoto,{key:x[1],height:130,category:x[0],scene:x[1],seed:x[1],alt:x[2]});})`),
`A picture reduced to three inks: \`stage\`, the category colour and cream, in a fixed 4 × 4 dither at 2px per dot, or 1px when it is narrower than 120px. Used in the feed, on the show page and on share cards.

You provide \`alt\`, \`category\` and \`src\`. Without \`src\` it paints a scene for that category, picked from the \`seed\`, so the same show always gets the same picture and two shows rarely match.

- Music has \`stage\`, \`booth\`, \`amps\` and \`hands\`; comedy \`mic\`, \`stool\` and \`tables\`; festival \`field\`, \`wheel\` and \`mainstage\`; theatre \`curtain\`, \`masks\` and \`seats\`.
- It keeps faces in a crowd unrecognisable, which is on purpose. The real photo appears only in NightPhoto.
- Never blur, tint or put text over a picture; use a StageFrame for words.`);
add('NightPhoto','Pictures',250,col(`h(W.NightPhoto,{height:200,hasOriginal:true,category:'music',scene:'hands',seed:'np',alt:'Hands up under confetti'})`),
`The picture on a night's own page. It opens on the real photo, if its owner chose to show it, with a key to switch to the pixels.

You provide the DitherPhoto props and \`hasOriginal\`. Without \`hasOriginal\` only the pixels show and there is no key.

- The owner turns the real photo on per night, in the log form. It is off by default, because it can show other people's faces.
- The real photo never appears in the feed, in lists or on a share card.
- This preview has no real photo, so it shows a smooth drawing in its place.`);
add('StageFrame','Pictures',360,col(`h(W.StageFrame,{title:'Paper Lanterns',big:true,tags:['LIVE','MUSIC'],foot:'DOORS 19:00 · HARBOUR ROOMS'},h(W.DitherPhoto,{height:230,scene:'stage',category:'music',alt:'Band on stage under light beams'}))`),
`A black set around the main picture, with small print on the casing like an old television. Use one per screen, at the top of a show page.

You provide \`title\`, up to two \`tags\`, \`foot\` and a DitherPhoto as the child. \`big\` prints the title at 32px: use it on a show page, where the act is the point. \`stage\` stays black in Day and Night. The small print is real information, never filler.`);
add('Window','Windows',560,grid(`h(W.Window,{title:'Who was there'},h('div',{className:'wb-between'},h(W.AvatarRow,{handles:['@noor','@teo','@imogen','@kaz'],total:31}),h(W.Button,null,'See all'))),h(W.Window,{title:'Log a night',tone:'active',onClose:function(){}},h('p',{className:'wb-note'},'So I went to…')),h(W.Window,{title:'Tonight in Lisbon',tone:'plain',footer:[h('span',{key:1,className:'wb-cap'},'3 shows'),h(W.Button,{key:2},'Open')]},h('p',{className:'wb-cap'},'Doors 19:00')),h(W.Window,{title:'Imogen, on Paper Lanterns'},h('p',{className:'wb-note'},'They opened with the quiet one, which nobody does. By the third song the whole balcony was singing the bass line.'),h('p',{className:'wb-note',style:{marginTop:20}},'The lights failed halfway through and they carried on in the dark for six minutes. I have been to louder shows and longer ones. I have not been to a better one.'))`),
`The container for everything on the canvas. A screen is a stack of windows with \`space-4\` or \`space-6\` between them; windows never nest.

You provide \`title\`, the children, and optionally \`footer\`, \`onClose\` and \`flush\` (no padding, for lists and stacks).

- \`tone="ink"\` (default): black bar, for anything at rest.
- \`tone="active"\`: violet bar with grooves, for the one window waiting on the person. At most one per screen.
- \`tone="plain"\`: cream bar, for quiet groups.
- Show a close box only when closing works.`);
add('AppBar','Windows',90,`h('div',{className:'wb-demo wb-demo--col',style:{padding:0}},h(W.AppBar,{left:h(W.IconButton,{icon:'arrow-left',label:'Back'}),title:'Harbour Rooms',right:h(W.IconButton,{icon:'more-horizontal',label:'More'})}))`,
`The bar at the top of every screen: a serif title between grooves, with one button at each end at most.

You provide \`title\` (leave it out on Home to show the wordmark), \`left\` and \`right\`. Titles print at 20px so the content under them is louder. Only the wordmark prints at 40px.`);
add('Dialog','Windows',250,col(`h(W.Dialog,{title:'Not saved yet',sprite:'floppy',onClose:function(){},actions:[h(W.Button,{key:1},'Throw away'),h(W.Button,{key:2,variant:'primary'},'Keep draft')]},h('p',{className:'wb-note'},'You are offline. Your band is on this phone and will post when you are back.'))`),
`A question that has to be answered before anything else. It floats on \`pop\`, the only shadow with an offset.

You provide \`title\`, one sentence, an optional \`sprite\` and one or two \`actions\`. Name both buttons by what they do ("Throw away", "Keep draft"), never OK and Cancel. The safe choice is \`primary\`. Use it for the app's own questions instead of the system alert.`);
add('Sheet','Windows',420,`h('div',{style:{position:'relative',height:396,maxWidth:392,background:'var(--canvas)'}},h(W.Sheet,{title:'So I went to…',onClose:function(){},footer:[h('span',{key:1,className:'wb-cap'},'Not here?'),h(W.Button,{key:2,icon:'plus'},'Add the show')]},h('div',{style:{padding:16}},h(W.Field,{variant:'box',icon:'search',value:'paper'})),h(W.ListRow,{selected:true,title:'Paper Lanterns',sub:'Harbour Rooms, Lisbon',value:'Last night',leading:h(W.Sprite,{name:'disc'})}),h(W.ListRow,{title:'Paper Tigers (matinee)',sub:'28 Nov · Kala Hall',chevron:true,leading:h(W.Sprite,{name:'mask'})})))`,
`A window docked to the bottom of the screen, for picking one thing without leaving the page.

You provide \`title\`, \`onClose\`, the children and optionally \`footer\`. The page behind goes under \`scrim\`, one flat dark layer. Put the search box first. A Sheet never opens another Sheet.`);
add('TabBar','Windows',100,`h('div',{className:'wb-demo wb-demo--col',style:{padding:0}},h(W.TabBar,{active:'home',clock:['SAT 12','23:48']}))`,
`The taskbar at the bottom: a Log button where Start used to be, three pictured tabs and a clock.

You provide \`active\`, \`onChange\`, \`onLog\` and, if there is room, \`clock\` as two short lines. The active tab is pushed in, and its label sits lower. Log is the only accent on the bar. Add \`quiet\` on a screen that has its own \`primary\` button: Log turns cream, so there is still one accent on the screen. Drop the clock first when text is scaled up.`);
add('ListRow','Windows',260,col(`h(W.Window,{title:'Search: "paper"',flush:true},h(W.ListRow,{title:'Paper Lanterns',sub:'Act · 41 shows logged',leading:h(W.Sprite,{name:'disc'}),selected:true,value:'4.3'}),h(W.ListRow,{title:'Paperback Comedy Club',sub:'Venue · Leeds',leading:h(W.Sprite,{name:'mic'}),chevron:true}),h(W.ListRow,{title:'Paper Tigers (matinee)',sub:'Show · Kala Hall, Mumbai',leading:h(W.Sprite,{name:'mask'}),chevron:true}))`),
`One line in a list inside a \`flush\` Window, split by dashed rules.

You provide \`title\`, \`sub\`, and optionally \`leading\` (a Sprite or Avatar), \`value\` or \`chevron\`. \`selected\` inverts the row with \`select\` and \`on-select\`; only one row in a list is ever selected.`);
add('ScrollPane','Windows',230,col(`h(W.Window,{title:'Setlist',flush:true},h(W.ScrollPane,{height:160,label:'Setlist'},['Opening hours','Second song','Cardboard moon','Low tide','The long one','Leave the light','Encore'].map(function(t,i){return h(W.ListRow,{key:t,title:(i+1)+'. '+t});})))`),
`A fixed-height area with the yellow scrollbar always showing. Use it inside a window for long sub-lists such as a setlist or a guest list.

You provide \`height\`, \`label\` and the children. Screens themselves scroll normally, without the bar. Never put one ScrollPane inside another.`);
add('Button','Controls',140,row(`h(W.Button,{variant:'primary',icon:'plus'},'Log last night'),h(W.Button,{icon:'upload'},'Share'),h(W.Button,{pressed:true},'Pressed'),h(W.Button,{variant:'danger',icon:'trash'},'Delete band'),h(W.Button,{disabled:true},'Pick a show first')`),
`A moulded key that moves down 2px when pressed, at once, with no easing.

You provide the label as children, and optionally \`icon\`, \`variant\`, \`block\` and \`disabled\`.

- \`primary\` (accent): once per screen, for the thing the screen is for.
- \`default\` (surface): everything else.
- \`danger\`: deleting, blocking, leaving.
- Verb first, sentence case. A disabled button says what is missing.`);
add('IconButton','Controls',76,row(`h(W.IconButton,{icon:'heart',label:'Like'}),h(W.IconButton,{icon:'heart',label:'Liked',on:true}),h(W.IconButton,{icon:'bookmark',label:'Add to list'}),h(W.IconButton,{icon:'upload',label:'Share'}),h(W.IconButton,{icon:'plus',label:'Log',variant:'primary'})`),
`A 44px square key holding one icon. Use it where the icon is already familiar: back, close, like, more, share.

You provide \`icon\` and \`label\`, the spoken name. \`on\` keeps it pushed in for a lasting state; a liked heart also fills with \`liked\`.`);
add('Segmented','Controls',80,row(`h(W.Segmented,{label:'Range',value:'Year',options:['Month','Year','All']}),h(W.Segmented,{label:'View',value:'stack',options:[{id:'stack',icon:'bulletlist',label:'Stack'},{id:'map',icon:'map',label:'Map'},{id:'cal',icon:'calendar',label:'Year'}]})`),
`Two to four joined keys where exactly one stays down. Use it to change the range or view of the window it sits in.

You provide \`options\` (strings, or \`{id, label, icon}\`), \`value\`, \`label\` and \`onChange\`. Use the TabBar, not this, to move between screens.`);
add('Toggle','Controls',80,row(`h(W.Toggle,{on:true},'Show me as going to friends'),h(W.Toggle,null,'Weekly email')`),
`A switch with a lamp, for a setting that applies the moment it moves. The cap reads ON or OFF, so the green lamp is never the only sign.

You provide the setting's name as children, \`on\` and \`onChange\`. Use a Checkbox inside a form that has a save button.`);
add('Checkbox','Controls',90,col(`h(W.Checkbox,{checked:true},'I went with someone'),h(W.Checkbox,null,'This was a free show')`),
`A sunken box with a pixel tick, for yes-or-no answers inside a form.

You provide the statement as children, \`checked\` and \`onChange\`. Write it so a tick means yes.`);
add('Chip','Controls',80,row(`h(W.Chip,{category:'music',selected:true}),h(W.Chip,{category:'comedy'}),h(W.Chip,{category:'festival'}),h(W.Chip,{category:'theatre'}),h(W.Chip,null,'This weekend')`),
`A small key for filtering or tagging. Selected chips invert to \`select\`.

Give it a \`category\` to get the swatch and the word, or plain children for anything else. Let chips wrap onto a second line; do not scroll them sideways.`);
add('Field','Controls',250,grid(`h('div',null,h(W.Field,{label:'Where',value:'Vale Street Social'}),h(W.Field,{label:'Seat',placeholder:'Optional'}),h(W.Field,{label:'Date',value:'32 December',error:'That day does not exist.'})),h(W.Field,{variant:'box',icon:'search',label:'So I went to…',placeholder:'Act, show or venue',hint:'Typos are fine.'})`),
`A blank to fill in: a small label above, then the answer in serif on a dashed rule.

You provide \`label\`, \`value\`, \`placeholder\`, and \`hint\` or \`error\`. Use \`variant="area"\` for a note: three ruled lines that grow. Use \`variant="box"\` with the \`search\` icon for the search field and for a field that stands alone. Errors say what is wrong in plain words.`);
add('StarRating','Data',90,row(`h(W.StarRating,{value:3.5,size:36,editable:true}),h(W.StarRating,{value:4.5}),h(W.StarRating,{value:0})`),
`Five pixel stars in half steps. Use 12px multiples for \`size\` so the pixels stay square: 12, 24 or 36.

You provide \`value\`; add \`editable\` and \`onChange\` in the log flow. Tap the left half of a star for a half; arrow keys and screen readers get a slider. Stars are always five. Never show a score out of ten.`);
add('RatingBars','Data',140,col(`h(W.RatingBars,{average:'4.3',counts:[1,0,2,1,3,6,14,31,44,29]})`),
`How a show was rated: the average, then ten bars from half a star to five. The tallest bar is \`accent\`, the rest \`accent-light\`.

You provide \`average\` as text and ten \`counts\`. Hide it until a show has five ratings and show "Be the first" instead. Bar heights move in 4px steps.`);
add('BlockProgress','Data',90,col(`h(W.BlockProgress,{value:.6,label:'Printing'},'Printing your band')`),
`Progress in whole blocks, for work that takes more than a second: printing a band, sending saved drafts, exporting.

You provide \`value\` from 0 to 1 and a line of text saying what is happening. Blocks appear one at a time; the bar never slides.`);
add('Avatar','Data',76,row(`h(W.Avatar,{handle:'@noor',size:48}),h(W.Avatar,{handle:'@teo',size:48}),h(W.Avatar,{handle:'@imogen',size:48}),h(W.Avatar,{handle:'@kaz',size:48}),h(W.Avatar,{handle:'@bela',size:32})`),
`A person, drawn as a mirrored pixel pattern made from their handle and the face they picked. It is the default for everyone; no photo is needed to look finished.

You provide \`handle\` and \`size\`: 32 in rows, 48 on a profile. The colour means nothing here, so always put the handle next to it.`);
add('AvatarRow','Data',70,row(`h(W.AvatarRow,{handles:['@noor','@teo','@imogen','@kaz'],total:31})`),
`Up to four people joined edge to edge, then a count of the rest. Use it for who was there and who is going.

You provide \`handles\`, \`total\` and optionally \`max\`. People you follow come first.`);
add('Grille','Data',76,row(`h(W.Grille,null,'SIDE B'),h(W.Grille)`),
`A dotted speaker panel that fills the gap between two groups of controls. Pure ornament: at most one per screen, and only where a gap already exists.

You may give it one or two short words as children.`);
add('Icon','Pixel art',120,row(`W._icons.map(function(n){return h(W.Icon,{key:n,name:n,label:n});})`),
`A one-colour 24px pixel icon for controls. Takes the text colour around it.

You provide \`name\`, and \`label\` when no text sits beside it. Draw at 24 or 48 only. Files are in the Icons group.`);
add('Sprite','Pixel art',110,row(`W._sprites.map(function(n){return h(W.Sprite,{key:n,name:n,size:48,label:n});})`),
`A small coloured object on a 16 × 16 grid, for places and things rather than actions: tabs, categories, empty states, dialogs.

You provide \`name\`. Draw at 32, 48 or 64 so each pixel stays whole. \`disc\`, \`mic\`, \`tent\` and \`mask\` stand for the four categories. Files are in the Objects group.`);
// screens
const phones=(...a)=>`h('div',{className:'wb-demo',style:{gap:40,padding:24,justifyContent:'center'}},${a.join(',')})`;
const home=`h(W._Phone,{bar:h(W.TabBar,{active:'home'})},h(W.AppBar,{right:h(W.IconButton,{icon:'notification',label:'Notifications'})}),h('div',{className:'wb-pad'},h(W.NightCard,{name:'Noor',handle:'@noor',when:'last night',liked:true,band:${B.lanterns},note:'Cried at the second song. Would cry again.',photo:{scene:'hands',seed:'a'}}),h(W.NightCard,{name:'Teo',handle:'@teo',when:'3 Dec',band:${B.dev},note:'He forgot the ending and it was better.',photo:{scene:'stool',seed:'b'}}),h(W.NightCard,{name:'Imogen',handle:'@imogen',when:'20 Nov',band:${B.under},note:'The understudy stole it.',photo:{scene:'seats',seed:'c'}})))`;
const show=`h(W._Phone,{bar:h(W.TabBar,{active:'explore',quiet:true})},h(W.AppBar,{left:h(W.IconButton,{icon:'arrow-left',label:'Back'}),title:'Show',right:h(W.IconButton,{icon:'upload',label:'Share'})}),h('div',{className:'wb-pad'},h(W.StageFrame,{big:true,title:'Paper Lanterns',tags:['SAT 12 DEC','MUSIC'],foot:'DOORS 19:00 · HARBOUR ROOMS'},h(W.DitherPhoto,{height:170,scene:'stage',category:'music',seed:'show',alt:'Band on stage'})),h('div',{style:{display:'grid',gridTemplateColumns:'1fr auto auto',gap:8}},h(W.Button,{variant:'primary',icon:'check',block:true},'I went'),h(W.IconButton,{icon:'bookmark',label:'Add to list'}),h(W.IconButton,{icon:'map',label:'Harbour Rooms on the map'})),h(W.Window,{title:'The verdict'},h(W.RatingBars,{average:'4.3',counts:[1,0,2,1,3,6,14,31,44,29]})),h(W.Window,{title:'Who was there'},h(W.AvatarRow,{handles:['@noor','@teo','@imogen','@kaz'],total:131}))))`;
const log=`h(W._Phone,null,h(W.AppBar,{left:h(W.IconButton,{icon:'close',label:'Close'}),title:'Log a night',right:h(W.IconButton,{icon:'camera',label:'Add a photo'})}),h('div',{className:'wb-pad'},h(W.Slip,{band:Object.assign({},${B.lanterns},{date:'SAT 12 DEC 2026',rating:undefined})},h('div',{className:'wb-between'},h(W.StarRating,{value:4.5,size:36,editable:true}),h('span',{className:'pixel-32'},'4.5')),h(W.Field,{variant:'area',label:'What happened',value:'Cried at the second song. Would cry again.'}),h(W.Field,{label:'With',value:'Teo, Imogen'})),h('div',null,h(W.Checkbox,{checked:true},'Show this on my profile'),h(W.Checkbox,null,'Show the real photo on its page')),h(W.Button,{variant:'primary',block:true},'Print my band')))`;
const printed=`h(W._Phone,{time:'23:49'},h(W.AppBar,{title:'Band 0027',right:h(W.IconButton,{icon:'close',label:'Close'})}),h('div',{style:{padding:'16px 0 0'}},h('div',{style:{transform:'scale(.76)',transformOrigin:'50% 0',height:494,display:'grid',justifyContent:'center'}},h(W.ShareCard,{scene:'hands',band:Object.assign({},${B.lanterns},{date:'SAT 12 DEC 2026'}),note:'Cried at the second song. Would cry again.',handle:'@noor'}))),h('div',{className:'wb-pad',style:{gap:12}},h(W.Button,{variant:'primary',icon:'upload',block:true},'Share to Story'),h('div',{style:{display:'grid',gridTemplateColumns:'1fr 1fr',gap:8}},h(W.Button,{icon:'download'},'Save image'),h(W.Button,null,'Done'))))`;
const you=`h(W._Phone,{bar:h(W.TabBar,{active:'you'})},h(W.AppBar,{title:'You',right:h(W.IconButton,{icon:'sliders',label:'Settings'})}),h('div',{className:'wb-pad',style:{paddingTop:0}},h('div',{style:{display:'flex',gap:24,alignItems:'center'}},h(W.Pass,{size:'sm',name:'Noor Haddad',handle:'@noor',home:'Lisbon',serial:'004127'}),h(W.Stats,{stacked:true,items:[['27','this year'],['112','all time'],['41','venues']]})),h(W.Window,{title:'Bands',flush:true},h(W.BandStack,{bands:[${B.mari},${B.lanterns},${B.dev},${B.under},${B.kite},${B.salt}]}))))`;
const year=`h(W._Phone,{bar:h(W.TabBar,{active:'you'})},h(W.AppBar,{left:h(W.IconButton,{icon:'arrow-left',label:'Back'}),title:'2026'}),h('div',{className:'wb-pad'},h('div',{className:'wb-between'},h('span',{className:'pixel-48'},'27 nights'),h(W.Sprite,{name:'band',size:64})),h(W.Segmented,{label:'Range',value:'Year',options:['Month','Year','All']}),h(W.Window,{title:'2026.DSK'},h(W.YearGrid,{year:2026,nights:${nights}})),h(W.Window,{title:'Most seen',flush:true},h(W.ListRow,{title:'Paper Lanterns',sub:'Lisbon, Porto, Cork',value:'4x',leading:h(W.Sprite,{name:'disc'})}),h(W.ListRow,{title:'Harbour Rooms',sub:'Lisbon',value:'9x',leading:h(W.Sprite,{name:'home'})}))))`;
const B2={
dev:`{act:'Dev Okafor: Soft Launch',venue:'Vale Street Social, Leeds',date:'3 DEC',category:'comedy',rating:4,serial:'01'}`,
low:`{act:'Low Tide Choir',venue:'St Brannoc Hall, Cork',date:'2 MAY',category:'music',rating:5,serial:'01'}`,
ferry:`{act:'Night Ferry',venue:'Harbour Rooms, Lisbon',date:'9 JAN',category:'music',rating:4.5,serial:'02'}`,
glass:`{act:'Glass Orchard',venue:'The Old Baths, Utrecht',date:'17 OCT',category:'music',rating:4,serial:'03'}`,
priya:`{act:'Priya Nandakumar',venue:'Kala Hall, Mumbai',date:'21 MAR',category:'comedy',rating:4.5,serial:'04'}`,
tin:`{act:'Tin Parade',venue:'Pier Field, Cork',date:'15 AUG',category:'festival',rating:4,serial:'05'}`};
const welcome=`h(W._Phone,{time:'19:02'},h(W.AppBar),h('div',{className:'wb-pad'},h(W.DitherPhoto,{height:190,category:'music',scene:'booth',seed:'welcome',alt:'Someone behind the decks in front of a crowd'}),h('div',{style:{display:'grid',gap:8,margin:'-50px -24px 0 0'}},h(W.Band,Object.assign({},${B.lanterns},{size:'lg',date:'SAT 12 DEC 2026'}))),h('h2',{className:'pixel-32',style:{margin:'8px 0 0'}},'Log a night, get a band'),h('p',{className:'wb-note'},'Rate the show, say what happened, and keep the band. See where your friends went without you.'),h('div',{style:{display:'grid',gap:8,marginTop:8}},h(W.Button,{variant:'primary',block:true},'Make my pass'),h(W.Button,{block:true},'I have a pass'))))`;
const makepass=`h(W._Phone,{time:'19:03'},h(W.AppBar,{left:h(W.IconButton,{icon:'arrow-left',label:'Back'}),title:'Your pass'}),h('div',{className:'wb-pad',style:{paddingTop:0,gap:12}},h('div',{style:{display:'grid',justifyContent:'center'}},h(W.Pass,{editable:true,name:'Noor Haddad',handle:'@noor',home:'Lisbon',serial:'004127'})),h('p',{className:'wb-cap'},'Pick a face'),h(W.FacePicker,{handle:'@noor'}),h(W.Checkbox,{checked:true},'Anyone can see my bands'),h(W.Button,{variant:'primary',block:true},'Print my pass')))`;
const explore=`h(W._Phone,{bar:h(W.TabBar,{active:'explore'})},h(W.AppBar,{title:'Explore',right:h(W.IconButton,{icon:'map',label:'Map'})}),h('div',{className:'wb-pad'},h(W.Field,{variant:'box',icon:'search',placeholder:'Act, show or venue'}),h('div',{style:{display:'flex',gap:8,overflow:'hidden',margin:'0 -16px',padding:'0 16px 2px'}},['music','comedy','festival','theatre'].map(function(c){return h('div',{key:c,style:{flex:'none'}},h(W.Chip,{category:c,selected:c==='comedy'}));})),h(W.StageFrame,{title:'Dev Okafor',tags:['TONIGHT','COMEDY'],foot:'TEATRO DO CAIS · 20:00'},h(W.DitherPhoto,{height:150,scene:'mic',category:'comedy',seed:'ex',alt:'A microphone against a brick wall'})),h(W.Window,{title:'Who is going this week',flush:true},h(W.ListRow,{title:'Priya Nandakumar',sub:'Thu 17 · Teatro do Cais',value:'12',leading:h(W.Sprite,{name:'mic'})}),h(W.ListRow,{title:'Two Left Feet',sub:'Fri 18 · Harbour Rooms',value:'4',leading:h(W.Sprite,{name:'mic'})}),h(W.ListRow,{title:'The Late Shift',sub:'Sat 19 · Teatro do Cais',value:'31',leading:h(W.Sprite,{name:'mic'})}))))`;
const pick=`h(W._Phone,null,h('div',{style:{position:'relative',flex:1,minHeight:0,overflow:'hidden'}},h(W.AppBar,{right:h(W.IconButton,{icon:'notification',label:'Notifications'})}),h('div',{className:'wb-pad'},h(W.NightCard,{name:'Teo',handle:'@teo',when:'3 Dec',band:${B.dev},note:'He forgot the ending and it was better.',photo:{scene:'stool',seed:'b'}})),h(W.Sheet,{title:'So I went to…',onClose:function(){},footer:[h('span',{key:1,className:'wb-cap'},'Not here?'),h(W.Button,{key:2,icon:'plus'},'Add the show')]},h('div',{style:{padding:16}},h(W.Field,{variant:'box',icon:'search',value:'paper'})),h(W.ListRow,{selected:true,title:'Paper Lanterns',sub:'Harbour Rooms',value:'Last night',leading:h(W.Sprite,{name:'disc'})}),h(W.ListRow,{title:'Paper Lanterns',sub:'9 Oct · Casa Velha, Porto',chevron:true,leading:h(W.Sprite,{name:'disc'})}),h(W.ListRow,{title:'Paper Tigers (matinee)',sub:'28 Nov · Kala Hall',chevron:true,leading:h(W.Sprite,{name:'mask'})}),h(W.ListRow,{title:'Paperback Comedy Club',sub:'Every Tuesday · Leeds',chevron:true,leading:h(W.Sprite,{name:'mic'})}))))`;
const reply=(k,who,when,text)=>`h('div',{key:${k},style:{display:'flex',gap:12,padding:'12px 16px',borderBottom:'1px dashed var(--outline)'}},h(W.Avatar,{handle:'${who}'}),h('div',null,h('p',{className:'wb-cap'},'${who} · ${when}'),h('p',{className:'wb-note'},'${text}')))`;
const night=`h(W._Phone,{bar:h(W.TabBar,{active:'home'})},h(W.AppBar,{left:h(W.IconButton,{icon:'arrow-left',label:'Back'}),title:'Noor went to',right:h(W.IconButton,{icon:'more-horizontal',label:'More'})}),h('div',{className:'wb-pad'},h('div',null,h(W.NightPhoto,{height:190,hasOriginal:true,category:'music',scene:'hands',seed:'a',alt:'Hands up under confetti'}),h('div',{style:{margin:'-12px -8px 0',position:'relative'}},h(W.Band,Object.assign({},${B.lanterns},{size:'lg',date:'SAT 12 DEC 2026'})))),h('p',{className:'wb-note'},'They opened with the quiet one, which nobody does. By the third song the whole balcony was singing the bass line.'),h('div',{className:'wb-between'},h('p',{className:'wb-cap'},'With Teo and Imogen'),h('div',{style:{display:'flex',gap:4}},h(W.IconButton,{icon:'heart',label:'Liked',on:true}),h(W.IconButton,{icon:'bookmark',label:'Add to list'}))),h(W.Window,{title:'Replies',flush:true},${reply(1,'@teo','2h','You missed the last train for this.')},${reply(2,'@imogen','1h','Worth it.')})))`;
const list=`h(W._Phone,{bar:h(W.TabBar,{active:'explore',quiet:true})},h(W.AppBar,{left:h(W.IconButton,{icon:'arrow-left',label:'Back'}),title:'List',right:h(W.IconButton,{icon:'upload',label:'Share'})}),h('div',{className:'wb-pad'},h('div',{style:{display:'grid',gap:8}},h('h2',{className:'pixel-32',style:{margin:0}},'Openers better than the headliner'),h('p',{className:'wb-cap'},'By @imogen · 5 shows · 212 saves')),h('p',{className:'wb-note'},'Get there at doors. I mean it.'),h(W.Window,{title:'In order',flush:true},h(W.BandStack,{bands:[${B2.low},${B2.ferry},${B2.glass},${B2.priya},${B2.tin}]})),h('div',{style:{display:'grid',gridTemplateColumns:'1fr auto',gap:8}},h(W.Button,{variant:'primary',icon:'bookmark',block:true},'Save this list'),h(W.IconButton,{icon:'heart',label:'Like'}))))`;
add('ScreenHomeAndShow','Screens',830,phones(home,show),`Home and a show page, built only from the components here. Home is a stack of NightCards, two to a screen. The show page opens with the act at 32px in a StageFrame and has one accent button, "I went"; Log turns quiet.`,' width=860 page');
add('ScreenLogAndShare','Screens',830,phones(log,printed),`The log flow and what it ends in. The form is the band itself, on a Slip; "Print my band" tears it off and puts it on the share card.`,' width=860 page');
add('ScreenYouAndYear','Screens',830,phones(you,year),`A profile and its year. The pass and the counts, then the stack of bands; the year swaps the stack for the disk map.`,' width=860 page');
add('ScreenWelcomeAndPass','Screens',830,phones(welcome,makepass),`First open and sign-up. The welcome shows a real band before it asks for anything. At sign-up the person writes on the pass itself.`,' width=860 page');
add('ScreenExploreAndPick','Screens',830,phones(explore,pick),`Finding a show, and the first step of logging one. The picker is a Sheet, so the results sit near the thumb.`,' width=860 page');
add('ScreenNightAndList','Screens',830,phones(night,list),`One night on its own page, with the real photo and its replies, and a list someone made. In a list, the serial on each band is its place in the order.`,' width=860 page');
for(const r of R){fs.mkdirSync(`${C}/${r.name}`,{recursive:true});
 fs.writeFileSync(`${C}/${r.name}/preview.html`,`<!-- @dsCard group="${r.group}" height=${r.height}${r.attr} -->\n<!doctype html>\n<html lang="en">\n<head><meta charset="utf-8"><title>${r.name}</title></head>\n<body>\n<div id="root"></div>\n<script>\nvar W = window.Wristband, h = React.createElement;\nReactDOM.createRoot(document.getElementById('root')).render(${r.body});\n</script>\n</body>\n</html>\n`);
 fs.writeFileSync(`${C}/${r.name}/README.md`,r.readme+'\n')}
fs.writeFileSync(D+'/src/list.json',JSON.stringify(R.map(({name,group,body,height})=>({name,group,body,height}))));
// test pages
const css=fs.readFileSync(D+'/tokens.test.css','utf8'),F=(f,u,w)=>`@font-face{font-family:"${f}";src:url(data:font/ttf;base64,${fs.readFileSync(D+'/project/fonts/'+u).toString('base64')});font-weight:${w}}`;
const ff=F('ChiKareGo2','ChiKareGo2.ttf','400')+F('Departure Mono','DepartureMono.otf','400')+F('Redaction 50','Redaction50-Regular.ttf','400')+(process.argv[3]?'':'');
const page=(theme,sel)=>`<!doctype html><html data-theme="${theme}"><head><meta charset="utf-8"><style>${ff}${css}${fs.readFileSync(C+'/bundle.css','utf8')}.t{font:600 12px/16px system-ui;padding:12px 16px 0;color:var(--ink-muted)}</style><script src="https://cdn.jsdelivr.net/npm/react@18.3.1/umd/react.production.min.js"></script><script src="https://cdn.jsdelivr.net/npm/react-dom@18.3.1/umd/react-dom.production.min.js"></script></head><body>${sel.map(r=>`<div class="t">${r.name}</div><div id="r_${r.name}"></div>`).join('')}<script>${fs.readFileSync(C+'/bundle.js','utf8')}</script><script>var W=window.Wristband,h=React.createElement;${sel.map(r=>`ReactDOM.createRoot(document.getElementById('r_${r.name}')).render(${r.body});`).join('\n')}</script></body></html>`;
const scr=R.filter(r=>r.group==='Screens'),a=R.filter(r=>['The band','Pictures'].includes(r.group)),b=R.filter(r=>['Windows'].includes(r.group)),c=R.filter(r=>['Controls','Data','Pixel art'].includes(r.group));
for(const t of ['light','dark'])for(const [k,s] of Object.entries({scr,a,b,c}))fs.writeFileSync(`${D}/test-${k}-${t}.html`,page(t,s));
console.log(R.length,fs.statSync(D+'/test-scr-light.html').size);
