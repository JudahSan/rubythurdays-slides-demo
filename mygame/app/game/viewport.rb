# =============================================================================
# game/viewport.rb — Where the 240x360 world sits on the canvas
# =============================================================================
# Landscape (1280x720): the field is a centred column at x2 (480x720) with
#   HUD panels left and right.
# Portrait (720x1280): the field fills the width at x3 (720x1080) and the HUD
#   is a band across the top.
# Any other canvas gets the largest whole-number scale that fits.
# =============================================================================

module Bango

  class Viewport

    PORTRAIT_HUD_H = 200

    attr_reader :scale, :x, :y, :w, :h, :canvas_w, :canvas_h

    def self.for(args)
      cw = args.grid.w
      ch = args.grid.h
      @cached = nil if @cached && (@cached.canvas_w != cw || @cached.canvas_h != ch)
      @cached ||= new(cw, ch)
    end

    def initialize(cw, ch)
      @canvas_w = cw
      @canvas_h = ch
      @portrait = ch > cw
      avail_h   = @portrait ? ch - PORTRAIT_HUD_H : ch
      fit       = [cw.to_f / WORLD_W, avail_h.to_f / WORLD_H].min
      @scale    = fit >= 1 ? fit.floor : fit
      @w        = (WORLD_W * @scale).round
      @h        = (WORLD_H * @scale).round
      @x        = ((cw - @w) / 2).floor
      @y        = @portrait ? 0 : ((ch - @h) / 2).floor
    end

    def portrait?
      @portrait
    end

    def rect
      { x: @x, y: @y, w: @w, h: @h }
    end

    # --- world <-> screen -----------------------------------------------------

    def sx(wx)
      @x + wx * @scale
    end

    def sy(wy)
      @y + wy * @scale
    end

    def to_world(px, py)
      [(px - @x) / @scale.to_f, (py - @y) / @scale.to_f]
    end

    # A world-space sprite centred on (wx, wy), drawn w x h world pixels.
    def sprite(wx, wy, w, h, path, extra = nil)
      s = { x: sx(wx - w / 2.0).round, y: sy(wy - h / 2.0).round,
            w: (w * @scale).round, h: (h * @scale).round,
            path: path, scale_quality_enum: 0 }
      extra ? s.merge!(extra) : s
    end

    # --- HUD regions (screen space) ------------------------------------------

    # Landscape side panels; empty rects in portrait
    def left_panel
      portrait? ? nil : { x: 0, y: 0, w: @x, h: @canvas_h }
    end

    def right_panel
      portrait? ? nil : { x: @x + @w, y: 0, w: @canvas_w - @x - @w, h: @canvas_h }
    end

    # Portrait top band; nil in landscape
    def top_band
      portrait? ? { x: 0, y: @y + @h, w: @canvas_w, h: @canvas_h - @y - @h } : nil
    end

    # Areas outside the field that the HUD covers (also hides world overdraw)
    def masks
      if portrait?
        [top_band, { x: 0, y: -2000, w: @canvas_w, h: 2000 + @y }]
      else
        [left_panel.merge(x: -2000, w: left_panel.w + 2000),
         right_panel.merge(w: right_panel.w + 2000)]
      end
    end

    # --- Touch buttons -------------------------------------------------------

    def pause_button
      if portrait?
        { x: @canvas_w - 150, y: @canvas_h - 76, w: 130, h: 60 }
      else
        { x: 24, y: 24, w: [@x - 48, 200].min, h: 64 }
      end
    end

    # Big round special button: right panel in landscape, lower-right of
    # the field in portrait (under the right thumb).
    def special_button
      if portrait?
        r = 78
        { cx: @canvas_w - r - 24, cy: r + 40, r: r }
      else
        r = 90
        p = right_panel
        { cx: p.x + p.w / 2, cy: r + 60, r: r }
      end
    end

    def special_hit
      b = special_button
      pad = b.r + 20
      { x: b.cx - pad, y: b.cy - pad, w: pad * 2, h: pad * 2 }
    end

  end

end
