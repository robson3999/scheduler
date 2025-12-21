import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    shifts: Array,
    month: Number,
    year: Number
  }

  connect() {
    const today = new Date()
    if (!this.hasMonthValue) this.monthValue = today.getMonth() + 1
    if (!this.hasYearValue) this.yearValue = today.getFullYear()
    this.render()
  }

  prevMonth() {
    if (this.monthValue === 1) {
      this.monthValue = 12
      this.yearValue -= 1
    } else {
      this.monthValue -= 1
    }
    this.render()
  }

  nextMonth() {
    if (this.monthValue === 12) {
      this.monthValue = 1
      this.yearValue += 1
    } else {
      this.monthValue += 1
    }
    this.render()
  }

  render() {
    const month = this.monthValue
    const year = this.yearValue
    const first = new Date(year, month - 1, 1)
    const last = new Date(year, month, 0)
    const startDay = first.getDay() // 0 (Sun) - 6 (Sat)

    const weeks = []
    let day = 1 - startDay
    while (day <= last.getDate()) {
      const week = []
      for (let i = 0; i < 7; i++) {
        if (day < 1 || day > last.getDate()) {
          week.push(null)
        } else {
          week.push(new Date(year, month - 1, day))
        }
        day += 1
      }
      weeks.push(week)
    }

    const monthName = first.toLocaleString(undefined, { month: 'long' })

    // build HTML
    let html = `
      <div class="bg-white rounded shadow p-4">
        <div class="flex items-center justify-between mb-4">
          <div class="flex items-center space-x-2">
            <button data-action="click->calendar#prevMonth" class="px-2 py-1 bg-gray-100 rounded hover:bg-gray-200">&lt;</button>
            <div class="text-lg font-semibold">${monthName} ${year}</div>
            <button data-action="click->calendar#nextMonth" class="px-2 py-1 bg-gray-100 rounded hover:bg-gray-200">&gt;</button>
          </div>
          <div class="text-sm text-gray-600">All shifts for the month</div>
        </div>
        <div class="grid grid-cols-7 gap-1 text-sm">
          <div class="text-center font-medium">Sun</div>
          <div class="text-center font-medium">Mon</div>
          <div class="text-center font-medium">Tue</div>
          <div class="text-center font-medium">Wed</div>
          <div class="text-center font-medium">Thu</div>
          <div class="text-center font-medium">Fri</div>
          <div class="text-center font-medium">Sat</div>
        </div>
        <div class="grid grid-cols-7 gap-2 mt-2">`

    // helper to find shifts on a given date
    const shiftsByDate = {}
    let shiftsRaw = this.shiftsValue
    if (typeof shiftsRaw === 'string') {
      try {
        shiftsRaw = JSON.parse(shiftsRaw)
      } catch (e) {
        console.error('calendar: failed to parse shifts JSON', e)
        shiftsRaw = []
      }
    }
    if (shiftsRaw && !Array.isArray(shiftsRaw) && typeof shiftsRaw === 'object') {
      shiftsRaw = Object.values(shiftsRaw)
    }
    (shiftsRaw || []).forEach(s => {
      if (!s || !s.start_time) return
      const d = new Date(s.start_time)
      const key = d.getFullYear() + '-' + (d.getMonth() + 1) + '-' + d.getDate()
      shiftsByDate[key] = shiftsByDate[key] || []
      shiftsByDate[key].push(s)
    })

    for (const week of weeks) {
      for (const dt of week) {
        if (!dt) {
          html += `<div class="min-h-[80px] border rounded p-1 bg-gray-50"></div>`
          continue
        }
        const key = dt.getFullYear() + '-' + (dt.getMonth() + 1) + '-' + dt.getDate()
        const dayShifts = shiftsByDate[key] || []
        let shiftsHtml = ''
        for (const s of dayShifts) {
          const start = s.start_time ? new Date(s.start_time) : null
          const end = s.end_time ? new Date(s.end_time) : null
          const time = start && end ? `${start.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'})}–${end.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'})}` : ''
          const user = s.user_name || ''
          shiftsHtml += `<div class="mt-1 px-2 py-1 bg-blue-50 border-l-4 border-blue-400 text-xs rounded text-blue-700">${user} ${time}</div>`
        }
        html += `<div class="min-h-[80px] border rounded p-2 bg-white">
                  <div class="text-sm font-medium mb-1">${dt.getDate()}</div>
                  <div>${shiftsHtml}</div>
                </div>`
      }
    }

    html += `</div></div>`

    this.element.querySelector('.calendar-render')?.remove()
    const container = document.createElement('div')
    container.className = 'calendar-render mt-4'
    container.innerHTML = html
    this.element.appendChild(container)
  }
}
