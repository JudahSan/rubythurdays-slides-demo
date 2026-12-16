# =============================================================================
# game/collisions.rb — Who hit whom (circle vs circle)
# =============================================================================

module Bango

  module Collisions

    def self.hit?(ax, ay, ar, bx, by, br)
      dx = ax - bx
      dy = ay - by
      rr = ar + br
      dx * dx + dy * dy <= rr * rr
    end

    def self.update(play)
      player_shots_vs_enemies(play)
      enemies_vs_player(play)
    end

    def self.player_shots_vs_enemies(play)
      play.shots.reject! do |s|
        target = play.enemies.find do |e|
          !e.dead && e.y < WORLD_H && hit?(s.x, s.y, s.r, e.x, e.y, e.hit_r)
        end
        boss = play.boss
        if !target && boss && !boss.dead && hit?(s.x, s.y, s.r, boss.x, boss.y, boss.hit_r)
          Boss.damage(play, s.dmg)
          Effects.spark(play, s.x, s.y + 4)
          next true
        end
        next false unless target
        Enemies.damage(play, target, s.dmg)
        Effects.spark(play, s.x, s.y + 4)
        true
      end
    end

    def self.enemies_vs_player(play)
      p = play.player
      return if p.invuln > 0
      r = Tuning[:player_hitbox_r]

      bullet = play.enemy_shots.find { |b| hit?(b.x, b.y, b.r, p.x, p.y, r) }
      body   = play.enemies.find { |e| !e.dead && hit?(e.x, e.y, e.hit_r * 0.7, p.x, p.y, r) }
      boss   = play.boss
      body ||= :boss if boss && !boss.dead && hit?(boss.x, boss.y, boss.hit_r * 0.8, p.x, p.y, r)
      return unless bullet || body

      Enemies.damage(play, body, 3) if body && body != :boss
      Player.hit(play)
    end

  end

end
