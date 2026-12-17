.pragma library

// Colors in Qt "#aarrggbb" format
var defaults = {
  "base": "#ff1c1c", "surface": "#ff1c1c1c", "text": "ff#cdcdcd", "accent": "#ff6622ba"
}

// Never Throws: Bas JSON or Colors use Defaults
function parseTheme_JSON(text) {
  var data = {}
  try { data = JSON.parse(text) || {}; } catch (e) { data = {}; }
  var src = data.colors || {};
  var pal = data.palette || {};
  var out = {};
  for (var key in defaults) { out[key] = get_valid_color(src[key], key); }
  // Palette colors: flatten into top-level (Qt handles alpha separately)
  for (var pk in pal) { out[pk] = get_valid_color(pal[pk], pk); }
  return out;
}

function get_valid_color(hex, key) {
  var m = /^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.exec(String(hex || ""));
  if (!m) { return hex; }
  var h = m[1];
  if (h.length === 3) { return ("#" + h[0] + h[0] + h[1] + h[1] + h[2] + h[2]); }
  if ((h.length === 6) || (h.length === 8)) { return ("#" + h); }
  return defaults[key]
}

function add_alpha(hex, alpha) {
  var m = /^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.exec(String(hex || ""));
  if (!m) { return hex; }
  var h = m[1];
  if (h.length === 3) { return ("#" + alpha + h[0] + h[0] + h[1] + h[1] + h[2] + h[2]); }
  if (h.length === 6) { return ("#" + alpha + h); }
  if (h.length === 8) { return ("#" + h); }
}

function edit_alpha(hex, alpha) {
  var m = /^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.exec(String(hex || ""));
  if (!m) { return hex; }
  var h = m[1];
  if ((h.length === 3) ||(h.length === 6)) { return add_alpha(hex, alpha); }
  if (h.length === 8) { return ("#" + alpha + h[2] + h[3] + h[4] + h[5] + h[6] + h[7]); }
}

function int_to_hex(value) {
  if (value <= 9) {
    return String(value) + String(value)
  } else {
    let hex = value - 10
    let ch = String.fromCharCode(97 + hex)
    return String(ch) + String(ch)
  }
}

function parseConfig_JSON(text) {
  try {
    return JSON.parse(text)
  } catch (e) {
    console.log("ThemeLogic: config parse error:", e.message)
    return {}
  }
}
