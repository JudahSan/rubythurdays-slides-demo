# =============================================================================
# ui/button.rb — Drawing primitives shared by the UI kit and the HUD
# Depends on: constants.rb
# =============================================================================

module Main

  def font_opts
    FONT ? { font: FONT } : {}
  end

  # Solid-filled rectangle (whole pixels for crisp edges when scaled)
  def solid(x, y, w, h, c)
    { x: x.round, y: y.round, w: w.round, h: h.round, path: :solid,
      r: c[:r], g: c[:g], b: c[:b], a: c[:a] || 255 }
  end

  # Filled circle from thin horizontal strips (no art asset needed)
  def disc(cx, cy, r, color, step = 3)
    rows = []
    dy   = -r
    while dy < r
      half = Math.sqrt(r * r - dy * dy)
      rows << solid(cx - half, cy + dy, half * 2, step, color)
      dy += step
    end
    rows
  end

  # Hollow ring from horizontal strips
  def ring(cx, cy, r, thick, color, step = 3)
    rows  = []
    inner = r - thick
    dy    = -r
    while dy < r
      mid        = dy + step / 2.0
      outer_half = Math.sqrt([r * r - mid * mid, 0].max)
      if mid.abs < inner
        inner_half = Math.sqrt(inner * inner - mid * mid)
        rows << solid(cx - outer_half, cy + dy, outer_half - inner_half, step, color)
        rows << solid(cx + inner_half, cy + dy, outer_half - inner_half, step, color)
      else
        rows << solid(cx - outer_half, cy + dy, outer_half * 2, step, color)
      end
      dy += step
    end
    rows
  end

  # One soft drop shadow so text reads over the game field.
  # The label's own r/g/b (default PAPER) is kept for the front copy.
  def with_shadow(labels)
    out = []
    labels.each do |l|
      a = l[:a] || 255
      out << l.merge(font_opts).merge(x: l.x + 2, y: l.y - 2, r: 0, g: 0, b: 0, a: (150 * a / 255).round)
      out << { r: PAPER[0], g: PAPER[1], b: PAPER[2] }.merge(l).merge(font_opts)
    end
    out
  end

end
