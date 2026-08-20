// Pure helpers for the 4-slot app list. No QML/Quickshell dependencies, so
// these can be unit tested with plain Node (see tests/model.test.js).

function normalizeApps(raw) {
  var input = Array.isArray(raw) ? raw : []
  var apps = []
  for (var i = 0; i < 4; i++) {
    var value = input[i]
    apps.push(typeof value === "string" ? value : "")
  }
  return apps
}

function withSlot(apps, index, desktopId) {
  var next = normalizeApps(apps)
  if (index < 0 || index >= next.length) return next
  next[index] = typeof desktopId === "string" ? desktopId : ""
  return next
}

if (typeof module !== "undefined") {
  module.exports = { normalizeApps: normalizeApps, withSlot: withSlot }
}
