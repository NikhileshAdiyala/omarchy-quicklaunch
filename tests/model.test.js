const test = require("node:test")
const assert = require("node:assert/strict")
const { normalizeApps, withSlot } = require("../Model.js")

test("normalizeApps pads a short/empty list to 4 slots", () => {
  assert.deepEqual(normalizeApps(undefined), ["", "", "", ""])
  assert.deepEqual(normalizeApps([]), ["", "", "", ""])
  assert.deepEqual(normalizeApps(["firefox"]), ["firefox", "", "", ""])
})

test("normalizeApps truncates anything past 4 slots", () => {
  assert.deepEqual(normalizeApps(["a", "b", "c", "d", "e"]), ["a", "b", "c", "d"])
})

test("normalizeApps drops non-string entries to empty", () => {
  assert.deepEqual(normalizeApps(["a", null, 3, {}]), ["a", "", "", ""])
})

test("withSlot sets one slot and leaves the rest untouched", () => {
  assert.deepEqual(withSlot(["a", "b", "c", "d"], 2, "x"), ["a", "b", "x", "d"])
})

test("withSlot clears a slot with an empty string", () => {
  assert.deepEqual(withSlot(["a", "b", "c", "d"], 1, ""), ["a", "", "c", "d"])
})

test("withSlot ignores an out-of-range index", () => {
  assert.deepEqual(withSlot(["a", "b", "c", "d"], 9, "x"), ["a", "b", "c", "d"])
  assert.deepEqual(withSlot(["a", "b", "c", "d"], -1, "x"), ["a", "b", "c", "d"])
})
