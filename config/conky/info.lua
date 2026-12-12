-- Latar panel info dan garis indikator CPU/GPU/RAM
local c = dofile(os.getenv("HOME") .. "/.config/conky/common.lua")

function conky_draw_bg()
  c.draw(function(cr, w, h)
    c.rrect(cr, 2, 2, w - 4, h - 4, 14)
    c.color(cr, c.set.latar)
    cairo_fill_preserve(cr)
    cairo_set_line_width(cr, 2)
    c.color(cr, c.set.aksen, 0.95)
    cairo_stroke(cr)
  end)
end

function conky_draw_line()
  c.draw(function(cr)
    cairo_set_line_width(cr, 2)
    cairo_set_source_rgba(cr, 0.655, 0.545, 0.980, 0.9)
    for _, y in ipairs({77, 104, 130}) do   -- tengah garis CPU, GPU, RAM
      cairo_move_to(cr, 188, y - 7.5)
      cairo_line_to(cr, 188, y + 7.5)
      cairo_stroke(cr)
    end
  end)
end
