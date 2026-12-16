# =============================================================================
# core/audio.rb — Music tracks, mute state and UI click sound
# Depends on: constants.rb
# =============================================================================

module Main

  CLICK_SOUND = "sounds/click.wav"

  def play_click(args)
    args.outputs.sounds << CLICK_SOUND
  end

  def play_sfx(args, path)
    args.outputs.sounds << path unless music_muted?(args)
  end

  def music_muted?(args)
    args.state.music_muted == true
  end

  def toggle_mute(args)
    args.state.music_muted = !music_muted?(args)
    music = args.audio[:music]
    music.paused = args.state.music_muted if music
  end

  def pause_music(args, paused)
    music = args.audio[:music]
    music.paused = (paused || music_muted?(args)) if music
  end

  # Starts a looping track (no-op if it is already playing)
  def start_music(args, path)
    return if args.state.music_track == path && args.audio[:music]
    args.audio[:music]     = { input: path, looping: true }
    args.state.music_track = path
    args.audio[:music].paused = music_muted?(args)
  end

  def start_menu_music(args)
    start_music(args, MUSIC_MENU)
  end

  def start_gameplay_music(args)
    start_music(args, MUSIC_BATTLE)
  end

end
