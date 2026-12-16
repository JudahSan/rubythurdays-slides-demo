# =============================================================================
# scenes/title.rb — Title screen: one image (a dragon crossing the sun), the
#                   name, and a text menu
# Depends on: ui/minimal.rb, core/*, scenes/play.rb (begin_play, progress)
# =============================================================================

module Main

  def title_menu_items(args)
    unlocked = load_progress(args)
    start    = (args.state.start_stage || 0).clamp(0, unlocked - 1)
    args.state.start_stage = start

    items = [[:play, "Play"]]
    if unlocked > 1
      stage = Bango::STAGES[start]
      items << [:stage, "Start at  ‹ #{start + 1}  #{stage[:name].capitalize} ›"]
    end
    items + [
      [:how,    "How to play"],
      [:slides, "Slides  ‹ #{DECKS[deck_index(args)][:name]} ›"],
      [:sound,  "Sound: #{music_muted?(args) ? 'off' : 'on'}"],
      [:touch,  "Touch controls: #{touch_ui?(args) ? 'on' : 'off'}"],
      [:quit,   "Quit"],
    ]
  end

  def title_tick(args)
    load_high_score(args)
    start_menu_music(args)
    pause_music(args, false)

    port   = portrait?(args)
    w      = args.grid.w
    h      = args.grid.h
    accent = STAGE_ACCENTS[args.state.start_stage || 0]

    ink_background(args)

    # --- The one image ---------------------------------------------------------
    sun_x = port ? w / 2 : (w * 0.70).round
    sun_y = port ? (h * 0.56).round : (h * 0.52).round
    sun_r = port ? 170 : 210
    args.outputs.sprites << disc(sun_x, sun_y, sun_r, { r: accent[0], g: accent[1], b: accent[2] }, 2)
    rule(args, sun_x - sun_r - 120, sun_y - sun_r * 0.55, (sun_r + 120) * 2, INK, 10)
    rule(args, sun_x - sun_r - 60,  sun_y - sun_r * 0.75, (sun_r + 60) * 2,  INK, 6)

    t    = Kernel.tick_count
    size = port ? 160 : 200
    dx   = Math.sin(t / 90.0) * 24
    dy   = Math.sin(t / 37.0) * 10
    args.outputs.sprites << { x: sun_x - size / 2 + dx, y: sun_y - size / 2 + 20 + dy,
                              w: size, h: size, path: Bango::Sprites.dragon(t.idiv(14) % 2),
                              angle: -dx * 0.4, r: INK[0], g: INK[1], b: INK[2],
                              scale_quality_enum: 0 }

    # --- Name ------------------------------------------------------------------
    if port
      text(args, w / 2, h - 90,  "DRAGONRUBY  ·  2D GAME DEV", 0, MUTED, align: 1)
      title_word(args, w / 2, h - 170, "BANGO BIE RIDERS", 56, 1)
      menu_x, menu_y, align = w / 2, (h * 0.30).round, 1
    else
      text(args, 96, h - 80, "DRAGONRUBY  ·  2D GAME DEV", 0, MUTED)
      title_word(args, 90, h - 160, "BANGO BIE", 88, 0)
      title_word(args, 90, h - 250, "RIDERS", 88, 0)
      rule(args, 98, h - 316, 72, accent, 6)
      menu_x, menu_y, align = 124, h - 366, 0
    end

    best = args.state.high_score.to_i
    tag  = best > 0 ? "Best  #{best}" : "Four stages across Kenya"
    if port
      text(args, w / 2, 44, tag, 0, MUTED, align: 1)
    else
      text(args, w - 96, h - 80, tag, 0, MUTED, align: 2)
    end

    # --- Menu ------------------------------------------------------------------
    just_arrived = args.state.title_arrived_at == Kernel.tick_count
    picked = menu_list(args, :title, title_menu_items(args),
                       x: menu_x, y: menu_y, step: port ? 64 : 42, size: port ? 4 : 2,
                       align: align, width: port ? 520 : 440, accent: accent, locked: just_arrived)
    handle_title_pick(args, picked) if picked
  end

  def title_word(args, x, y, str, px, align)
    args.outputs.labels << { x: x, y: y, text: str, size_px: px, alignment_enum: align,
                             vertical_alignment_enum: 1,
                             r: PAPER[0], g: PAPER[1], b: PAPER[2] }.merge(font_opts)
  end

  def handle_title_pick(args, picked)
    unlocked = load_progress(args)
    case picked
    when :play
      begin_play(args, args.state.start_stage || 0)
    when :stage, :stage_right
      args.state.start_stage = ((args.state.start_stage || 0) + 1) % unlocked
    when :stage_left
      args.state.start_stage = ((args.state.start_stage || 0) - 1) % unlocked
    when :how
      args.state.scene = "instructions"
    when :slides
      toggle_slides(args)
    when :slides_left, :slides_right
      switch_deck(args, picked == :slides_left ? -1 : 1)
    when :sound
      toggle_mute(args)
    when :touch
      args.state.touch_ui = !touch_ui?(args)
    when :quit
      args.gtk.request_quit
    end
  end

  # The on-screen Slides/Back button outside the menus (slides scene only)
  def slides_button_rect(args)
    layout(args).btn_back if args.state.scene == "slides"
  end

  def slides_button_pressed?(args)
    button_pressed?(args, slides_button_rect(args))
  end

end
