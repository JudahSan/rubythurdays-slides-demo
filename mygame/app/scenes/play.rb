# =============================================================================
# scenes/play.rb — The "play" scene: runs Bango::Play, moves between stages,
#                  pause menu, saved best score and stage progress
# Depends on: game/*, core/*, ui/minimal.rb
# =============================================================================

module Main

  HIGH_SCORE_FILE = "bango-high-score.txt"
  PROGRESS_FILE   = "bango-progress.txt"   # number of stages unlocked

  def load_high_score(args)
    args.state.high_score ||= args.gtk.read_file(HIGH_SCORE_FILE).to_i
  end

  def save_high_score(args, score)
    return unless score > load_high_score(args)
    args.state.high_score = score
    args.gtk.write_file(HIGH_SCORE_FILE, score.to_s)
  end

  def load_progress(args)
    args.state.unlocked ||= args.gtk.read_file(PROGRESS_FILE).to_i.clamp(1, Bango::STAGES.length)
  end

  def unlock_stage(args, count)
    return if count <= load_progress(args)
    args.state.unlocked = count.clamp(1, Bango::STAGES.length)
    args.gtk.write_file(PROGRESS_FILE, args.state.unlocked.to_s)
  end

  # Starts a fresh run at the given stage
  def begin_play(args, stage_index = 0)
    args.state.play    = Bango::Play.create(stage_index: stage_index, high_score: load_high_score(args))
    args.state.paused  = false
    args.state.drag_at = nil
    args.state.results = nil
    start_gameplay_music(args)
    pause_music(args, false)
    args.state.scene = "play"
  end

  def exit_to_menu(args)
    args.state.play   = nil
    args.state.paused = false
    args.state.scene  = "title"
    args.state.title_arrived_at = Kernel.tick_count
  end

  def set_paused(args, paused)
    args.state.paused    = paused
    args.state.paused_at = Kernel.tick_count if paused
    args.state.drag_at   = nil
    args.state.menu_sel[:pause] = 0 if paused && args.state.menu_sel
    pause_music(args, paused)
  end

  # ---------------------------------------------------------------------------
  # play_tick
  # ---------------------------------------------------------------------------

  def play_tick(args)
    begin_play(args) unless args.state.play
    play = args.state.play
    vp   = Bango::Viewport.for(args)

    if args.state.paused
      render_play(args, play, vp)
      pause_menu(args, play)
      return
    end

    ctl = Bango::Controls.read(args, vp)
    if ctl.pause
      set_paused(args, true)
      play_click(args)
    end

    result = Bango::Play.update(play, ctl)
    play.sounds.each { |s| play_sfx(args, s) }
    play.sounds.clear

    render_play(args, play, vp)
    stage_finished(args, play, result) if result
  end

  def render_play(args, play, vp)
    args.outputs.background_color = INK
    args.outputs.sprites << Bango::Play.render(play, vp)
    Bango::Effects.render_labels(args, play, vp, self)
    Bango::Hud.render(args, play, vp, self)
  end

  def stage_finished(args, play, result)
    if result == :clear && !Bango::Play.last_stage?(play)
      nxt = play.stage_index + 1
      unlock_stage(args, nxt + 1)
      args.state.play = Bango::Play.create(stage_index: nxt, high_score: load_high_score(args), carry: play)
      return
    end
    finish_run(args, play, result)
  end

  def finish_run(args, play, result)
    save_high_score(args, play.score)
    args.state.results = {
      cleared:     result == :clear,
      score:       play.score,
      stage_index: play.stage_index,
      stage:       play.stage[:name],
      high_score:  args.state.high_score,
      new_record:  play.score >= args.state.high_score && play.score > 0,
      at:          Kernel.tick_count,
    }
    args.state.play  = nil
    args.state.scene = "results"
    pause_music(args, true)
  end

  # ---------------------------------------------------------------------------
  # Pause menu
  # ---------------------------------------------------------------------------

  def pause_menu(args, play)
    port = portrait?(args)
    cx   = args.grid.w / 2
    top  = port ? args.grid.h * 0.66 : args.grid.h * 0.74

    args.outputs.sprites << { x: -2000, y: -2000, w: args.grid.w + 4000, h: args.grid.h + 4000,
                              path: :solid, r: INK[0], g: INK[1], b: INK[2], a: 225 }
    accent = STAGE_ACCENTS[play.stage_index]
    text(args, cx, top, "Paused", 10, PAPER, align: 1)
    text(args, cx, top - 56, "Stage #{play.stage_index + 1}  ·  #{play.stage[:name].capitalize}", 1, MUTED, align: 1)

    items = [
      [:resume, "Resume"],
      [:sound,  "Sound: #{music_muted?(args) ? 'off' : 'on'}"],
      [:touch,  "Touch controls: #{touch_ui?(args) ? 'on' : 'off'}"],
      [:slides, "Slides"],
      [:menu,   "Quit to title"],
    ]
    just = args.state.paused_at == Kernel.tick_count
    kb   = args.inputs.keyboard
    picked = menu_list(args, :pause, items, x: cx, y: top - 150, step: port ? 66 : 52,
                       size: port ? 4 : 3, align: 1, width: 460, accent: accent, locked: just)
    picked = :resume if !just && (kb.key_down.escape || args.inputs.controller_one.key_down.start)

    case picked
    when :resume then set_paused(args, false)
    when :sound  then toggle_mute(args)
    when :touch  then args.state.touch_ui = !touch_ui?(args)
    when :slides then toggle_slides(args)
    when :menu   then exit_to_menu(args)
    end
  end

end
