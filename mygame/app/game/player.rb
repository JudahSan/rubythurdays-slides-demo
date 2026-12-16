# =============================================================================
# game/player.rb — The dragon: movement, firing, roar, getting hit
# =============================================================================

module Bango

  module Player

    MARGIN_X = 14
    MARGIN_Y = 18

    def self.create
      {
        x: WORLD_W / 2, y: 60,
        shot_level: 1,
        fire_cd:    0,
        invuln:     Tuning[:respawn_invuln],
        special:    0,
        bank:       0.0,
      }
    end

    def self.update(play, ctl)
      p = play.player

      speed = Tuning[:player_speed]
      p.x += ctl.move_x * speed + ctl.drag_x
      p.y += ctl.move_y * speed + ctl.drag_y
      p.x  = p.x.clamp(MARGIN_X, WORLD_W - MARGIN_X)
      p.y  = p.y.clamp(MARGIN_Y, WORLD_H - MARGIN_Y - 10)

      # Lean into turns (drawn as a small rotation)
      lean   = (ctl.move_x + ctl.drag_x / 3.0).clamp(-1, 1)
      p.bank += (lean - p.bank) * 0.2

      p.invuln  -= 1 if p.invuln > 0
      p.fire_cd -= 1 if p.fire_cd > 0

      if ctl.fire && p.fire_cd <= 0
        Shots.player_volley(play)
        p.fire_cd = Tuning[:fire_interval]
      end

      roar(play) if ctl.special && special_ready?(p)
    end

    def self.special_ready?(p)
      p.special >= Tuning[:special_max]
    end

    def self.add_special(p, amount)
      p.special = (p.special + amount).clamp(0, Tuning[:special_max])
    end

    # Roar: clear every enemy bullet and hit every enemy on screen
    def self.roar(play)
      p = play.player
      p.special = 0
      p.invuln  = [p.invuln, Tuning[:special_invuln]].max
      play.enemy_shots.each { |b| Effects.spark(play, b.x, b.y) }
      play.enemy_shots.clear
      play.enemies.each { |e| Enemies.damage(play, e, Tuning[:special_damage]) }
      Boss.damage(play, Tuning[:special_damage] * 3)
      play.flash  = 30
      play.sounds << "sounds/fireball.wav"
    end

    def self.hit(play)
      p = play.player
      return if p.invuln > 0

      Effects.explode(play, p.x, p.y, 40)
      play.sounds << "sounds/game-over.wav"
      play.lives -= 1
      play.flash  = 20
      p.shot_level = [p.shot_level - 1, 1].max
      p.invuln     = Tuning[:respawn_invuln]
      play.enemy_shots.clear
    end

    def self.render(play, vp, out)
      p = play.player
      return if p.invuln > 0 && Kernel.tick_count.idiv(4) % 2 == 0

      frame = Kernel.tick_count.idiv(9) % Sprites::DRAGON_FRAMES
      out << vp.sprite(p.x, p.y, 32, 32, Sprites.dragon(frame), angle: -p.bank * 14)
    end

  end

end
