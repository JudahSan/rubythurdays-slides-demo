# =============================================================================
# main.rb — Load order and the scene dispatcher
# =============================================================================
#   constants.rb        UI palette, fonts, audio paths, slide colours
#   core/               pointers + hit-testing, music and sound
#   ui/                 flat UI kit (text menus, rules, buttons) and layout
#   data/               stage scripts and enemy types (data only)
#   game/               Bango Bie Riders itself, namespaced under Bango::
#                       (tuning, viewport, controls, entities, play loop, HUD)
#   scenes/             one <name>_tick per screen:
#                       title, play, results, instructions, slides
#
# Scenes are methods on Main; the game is plain modules that take the run's
# state hash (args.state.play), so it can be read and shown on a slide
# without the UI around it.
# =============================================================================

require_relative "constants"

require_relative "core/input"
require_relative "core/audio"

require_relative "ui/button"
require_relative "ui/minimal"
require_relative "ui/layout"

require_relative "game/tuning"
require_relative "game/sprites"
require_relative "data/stages"
require_relative "game/viewport"
require_relative "game/controls"
require_relative "game/background"
require_relative "game/effects"
require_relative "game/pickups"
require_relative "game/shots"
require_relative "game/enemies"
require_relative "game/boss"
require_relative "game/player"
require_relative "game/collisions"
require_relative "game/waves"
require_relative "game/hud"
require_relative "game/play"

require_relative "scenes/title"
require_relative "scenes/play"
require_relative "scenes/results"
require_relative "scenes/instructions"
require_relative "scenes/slides"

module Main

  SCENES = %w[title play results instructions slides].freeze

  def tick(args)
    args.state.scene     ||= "title"
    args.state.ptrs      ||= []
    args.state.ptrs_prev ||= []
    if args.state.touch_ui.nil?
      args.state.touch_ui = (args.gtk.platform?(:touch) rescue false) ? true : false
    end

    update_pointers(args)

    # M toggles the touch overlay (handy for testing touch layout on desktop)
    args.state.touch_ui = !touch_ui?(args) if args.inputs.keyboard.key_down.m

    # TAB or the Slides / Back button flips between the game and the deck
    if args.inputs.keyboard.key_down.tab || slides_button_pressed?(args)
      toggle_slides(args)
    end

    scene = args.state.scene
    scene = args.state.scene = "title" unless SCENES.include?(scene)
    send("#{scene}_tick", args)
  end

end
