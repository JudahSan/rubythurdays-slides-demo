# =============================================================================
# game/shots.rb — Player fire and enemy bullets
# =============================================================================
# A shot is { x:, y:, vx:, vy:, dmg:, r:, path: } in world space.
# =============================================================================

module Bango

  module Shots

    # Shot level 1: twin bolt · 2: + side bolts · 3: + angled bolts
    def self.player_volley(play)
      p   = play.player
      v   = Tuning[:shot_speed]
      dmg = Tuning[:shot_damage]
      y   = p.y + 14

      play.shots << shot(p.x, y, 0, v, dmg * 2, Sprites::SHOT_DOUBLE)
      if p.shot_level >= 2
        play.shots << shot(p.x - 11, y - 6, 0, v, dmg, Sprites::SHOT_SINGLE)
        play.shots << shot(p.x + 11, y - 6, 0, v, dmg, Sprites::SHOT_SINGLE)
      end
      if p.shot_level >= 3
        play.shots << shot(p.x - 8, y - 4, -1.3, v * 0.95, dmg, Sprites::SHOT_SINGLE)
        play.shots << shot(p.x + 8, y - 4,  1.3, v * 0.95, dmg, Sprites::SHOT_SINGLE)
      end
    end

    def self.shot(x, y, vx, vy, dmg, path)
      { x: x, y: y, vx: vx, vy: vy, dmg: dmg, r: 5, path: path }
    end

    # Enemy bullets ----------------------------------------------------------

    # Bullet patterns shared by enemies and bosses. `src` needs x, y, age.
    #   :aimed    one bullet at the player
    #   :spread3  three in a fan at the player; :spread5 five
    #   :down     straight down
    #   :ring     twelve in a circle
    #   :spiral   two opposite bullets that rotate with age (fire it often)
    #   :rain     one bullet falling from a random spot along the top
    def self.enemy_fire(play, src, kind)
      speed = Tuning[:enemy_bullet_speed] * play.diff[:bullet]
      p     = play.player
      x     = src.x
      y     = src.y - 8
      aim   = Math.atan2(p.y - y, p.x - x)

      case kind
      when :aimed
        add_enemy_bullet(play, x, y, aim, speed)
      when :spread3
        [-0.28, 0, 0.28].each { |d| add_enemy_bullet(play, x, y, aim + d, speed * 0.9) }
      when :spread5
        [-0.5, -0.25, 0, 0.25, 0.5].each { |d| add_enemy_bullet(play, x, y, aim + d, speed * 0.85) }
      when :down
        add_enemy_bullet(play, x, y, -Math::PI / 2, speed)
      when :ring
        12.times { |i| add_enemy_bullet(play, x, y, i * Math::PI / 6 + src.age * 0.01, speed * 0.75) }
      when :spiral
        a = src.age * 0.13
        add_enemy_bullet(play, x, y, a, speed * 0.7)
        add_enemy_bullet(play, x, y, a + Math::PI, speed * 0.7)
      when :rain
        add_enemy_bullet(play, 8 + rand * (WORLD_W - 16), WORLD_H + 6, -Math::PI / 2 + (rand - 0.5) * 0.3,
                         speed * (0.6 + rand * 0.4))
      end
    end

    def self.add_enemy_bullet(play, x, y, angle, speed)
      play.enemy_shots << { x: x, y: y,
                            vx: Math.cos(angle) * speed, vy: Math.sin(angle) * speed,
                            r: 3, path: Sprites::ENEMY_BULLET }
    end

    # Movement + cleanup -----------------------------------------------------

    def self.update(play)
      move(play.shots)
      move(play.enemy_shots)
    end

    def self.move(list)
      list.each do |b|
        b.x += b.vx
        b.y += b.vy
      end
      list.reject! { |b| b.y > WORLD_H + 16 || b.y < -16 || b.x < -16 || b.x > WORLD_W + 16 }
    end

    def self.render(play, vp, out)
      play.shots.each { |b| out << vp.sprite(b.x, b.y, 16, 16, b.path) }
      play.enemy_shots.each { |b| out << vp.sprite(b.x, b.y, 14, 14, b.path) }
    end

  end

end
