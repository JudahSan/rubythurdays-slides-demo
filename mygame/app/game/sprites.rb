# =============================================================================
# game/sprites.rb — Sprite paths
# =============================================================================
# Ships, bullets, pickups, effects and terrain come from Kenney's Pixel Shmup
# pack (CC0, sprites/kenney/pixel-shmup/License.txt). Kenney has no dragon,
# so the top-down player dragon in sprites/bango/ is drawn to match it
# (regenerate with tools/dragon_sprite.py).
# =============================================================================

module Bango

  module Sprites

    KENNEY = "sprites/kenney/pixel-shmup"

    def self.tile(n)
      "#{KENNEY}/Tiles/tile_#{n.to_s.rjust(4, '0')}.png"
    end

    def self.ship(n)
      "#{KENNEY}/Ships/ship_#{n.to_s.rjust(4, '0')}.png"
    end

    def self.dragon(frame)
      "sprites/bango/dragon-#{frame}.png"
    end

    DRAGON_FRAMES = 2

    # Bullets
    SHOT_DOUBLE  = tile(1)
    SHOT_SINGLE  = tile(0)
    ENEMY_BULLET = tile(12)
    ENEMY_ORB    = tile(3)

    # Pickups
    PICKUP = { power: tile(25), life: tile(24), shield: tile(26) }

    # Explosion: flash, burst, sparks, smoke
    EXPLOSION = [tile(5), tile(4), tile(7), tile(8)]

    # Digits 0-9 (for pixel-font score popups)
    DIGITS = (19..23).map { |n| tile(n) } + (31..35).map { |n| tile(n) }

  end

end
