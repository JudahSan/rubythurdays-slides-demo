# =============================================================================
# constants.rb — UI and presentation constants (palette, fonts, audio paths,
# slide colours). Gameplay numbers live in game/tuning.rb.
# =============================================================================

module Main

  # ---------------------------------------------------------------------------
  # Audio paths
  # ---------------------------------------------------------------------------

  MUSIC_MENU   = "music/menu.wav"
  MUSIC_BATTLE = "music/battle.wav"

  # ---------------------------------------------------------------------------
  # Font
  # Optional custom font.  Set to e.g. "fonts/PressStart2P.ttf" to use it.
  # nil → DragonRuby built-in bitmap font.
  # ---------------------------------------------------------------------------

  FONT = nil

  # ---------------------------------------------------------------------------
  # Touch / mobile
  # ---------------------------------------------------------------------------

  MOBILE_FONT_BOOST = 4   # extra size_enum added on touch devices

  # ---------------------------------------------------------------------------
  # Minimal palette — one background, one text colour, one accent at a time
  # ---------------------------------------------------------------------------

  INK     = [ 17,  19,  28]   # background
  SURFACE = [ 28,  31,  44]   # panels
  PAPER   = [236, 230, 218]   # main text
  MUTED   = [128, 133, 152]   # secondary text
  ACCENT  = [242, 140,  56]   # savannah sunset orange

  # Stage accents (also used for the slide sections)
  STAGE_ACCENTS = [
    [242, 140,  56],  # Savannah — sunset orange
    [214,  92,  70],  # Rift Valley — red earth
    [126, 184, 232],  # Mt Kenya — ice blue
    [ 96, 204, 170],  # Nairobi — city teal
  ]

end
