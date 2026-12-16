# =============================================================================
# game/pickups.rb — Power-ups dropped by tougher enemies
# =============================================================================
# :power  raises the shot level (max Tuning[:max_shot_level]); at max it
#         fills the roar meter instead
# :life   one extra life (up to Tuning[:max_lives])
# =============================================================================

module Bango

  module Pickups

    def self.maybe_drop(play, e)
      roll = rand(100)
      kind = if roll < Tuning[:drop_life_pct] && play.lives < Tuning[:max_lives]
               :life
             elsif roll < Tuning[:drop_life_pct] + Tuning[:drop_power_pct]
               :power
             end
      play.pickups << { kind: kind, x: e.x, y: e.y, x0: e.x, age: 0, taken: false } if kind
    end

    def self.update(play)
      p = play.player
      r = Tuning[:pickup_r]
      play.pickups.each do |k|
        k.age += 1
        k.y   -= 0.55
        k.x    = (k.x0 + Math.sin(k.age * 0.06) * 10).clamp(8, WORLD_W - 8)
        next unless (k.x - p.x)**2 + (k.y - p.y)**2 <= r * r
        collect(play, k)
        k.taken = true
      end
      play.pickups.reject! { |k| k.taken || k.y < -16 }
    end

    def self.collect(play, k)
      p = play.player
      case k.kind
      when :power
        if p.shot_level < Tuning[:max_shot_level]
          p.shot_level += 1
          Effects.banner(play, "POWER UP", 60)
        else
          Player.add_special(p, Tuning[:special_max])
          Effects.banner(play, "ROAR READY", 60)
        end
      when :life
        play.lives += 1
        Effects.banner(play, "1UP", 60)
      end
      play.score += 50
      play.sounds << "sounds/target.wav"
    end

    def self.render(play, vp, out)
      play.pickups.each do |k|
        bob = Kernel.tick_count.idiv(8) % 2
        out << vp.sprite(k.x, k.y + bob, 16, 16, Sprites::PICKUP[k.kind])
      end
    end

  end

end
