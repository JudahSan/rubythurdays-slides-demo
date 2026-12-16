# =============================================================================
# game/hud.rb — Score, lives, roar meter and touch buttons
# =============================================================================
# Landscape: two side panels beside the field.
# Portrait:  one band across the top, ROAR button over the lower-right field.
# `ui` is the scene object; it brings the shared UI kit (rule, flat_button,
# disc, ring, with_shadow) from ui/minimal.rb and ui/button.rb.
# =============================================================================

module Bango

  module Hud

    PANEL_BG = Main::INK
    PAPER    = Main::PAPER
    MUTED    = Main::MUTED
    CORAL    = [255, 99, 115]

    def self.accent(play)
      Main::STAGE_ACCENTS[play.stage_index % Main::STAGE_ACCENTS.length]
    end

    def self.render(args, play, vp, ui)
      vp.masks.each do |m|
        args.outputs.sprites << m.merge(path: :solid, r: PANEL_BG[0], g: PANEL_BG[1], b: PANEL_BG[2])
      end
      edge(args, vp, accent(play))
      boss_bar(args, play, vp, ui)

      if vp.portrait?
        render_band(args, play, vp, ui)
      else
        render_left(args, play, vp, ui)
        render_right(args, play, vp, ui)
      end
      render_special_button(args, play, vp, ui) if args.state.touch_ui
    end

    # Thin accent line where the field meets the HUD
    def self.edge(args, vp, rgb)
      r = vp.rect
      c = { path: :solid, r: rgb[0], g: rgb[1], b: rgb[2] }
      if vp.portrait?
        args.outputs.sprites << c.merge(x: 0, y: r.y + r.h, w: r.w, h: 2)
      else
        args.outputs.sprites << c.merge(x: r.x - 2, y: 0, w: 2, h: vp.canvas_h)
        args.outputs.sprites << c.merge(x: r.x + r.w, y: 0, w: 2, h: vp.canvas_h)
      end
    end

    # Boss health across the top of the field
    def self.boss_bar(args, play, vp, ui)
      b = play.boss
      return unless b && !b.dead
      r    = vp.rect
      pad  = 12 * vp.scale / 2
      w    = r.w - pad * 2
      y    = r.y + r.h - pad - 10
      frac = (b.hp / b.max_hp.to_f).clamp(0, 1)
      args.outputs.sprites << { x: r.x + pad, y: y, w: w, h: 8, path: :solid, r: 0, g: 0, b: 0, a: 140 }
      args.outputs.sprites << { x: r.x + pad, y: y, w: (w * frac).round, h: 8, path: :solid,
                                r: CORAL[0], g: CORAL[1], b: CORAL[2] }
      args.outputs.labels << ui.with_shadow([lbl(r.x + pad, y - 18, play.stage[:boss][:name], -1, PAPER)])
    end

    # --- Landscape ------------------------------------------------------------

    def self.render_left(args, play, vp, ui)
      p  = vp.left_panel
      x  = 36
      top = vp.canvas_h
      labels = []

      ac = accent(play)
      labels << lbl(x, top - 60, "STAGE #{play.stage_index + 1} / #{STAGES.length}", 0, MUTED)
      labels << lbl(x, top - 100, play.stage[:name], 6, PAPER)
      labels << lbl(x, top - 140, play.stage[:place], 0, MUTED)

      labels << lbl(x, top - 230, "SCORE", 0, MUTED)
      labels << lbl(x, top - 276, play.score.to_s, 9, PAPER)
      labels << lbl(x, top - 322, "BEST  #{[play.high_score, play.score].max}", 0, MUTED)

      labels << lbl(x, top - 400, "LIVES", 0, MUTED)
      args.outputs.labels << labels
      ui.rule(args, x, top - 182, 48, ac, 4)
      lives(args, play, x, top - 450, 40)

      progress(args, x, top - 540, p.w - 72, Waves.progress(play), "STAGE PROGRESS", ui, ac)

      ui.flat_button(args, vp.pause_button, "PAUSE", ac, 1)
    end

    def self.render_right(args, play, vp, ui)
      p   = vp.right_panel
      x   = p.x + 36
      w   = p.w - 72
      top = vp.canvas_h
      pl  = play.player

      meter(args, play, x, top - 90, w, ui)
      shot_pips(args, play, x, top - 200, ui, accent(play))

      return if args.state.touch_ui

      hints = [
        ["MOVE",  "Arrows / WASD"],
        ["FIRE",  "Z / J / Space"],
        ["ROAR",  "X / K / Shift"],
        ["PAUSE", "Enter / Esc"],
        ["SLIDES", "Tab"],
      ]
      labels = []
      hints.each_with_index do |(k, v), i|
        y = top - 320 - i * 40
        labels << lbl(x, y, k, 0, MUTED)
        labels << lbl(x + 110, y, v, 0, PAPER)
      end
      args.outputs.labels << labels
    end

    # --- Portrait ---------------------------------------------------------------

    def self.render_band(args, play, vp, ui)
      band = vp.top_band
      x    = 24
      top  = band.y + band.h
      labels = []

      labels << lbl(x, top - 36, "SCORE", -1, MUTED)
      labels << lbl(x, top - 74, play.score.to_s, 7, PAPER)
      labels << lbl(vp.canvas_w / 2, top - 36, "STAGE #{play.stage_index + 1} / #{STAGES.length}", -1, MUTED, 1)
      labels << lbl(vp.canvas_w / 2, top - 72, play.stage[:name], 4, PAPER, 1)
      args.outputs.labels << labels

      ui.flat_button(args, vp.pause_button, "PAUSE", accent(play), 1)

      lives(args, play, x, band.y + 46, 44)
      meter(args, play, vp.canvas_w / 2 - 40, band.y + 40, vp.canvas_w / 2 + 16, ui, compact: true)
      progress(args, 0, band.y + 6, vp.canvas_w, Waves.progress(play), nil, ui, accent(play))
    end

    # --- Pieces -----------------------------------------------------------------

    def self.lbl(x, y, text, size, rgb, align = 0)
      { x: x, y: y, text: text, size_enum: size, alignment_enum: align,
        vertical_alignment_enum: 1, r: rgb[0], g: rgb[1], b: rgb[2] }
    end

    def self.lives(args, play, x, y, size)
      play.lives.clamp(0, 8).times do |i|
        args.outputs.sprites << { x: x + i * (size + 4), y: y - size / 2, w: size, h: size,
                                  path: Sprites.dragon(0), scale_quality_enum: 0 }
      end
    end

    def self.progress(args, x, y, w, frac, label, ui, rgb)
      ui.rule(args, x, y, w, Main::SURFACE, 6)
      ui.rule(args, x, y, (w * frac).round, rgb, 6)
      return unless label
      args.outputs.labels << lbl(x, y + 28, label, -1, MUTED)
    end

    def self.meter(args, play, x, y, w, ui, compact: false)
      pl    = play.player
      max   = Tuning[:special_max]
      frac  = (pl.special / max.to_f).clamp(0, 1)
      ready = Player.special_ready?(pl)
      pulse = ready ? (Math.sin(Kernel.tick_count / 5.0) * 0.5 + 0.5) : 0
      col   = ready ? [255, (150 + 90 * pulse).round, 80] : CORAL
      h     = compact ? 14 : 18

      ui.rule(args, x, y - h / 2, w, Main::SURFACE, h)
      ui.rule(args, x, y - h / 2, (w * frac).round, col, h)

      text = ready ? (args.state.touch_ui ? "ROAR READY - TAP ROAR" : "ROAR READY") : "ROAR"
      args.outputs.labels << lbl(x, y + h + (compact ? 8 : 14), text, compact ? -1 : 1, ready ? col : MUTED)
    end

    def self.shot_pips(args, play, x, y, ui, rgb)
      max = Tuning[:max_shot_level]
      args.outputs.labels << lbl(x, y + 40, "FIRE POWER", 1, MUTED)
      max.times do |i|
        on = i < play.player.shot_level
        ui.rule(args, x + i * 56, y - 12, 46, on ? rgb : Main::SURFACE, 18)
      end
    end

    def self.render_special_button(args, play, vp, ui)
      b     = vp.special_button
      ready = Player.special_ready?(play.player)
      held  = ui.button_down?(args, vp.special_hit)
      face  = ready ? { r: 255, g: 122, b: 30, a: 235 } : { r: 120, g: 70, b: 60, a: 150 }
      r     = held ? b.r - 5 : b.r
      args.outputs.sprites << ui.disc(b.cx, b.cy, b.r + 10, { r: 0, g: 0, b: 0, a: 90 }, 6)
      args.outputs.sprites << ui.disc(b.cx, b.cy, r, face, 6)
      args.outputs.sprites << ui.ring(b.cx, b.cy, r, 4, { r: 255, g: 235, b: 190, a: ready ? 230 : 90 }, 6)
      args.outputs.labels << ui.with_shadow([lbl(b.cx, b.cy, "ROAR", 5, [255, 255, 255], 1)])
    end

  end

end
