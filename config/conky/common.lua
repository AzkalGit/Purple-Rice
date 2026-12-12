-- Fungsi yang dipakai bersama oleh info.lua dan visualizer.lua
require 'cairo'
pcall(require, 'cairo_xlib')   -- wajib di Conky baru, diabaikan di versi lama

local M = {}
M.dir = os.getenv("HOME") .. "/.config/conky/"
M.cava_file = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/rice-cava.txt"
M.set = dofile(M.dir .. "settings.lua")

function M.color(cr, c, alpha)
  cairo_set_source_rgba(cr, c[1] / 255, c[2] / 255, c[3] / 255, alpha or c[4] or 1)
end

function M.rrect(cr, x, y, w, h, r)
  cairo_new_sub_path(cr)
  cairo_arc(cr, x + w - r, y + r,     r, -math.pi / 2, 0)
  cairo_arc(cr, x + w - r, y + h - r, r, 0, math.pi / 2)
  cairo_arc(cr, x + r,     y + h - r, r, math.pi / 2, math.pi)
  cairo_arc(cr, x + r,     y + r,     r, math.pi, 3 * math.pi / 2)
  cairo_close_path(cr)
end

-- Buat kanvas, jalankan fungsi gambar, lalu bersihkan
function M.draw(fn)
  local w = conky_window
  if w == nil or w.width == 0 or w.height == 0 then return end
  local cs = cairo_xlib_surface_create(w.display, w.drawable, w.visual, w.width, w.height)
  local cr = cairo_create(cs)
  fn(cr, w.width, w.height)
  cairo_destroy(cr)
  cairo_surface_destroy(cs)
end

return M
