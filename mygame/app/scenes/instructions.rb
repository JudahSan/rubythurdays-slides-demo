# =============================================================================
# scenes/instructions.rb — How to play
# Landscape: two columns. Portrait: one column.
# Depends on: ui/minimal.rb, ui/layout.rb (btn_back)
# =============================================================================

module Main

  HOW_TO_PLAY = [
    "Fly your dragon across Kenya: Savannah,",
    "Rift Valley, Mt Kenya and Nairobi.",
    "Each stage ends with a boss.",
    "Power-ups (P) raise your fire power;",
    "the red cross is an extra life.",
    "Kills charge your ROAR. It clears every",
    "bullet and hits everything on screen.",
    "Only the dragon's heart is its hitbox.",
  ]

  CONTROLS_KB = [
    ["Move",   "Arrows / WASD / stick"],
    ["Fire",   "Z / J / Space / A"],
    ["Roar",   "X / K / Shift / B"],
    ["Pause",  "Enter / Esc / Start"],
    ["Slides", "Tab"],
    ["Touch",  "M toggles touch controls"],
  ]

  CONTROLS_TOUCH = [
    ["Move",  "Drag anywhere"],
    ["Fire",  "Automatic"],
    ["Roar",  "ROAR button"],
    ["Pause", "PAUSE button"],
  ]

  def instructions_tick(args)
    lo     = layout(args)
    port   = lo.portrait?
    touch  = touch_ui?(args)
    h      = args.grid.h
    left   = port ? 56 : 96
    row    = port ? 40 : 34
    size   = port ? 2 : 1

    ink_background(args)
    text(args, left, h - 90, "How to play", 10, PAPER)
    rule(args, left + 4, h - 140, 72, ACCENT, 6)

    y = h - 200
    HOW_TO_PLAY.each do |line|
      text(args, left, y, line, size, PAPER)
      y -= row
    end

    cx = port ? left : 700
    cy = port ? y - 50 : h - 200
    text(args, cx, cy, "Controls", 3, ACCENT)
    cy -= row + 16
    (touch ? CONTROLS_TOUCH : CONTROLS_KB).each do |k, v|
      text(args, cx, cy, k, size, MUTED)
      text(args, cx + (port ? 150 : 130), cy, v, size, PAPER)
      cy -= row
    end

    text(args, left, 50, "Esc to go back", 0, MUTED)
    flat_button(args, lo.btn_back, "Back", ACCENT, 2)

    if args.inputs.keyboard.key_down.escape || args.inputs.controller_one.key_down.b ||
       button_pressed?(args, lo.btn_back)
      play_click(args)
      args.state.scene = "title"
      args.state.title_arrived_at = Kernel.tick_count
    end
  end

end
