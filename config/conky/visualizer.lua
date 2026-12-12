-- Kartu musik + batang audio dari Cava
local c = dofile(os.getenv("HOME") .. "/.config/conky/common.lua")
local N = 16
local vals, target = {}, {}
for i = 1, N do vals[i], target[i] = 0, 0 end
local last, title, artist = 0, "", ""

local function meta(key, max)
  local p = io.popen("playerctl metadata " .. key .. " 2>/dev/null")
  if not p then return "" end
  local s = p:read("*l") or ""
  p:close()
  local cut = utf8 and utf8.len(s) and utf8.offset(s, max + 1)
  if cut and cut <= #s then s = s:sub(1, cut - 1) .. "..." end
  return s
end

local function bar_color(t)
  local seg = math.max(0, math.min(1, t)) * 2
  local k = math.min(1, math.floor(seg))
  local f = seg - k
  local a, b = c.set.batang[k + 1], c.set.batang[k + 2]
  return {a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f, a[3] + (b[3] - a[3]) * f}
end

local function read_cava()
  local f = io.open(c.cava_file, "r")
  if not f then return end
  local line = f:read("*l") or ""
  f:close()
  local i = 0
  for n in line:gmatch("%d+") do
    i = i + 1
    if i <= N then target[i] = tonumber(n) end
  end
end

local function text(cr, str, y, size, weight)
  cairo_select_font_face(cr, "DejaVu Sans", CAIRO_FONT_SLANT_NORMAL, weight)
  cairo_set_font_size(cr, size)
  cairo_move_to(cr, 24, y)
  cairo_show_text(cr, str)
end

function conky_draw()
  if os.time() ~= last then   -- metadata cukup diperbarui sekali per detik
    last = os.time()
    title, artist = meta("title", 32), meta("artist", 36)
  end
  read_cava()

  c.draw(function(cr, W, H)
    c.rrect(cr, 1, 1, W - 2, H - 2, 18)
    c.color(cr, c.set.latar)
    cairo_fill_preserve(cr)
    c.color(cr, c.set.aksen, 0.9)
    cairo_set_line_width(cr, 1)
    cairo_stroke(cr)

    cairo_set_source_rgba(cr, 0.93, 0.93, 0.93, 1)
    text(cr, title ~= "" and title or "Tidak ada lagu", 40, 16, CAIRO_FONT_WEIGHT_BOLD)
    c.color(cr, c.set.artis, 1)
    text(cr, artist, 60, 12, CAIRO_FONT_WEIGHT_NORMAL)

    local pad, gap = 24, 6
    local bw = (W - pad * 2 - gap * (N - 1)) / N
    for i = 1, N do
      local t = target[i]
      if t > vals[i] then vals[i] = vals[i] + (t - vals[i]) * 0.6
      else vals[i] = vals[i] * 0.88 + t * 0.12 end
      local v = math.max(0, math.min(1, vals[i] / 100))
      local h = math.max(4, v * (H - 100))
      c.rrect(cr, pad + (i - 1) * (bw + gap), H - 22 - h, bw, h, math.min(bw / 2, h / 2))
      c.color(cr, bar_color(0.65 * v + 0.35 * (i - 1) / (N - 1)), 0.95)
      cairo_fill(cr)
    end
  end)
end
