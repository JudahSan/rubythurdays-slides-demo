# =============================================================================
# game/tuning.rb — Every gameplay number in one place
# =============================================================================
# The world is a fixed 240 x 360 pixel field (portrait, like a classic
# vertical shooter). Viewport scales it by a whole number so the pixel art stays
# crisp: x2 on a 1280x720 landscape canvas, x3 on a 720x1280 portrait one.
#
# Speeds are world pixels per frame (60 frames a second). Times are frames
# unless the name ends in _s (seconds).
#
# Bango::Tuning[:key] reads the live value. The mod panel (a later step) will
# change values through Bango::Tuning.set, so read through [] every frame
# instead of copying a value into state.
# =============================================================================

module Bango

  WORLD_W = 240
  WORLD_H = 360

  module Tuning

    DEFAULTS = {
      # Player
      player_speed:        2.4,   # keyboard / gamepad at full tilt
      touch_follow:        1.0,   # touch drag: world px moved per world px dragged
      player_hitbox_r:     3,     # tiny hitbox, shmup style
      pickup_r:            16,
      lives:               3,
      max_lives:           5,
      respawn_invuln:      120,

      # Player shots
      fire_interval:       7,
      shot_speed:          6.5,
      shot_damage:         1,
      max_shot_level:      3,

      # Special: "Roar" clears bullets and hits everything on screen
      special_max:         100,
      special_per_kill:    5,
      special_damage:      8,
      special_invuln:      60,

      # Enemies
      enemy_bullet_speed:  2.0,
      enemy_speed_mult:    1.0,   # difficulty knob for the whole stage
      enemy_fire_mult:     1.0,   # >1 fires more often

      # Drops (percent chance when an enemy that can drop dies)
      drop_power_pct:      30,
      drop_life_pct:       4,

      # World
      scroll_speed:        0.5,
      stage_intro_frames:  150,
      stage_clear_frames:  210,
    }

    def self.values
      @values ||= DEFAULTS.dup
    end

    def self.[](key)
      values.fetch(key) { DEFAULTS.fetch(key) }
    end

    def self.set(key, value)
      values[key] = value
    end

    def self.reset!
      @values = DEFAULTS.dup
    end

  end

end
