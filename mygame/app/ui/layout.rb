# =============================================================================
# ui/layout.rb — Screen layout for menus, pause, results and instructions
# (the playfield and HUD are laid out by game/viewport.rb)
# =============================================================================
# DragonRuby always works in a fixed logical canvas (1280x720 landscape, or
# 720x1280 portrait when orientation=landscape,portrait is set in metadata).
# ALL coordinates in this file are computed from args.grid.w / args.grid.h so
# that every scene, HUD element, and button adapts automatically when the
# canvas dimensions change on rotation or browser resize.
#
# Usage:
#   lo = layout(args)
#   flat_button(args, lo.btn_back, "Back")
#   lo.portrait?   # => true when h > w
#   lo.cx          # => horizontal centre
#   lo.cy          # => vertical centre
#
# Every value is a simple number or a {x:, y:, w:, h:} hash so it slots
# directly into the existing draw_button / button_pressed? helpers.
# =============================================================================

module Main

  # ---------------------------------------------------------------------------
  # Layout struct — computed once per frame, cached on args.state
  # ---------------------------------------------------------------------------

  class Layout
    attr_reader :w, :h, :cx, :cy, :portrait

    def initialize(w, h)
      @w  = w
      @h  = h
      @cx = w / 2
      @cy = h / 2
      @portrait = h > w
    end

    alias portrait? portrait

    # -------------------------------------------------------------------------
    # Back button (slides + instructions screen) — bottom-right corner
    # -------------------------------------------------------------------------

    def btn_back
      bw = portrait? ? 140 : 170
      { x: @w - bw - 10, y: 10, w: bw, h: 76 }
    end

  end

  # ---------------------------------------------------------------------------
  # layout(args) — returns a cached Layout for the current canvas size.
  # Recalculates automatically when the canvas dimensions change (rotation).
  # ---------------------------------------------------------------------------

  def layout(args)
    w = args.grid.w
    h = args.grid.h

    # Invalidate cache on dimension change (handles rotation mid-session)
    cached = args.state.layout_cache
    if cached.nil? || cached.w != w || cached.h != h
      args.state.layout_cache = Layout.new(w, h)
    end

    args.state.layout_cache
  end

end
