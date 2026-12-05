/** Format a UTC instant. Allocation policy is separate from formatting. */
export function format(date = new Date()) {
  if (!(date instanceof Date) || !Number.isFinite(date.getTime()) || date.getUTCFullYear() < 1 || date.getUTCFullYear() > 9999) throw new RangeError('ChronoVer requires a valid date in years 0001–9999.');
  return date.toISOString().replace(/[-:T]/g, '.').replace(/Z$/, '');
}
export function isValid(version) {
  if (typeof version !== 'string' || version.length !== 23 || !/^[0-9]{4}\.(0[1-9]|1[0-2])\.(0[1-9]|[12][0-9]|3[01])\.([01][0-9]|2[0-3])\.[0-5][0-9]\.[0-5][0-9]\.[0-9]{3}$/.test(version)) return false;
  const [y, m, d, h, min, s, ms] = version.split('.').map(Number);
  if (y === 0) return false;
  const date = new Date(0);
  date.setUTCFullYear(y, m - 1, d);
  date.setUTCHours(h, min, s, ms);
  return format(date) === version;
}
/** Single-process example: persist the last assignment and coordinate other producers externally. */
export function createAllocator(last = null) {
  if (last !== null && !isValid(last)) throw new RangeError('Invalid previous version.');
  return function allocate(date = new Date()) {
    const next = format(date);
    if (last !== null && next <= last) throw new RangeError('Clock has not advanced past the previous assignment.');
    last = next;
    return next;
  };
}
