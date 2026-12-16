# =============================================================================
# game/enemies.rb — Enemy spawning, movement patterns, firing, damage
# =============================================================================
# Types and stage scripts are data: data/stages.rb.
# =============================================================================

module Bango

  module Enemies

    def self.spawn(play, spec)
      type = ENEMY_TYPES.fetch(spec[:type])
      x    = spec[:x] * WORLD_W
      fire = spec[:fire] || type[:fire]

      play.enemies << {
        type:    spec[:type],
        pattern: spec[:pattern],
        x: x, y: WORLD_H + 20, x0: x,
        age:     0,
        hp:      (type[:hp] * play.diff[:hp]).ceil,
        hit_r:   type[:hit_r],
        dim:     type[:size],   # not :size — Hash#size would shadow it
        speed:   type[:speed] * Tuning[:enemy_speed_mult] * play.diff[:speed],
        amp:     spec[:amp] || 40,
        dir:     spec[:dir] || 1,
        hold_y:  spec[:hold_y] || 260,
        hold:    spec[:hold] || 300,
        fire:    fire,
        fire_cd: fire ? (fire[:every] * (0.4 + rand * 0.6)).round : 0,
        flash:   0,
        dead:    false,
        vx:      0.0,
        vy:      0.0,
        wait:    40,
      }
    end

    def self.update(play)
      play.enemies.each do |e|
        e.age  += 1
        e.flash -= 1 if e.flash > 0
        move(e, play.player)
        try_fire(play, e)
      end
      play.enemies.reject! { |e| e.dead || off_screen?(e) }
    end

    def self.move(e, player)
      t = e.age
      case e.pattern
      when :straight
        e.y -= e.speed
      when :sine
        e.y -= e.speed
        e.x  = e.x0 + Math.sin(t * 0.045) * e.amp
      when :swoop
        k    = [t / 70.0, 1.0].min
        e.y -= e.speed * (1.0 - 0.55 * k)
        e.x += e.dir * e.speed * 0.9 * k
      when :hover
        if e.y > e.hold_y
          e.y -= [e.speed * 2.2, e.y - e.hold_y].min
        elsif e.hold > 0
          e.hold -= 1
          e.x = e.x0 + Math.sin(t * 0.02) * 30
        else
          e.y -= e.speed * 1.5
        end
      when :dive
        if e.y > e.hold_y
          e.y -= [e.speed * 2.0, e.y - e.hold_y].min
        elsif e.wait > 0
          e.wait -= 1
          if e.wait == 0
            ang  = Math.atan2(player.y - e.y, player.x - e.x)
            e.vx = Math.cos(ang) * e.speed * 2.4
            e.vy = Math.sin(ang) * e.speed * 2.4
          end
        else
          e.x += e.vx
          e.y += e.vy
        end
      end
    end

    def self.off_screen?(e)
      e.y < -30 || (e.age > 30 && (e.x < -40 || e.x > WORLD_W + 40))
    end

    def self.try_fire(play, e)
      fire = e.fire
      return unless fire
      return if e.y > WORLD_H - 8           # not until it is on screen
      return if e.y < play.player.y + 30    # never from behind the player

      e.fire_cd -= Tuning[:enemy_fire_mult] * play.diff[:fire]
      return if e.fire_cd > 0
      e.fire_cd = fire[:every]
      Shots.enemy_fire(play, e, fire[:kind])
    end

    def self.angle_for(e)
      case e.pattern
      when :swoop then -e.dir * 25 * [e.age / 70.0, 1.0].min
      when :dive  then e.wait > 0 ? 0 : Math.atan2(e.vy, e.vx) * 180 / Math::PI + 90
      else 0
      end
    end

    def self.damage(play, e, amount)
      return if e.dead
      e.hp    -= amount
      e.flash  = 4
      return if e.hp > 0

      e.dead = true
      type   = ENEMY_TYPES[e.type]
      play.score += type[:score]
      Player.add_special(play.player, Tuning[:special_per_kill])
      Effects.explode(play, e.x, e.y, e.dim + 8)
      Effects.popup(play, e.x, e.y, type[:score])
      play.sounds << "sounds/hit.wav"
      Pickups.maybe_drop(play, e) if type[:drops]
    end

    def self.render(play, vp, out)
      play.enemies.each do |e|
        type  = ENEMY_TYPES[e.type]
        extra = { flip_vertically: true }
        extra.merge!(r: 255, g: 140, b: 140) if e.flash > 0
        angle = angle_for(e)
        extra[:angle] = angle if angle != 0
        out << vp.sprite(e.x, e.y, e.dim, e.dim, Sprites.ship(type[:ship]), extra)
      end
    end

  end

end
