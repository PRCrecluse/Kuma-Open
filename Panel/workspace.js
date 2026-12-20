// Shared presentation only. Callers supply escaped text and rendered controls.
// This layer has no network, device, billing, or credential access.
const WorkspaceView = Object.freeze({
  overview({ badge, action, stats, history, tasks, deviceNote, devices, feature }) {
    return `<div class="toolbar"><div class="flex"><h1>Dashboard</h1>${badge}</div>${action}</div>
      <div class="stats">${stats}</div>
      <div class="duo"><div>
        <div class="line headerrow"><h2>任务队列</h2>${history}</div>
        ${tasks}
        <div class="sep"></div>
        <div class="headerrow line"><h2>设备</h2><small>${deviceNote}</small></div>
        <div class="devices">${devices}</div>
      </div><div class="feature stage">${feature}</div></div>`
  },
  metric({button, key, label, icon, next, number, detail, extra = ''}) {
    return button(key,
      `<div class="line"><span class="flex">${icon}${label}</span>${next}</div>
       <div class="line"><strong>${number}</strong>${extra}</div><small>${detail}</small>`, 'stat')
  },
  frame({brand, navigation, utilities, body}) {
    return `<aside>${brand}${navigation}<div class="spacer"></div>${utilities}</aside><main>${body}</main>`
  },
  focus({controls, stage, preview = false}) {
    return `<div class="tool ${preview ? 'preview' : ''}">${controls}${stage}</div>`
  },
  review({title, badge, card, note, action}) {
    return `<div class="line"><b class="title">${title}</b>${badge}</div>
      <div class="stack"><div class="thin">${card}</div></div>
      <div class="line"><small>${note}</small>${action}</div>`
  }
})
