# =============================================================================
# ui/minimal.rb — The flat, minimal UI kit used by every screen
# =============================================================================
# One dark ink background, warm off-white text, one accent colour at a time,
# thin rules, text menus. No glows, gradients or bevels.
# Depends on: constants.rb (palette), core/input.rb, core/audio.rb
# =============================================================================

module Main

  # Full-screen flat background (covers letterbox areas too)
  def ink_background(args, rgb = INK)
    args.outputs.background_color = rgb
    args.outputs.sprites << { x: -2000, y: -2000, w: args.grid.w + 4000, h: args.grid.h + 4000,
                              path: :solid, r: rgb[0], g: rgb[1], b: rgb[2] }
  end

  def text(args, x, y, str, size, rgb = PAPER, align: 0, a: 255)
    args.outputs.labels << { x: x, y: y, text: str, size_enum: size,
                             alignment_enum: align, vertical_alignment_enum: 1,
                             r: rgb[0], g: rgb[1], b: rgb[2], a: a }.merge(font_opts)
  end

  def rule(args, x, y, w, rgb = ACCENT, h = 4, a = 255)
    args.outputs.sprites << { x: x, y: y, w: w, h: h, path: :solid,
                              r: rgb[0], g: rgb[1], b: rgb[2], a: a }
  end

  # Thin rectangle outline
  def frame_rect(args, rect, rgb, t = 2, a = 255)
    c = { path: :solid, r: rgb[0], g: rgb[1], b: rgb[2], a: a }
    args.outputs.sprites << [
      c.merge(x: rect.x, y: rect.y, w: rect.w, h: t),
      c.merge(x: rect.x, y: rect.y + rect.h - t, w: rect.w, h: t),
      c.merge(x: rect.x, y: rect.y, w: t, h: rect.h),
      c.merge(x: rect.x + rect.w - t, y: rect.y, w: t, h: rect.h),
    ]
  end

  def mouse_over?(args, rect)
    m = args.inputs.mouse
    m.x >= rect.x && m.x <= rect.x + rect.w && m.y >= rect.y && m.y <= rect.y + rect.h
  end

  # ---------------------------------------------------------------------------
  # menu_list — a vertical text menu driven by keys, gamepad, mouse or touch
  # ---------------------------------------------------------------------------
  # items: [[key, label], ...]. Returns the key activated this frame (or nil).
  # Up/Down (W/S, d-pad) move the selection; Enter / Z / Space / A activate;
  # hovering selects and clicking or tapping activates.
  # Left/Right on the selected item return :"<key>_left" / :"<key>_right".
  def menu_list(args, id, items, x:, y:, step: 56, size: 4, align: 0, width: 420,
                accent: ACCENT, locked: false)
    sel_store = (args.state.menu_sel ||= {})
    sel = (sel_store[id] || 0).clamp(0, items.length - 1)
    kb  = args.inputs.keyboard
    pad = args.inputs.controller_one
    picked = nil

    rects = items.each_with_index.map do |_, i|
      rx = align == 1 ? x - width / 2 : x - 28
      { x: rx, y: y - i * step - step / 2, w: width, h: step }
    end

    unless locked
      sel -= 1 if kb.key_down.up || kb.key_down.w || pad.key_down.up
      sel += 1 if kb.key_down.down || kb.key_down.s || pad.key_down.down
      sel  = sel % items.length

      rects.each_with_index do |r, i|
        sel = i if args.inputs.mouse.moved && mouse_over?(args, r)
        if button_pressed?(args, r)
          sel    = i
          picked = items[i][0]
        end
      end

      key = items[sel][0]
      picked ||= key if kb.key_down.enter || kb.key_down.z || kb.key_down.j ||
                        kb.key_down.space || pad.key_down.a
      picked ||= :"#{key}_left"  if kb.key_down.left  || kb.key_down.a || pad.key_down.left
      picked ||= :"#{key}_right" if kb.key_down.right || kb.key_down.d || pad.key_down.right
    end
    sel_store[id] = sel

    items.each_with_index do |(_, label), i|
      yy  = y - i * step
      on  = i == sel
      col = on ? accent : MUTED
      text(args, x, yy, label, size, on ? PAPER : col, align: align)
      next unless on
      if align == 1
        w = (args.gtk.calcstringbox(label, size)[0] rescue label.length * 14)
        rule(args, x - w / 2, yy - step / 2 + 8, w, accent, 3)
      else
        rule(args, x - 28, yy - 12, 6, accent, 24)
      end
    end

    play_click(args) if picked
    picked
  end

  # ---------------------------------------------------------------------------
  # Flat button (used where a menu does not fit: HUD, slides Back, touch)
  # ---------------------------------------------------------------------------
  def flat_button(args, rect, label, rgb = ACCENT, size = 2)
    down = button_down?(args, rect) || mouse_over?(args, rect)
    if down
      rule(args, rect.x, rect.y, rect.w, rgb, rect.h)
      text(args, rect.x + rect.w / 2, rect.y + rect.h / 2, label, size, INK, align: 1)
    else
      frame_rect(args, rect, rgb, 2)
      text(args, rect.x + rect.w / 2, rect.y + rect.h / 2, label, size, rgb, align: 1)
    end
  end

end
