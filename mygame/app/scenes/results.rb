# =============================================================================
# scenes/results.rb — End of a run: GAME OVER or ALL CLEAR, score, best
# Depends on: ui/minimal.rb, scenes/play.rb
# =============================================================================

module Main

  RESULTS_INPUT_DELAY = 45   # frames before the menu accepts input

  def results_tick(args)
    res = args.state.results
    return exit_to_menu(args) unless res

    port   = portrait?(args)
    w      = args.grid.w
    h      = args.grid.h
    x      = port ? w / 2 : 120
    align  = port ? 1 : 0
    accent = res.cleared ? STAGE_ACCENTS[3] : STAGE_ACCENTS[res.stage_index]

    ink_background(args)

    text(args, x, h - 120, res.cleared ? "ALL FOUR STAGES" : "STAGE #{res.stage_index + 1}  ·  #{res.stage}",
         1, MUTED, align: align)
    title_word(args, x, h - 210, res.cleared ? "ALL CLEAR" : "GAME OVER", port ? 84 : 110, align)
    rule(args, port ? x - 36 : x + 6, h - 290, 72, accent, 6)

    score_y = h - 360
    text(args, x, score_y, res.score.to_s, 14, PAPER, align: align)
    best = res.new_record ? "New best" : "Best  #{res.high_score}"
    text(args, x, score_y - 64, best, 2, res.new_record ? accent : MUTED, align: align)

    items = if res.cleared
              [[:again, "Play again"], [:title, "Title"]]
            else
              [[:retry, "Retry stage #{res.stage_index + 1}"], [:again, "Start over"], [:title, "Title"]]
            end
    locked = Kernel.tick_count - res.at < RESULTS_INPUT_DELAY
    picked = menu_list(args, :results, items, x: port ? x : x + 4, y: port ? h * 0.36 : 230,
                       step: port ? 66 : 50, size: port ? 4 : 3, align: align, width: 440,
                       accent: accent, locked: locked)
    picked = :title if !locked && (args.inputs.keyboard.key_down.escape || args.inputs.keyboard.key_down.q)

    case picked
    when :retry then begin_play(args, res.stage_index)
    when :again then begin_play(args, 0)
    when :title then exit_to_menu(args)
    end
  end

end
