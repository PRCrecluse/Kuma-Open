// Offline navigation demo. All device state lives in this tab.
const root = document.getElementById('root')
const devices = [
  {name:'iPhone 01', model:'iPhone 15 Pro', time:'09:41', input:'蓝牙', theme:'lagoon'},
  {name:'iPhone 02', model:'iPhone 16 Pro', time:'13:20', input:'USB 触控 · 实验性', theme:'iris'},
  {name:'iPhone 03', model:'iPhone 15', time:'17:36', input:'蓝牙', theme:'dune'}
]
const paths = {
  home:'M3 3h7v7H3z M14 3h7v7h-7z M3 14h7v7H3z M14 14h7v7h-7z',
  grid:'M8 2h8q3 0 3 3v14q0 3-3 3H8q-3 0-3-3V5q0-3 3-3z M10 18h4',
  arrow:'M4 12h16m-6-6 6 6-6 6', next:'M9 6l6 6-6 6',
  back:'M20 12H4m6 6-6-6 6-6', reset:'M3 11a9 9 0 1 1 2 7 M3 4v7h7',
  history:'M3 12a9 9 0 1 0 9-9 10 10 0 0 0-9 6M3 3v6h6 M12 7v5l4 2',
  batch:'M2 7l10-5 10 5-10 5z M2 12l10 5 10-5 M2 17l10 5 10-5',
  focus:'M3 9V3h6m6 0h6v6m0 6v6h-6m-6 0H3v-6 M8 8h8v8H8z',
  screen:'M3 4h18v13H3z M12 17v4m-5 0h10',
  keys:'M2 5h20v14H2z M6 10h1m4 0h2m4 0h1M8 14h8'
}
const icon = key => `<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
  stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${paths[key]}"/></svg>`
const button = (action, content, classes='') =>
  `<button type="button" data-action="${action}" class="${classes}">${content}</button>`
const chip = text => `<span class="pill ok"><i class="dot"></i>${text}</span>`
const preview = '<span class="pill"><i class="dot"></i>离线演示</span>'
let selected = 0
let page = 'home'
let events = []

function deviceList() {
  return devices.map((d,i) => button('focus-'+i,
    icon('grid') + `<b>${d.name}</b><i class="dot"></i>`, 'dev')).join('')
}

function dashboard() {
  const current = devices[selected]
  const stats = [
    ['grid','在线设备',devices.length,'grid','本次发现 3 台示例设备'],
    ['grid','已收到画面',devices.length,'screen','查看所有设备画面'],
    ['history','本次操作',events.length,'history','查看操作记录']
  ].map(([key,label,number,symbol,detail]) => WorkspaceView.metric({
    button, key, label, number, detail, icon:icon(symbol), next:icon('next'),
    extra:key==='grid'?'<span class="seg"><i class="green"></i><i class="green"></i><i class="green"></i></span>':''
  })).join('')
  const tasks = [
    ['grid','单机面板','平铺查看设备，选择一台聚焦','grid','lilac'],
    ['batch','批量任务','选择设备，预览截图清单','batch','blue'],
    ['history','操作记录','查看本次离线演示的操作','history','mint']
  ].map(([key,name,note,symbol,tint]) => button(key,
    `<span class="ico ${tint}">${icon(symbol)}</span><span class="grow"><b>${name}</b><small>${note}</small></span>${icon('next')}`, 'task')).join('')
  const feature = WorkspaceView.review({
    title:'当前设备', badge:chip('已连接'),
    card:`<div class="flex"><span class="avatar">${icon('grid')}</span><div><b>${current.name}</b><small>${current.model} · USB 投屏</small></div></div>
          <div class="file"><span class="avatar green-key">${icon('keys')}</span><div><b>${current.input}</b><small>输入方式 · 示例</small></div></div>`,
    action:button('focus-'+selected,'查看设备'+icon('arrow'),'primary mini'),note:'仅使用示例数据'
  })
  return '<div class="pad">'+WorkspaceView.overview({
    badge:preview, action:button('grid',icon('grid')+'单机面板'+icon('arrow'),'primary mini'),
    stats, tasks, history:'', feature, deviceNote:'点击设备进入聚焦',devices:deviceList()
  })+'</div>'
}

function phone(d) {
  return `<span class="handset ${d.theme}"><span class="wall">
    <span class="sensor"></span><span class="day">12 月 17 日　星期四</span><strong>${d.time}</strong>
    <span class="sun"></span><svg viewBox="0 0 300 410" preserveAspectRatio="none" aria-hidden="true">
      <path fill="var(--a)" d="M0 80 Q80 -42 185 64 T350 45V410H0Z"/>
      <path fill="var(--b)" d="M0 88 Q91 222 180 135 T330 110V410H0Z"/>
      <path fill="var(--c)" d="M0 197 Q77 115 175 202 T327 179V410H0Z"/>
      <path fill="var(--d)" d="M0 231 Q84 327 174 245 T349 220V410H0Z"/>
    </svg><span class="sample">离线示例 · ${d.name}</span></span></span>`
}
function grid() {
  const cards = devices.map((d,i) => button('focus-'+i,
    `<span class="line"><b><i class="dot"></i> ${d.name}</b>${icon('focus')}</span>
     <small>USB 投屏　·　${d.input}</small>${phone(d)}<span class="open">${icon('focus')}聚焦设备</span>`,
    'device-card'+(i===selected?' current':''))).join('')
  return `<div class="pad grid-view"><div class="toolbar"><div class="flex"><h1>单机面板</h1>${preview}</div>
    ${button('home',icon('back')+'Dashboard','plain mini')}</div>
    <div class="line grid-caption"><b>设备平铺</b><small>3 台设备　·　点击画面聚焦</small></div>
    <div class="spread">${cards}</div></div>`
}
function focus() {
  const d = devices[selected]
  const controls = `<div class="bar"><div class="line"><h2>单机面板</h2>${preview}</div>
    ${button('grid',icon('home')+'返回设备平铺','plain wide')}
    <div class="soft"><div class="line"><b>${d.name}</b>${chip('已连接')}</div><small>${d.model} · USB 投屏</small></div>
    <div class="soft"><small>输入方式</small><b>${d.input}</b></div><h3>切换设备</h3>
    ${devices.map((item,i)=>button('focus-'+i, icon('grid')+`<span class="grow">${item.name}</span>`+
      (i===selected?chip('当前设备'):icon('next')), 'task'+(i===selected?' selected':''))).join('')}
    <small>预览仅使用示例画面，不连接或控制手机。</small></div>`
  return WorkspaceView.focus({controls,stage:`<div class="stage solo">${phone(d)}</div>`})
}

const chosen = new Set()
function secondary() {
  const history = page==='history'
  const rows = history ? events.map((text,i)=>`<div class="task"><span class="ico mint">${events.length-i}</span>${text}</div>`).join('') :
    devices.map((d,i)=>button('toggle-'+i, icon('grid')+`<b class="grow">${d.name}</b>`+
      (chosen.has(i)?chip('已选择'):'选择'), 'task')).join('')
  return `<div class="pad"><div class="toolbar"><h1>${history?'操作记录':'批量任务'}</h1>
    ${button('home',icon('back')+'Dashboard','plain mini')}</div><div class="summary soft">
    ${history?'本次离线演示的最近 50 条记录':'截图清单预览 · 已选 '+chosen.size+' 台，不写入文件'}</div>
    ${rows || '<small>还没有操作记录</small>'}</div>`
}
function render() {
  const nav = [['home','Dashboard'],['grid','单机面板'],['batch','批量任务'],['history','操作记录']]
  const active = page==='focus'?'grid':page
  root.innerHTML = WorkspaceView.frame({
    brand:'<div class="brand"><img src="../Resources/AppIcon.png" alt=""><span>Kuma</span></div>',
    navigation:nav.map(([key,name])=>button(key,icon(key)+'<span>'+name+'</span>','nav '+(key===active?'active':''))).join(''),
    utilities:'<div class="footpad"><small>样例工作区</small></div>'+button('reset',icon('reset')+'<span>重置演示</span>','nav extra'),
    body:page==='home'?dashboard():page==='grid'?grid():page==='focus'?focus():secondary()
  })
  root.querySelector('.nav.active').setAttribute('aria-current','page')
}
root.addEventListener('click', e=>{
  const target=e.target.closest('button[data-action]')
  if(!target)return
  const [key,index]=target.dataset.action.split('-')
  const i=Number(index)
  let event
  if(key==='reset'){selected=0;events=[];chosen.clear();page='home'}
  else if(key==='toggle'){
    if(chosen.has(i))chosen.delete(i)
    else chosen.add(i)
    event=(chosen.has(i)?'已选择 ':'取消选择 ')+devices[i].name
  } else {
    if(key==='focus'){selected=i;event='聚焦 '+devices[i].name}
    if(key==='grid')event='查看设备平铺'
    page=key
  }
  if(event)events=[event,...events].slice(0,50)
  render()
})
document.addEventListener('keydown',e=>{
  if(e.key==='Escape')root.querySelector(page==='focus'?'[data-action="grid"]': '[data-action="home"]').click()
})
render()
