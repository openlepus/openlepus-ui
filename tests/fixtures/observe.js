import * as api from "../../browser/internal/exports.js"
export * from "../../browser/internal/exports.js"
export const host_events = (...args) => globalThis.source = api.host_events(...args)
export const host_timer = (...args) => globalThis.timer = api.host_timer(...args)
