# =============================================================================
# game/boss.rb — The end-of-stage boss
# =============================================================================
# Each stage's boss is data (data/stages.rb): ship, size, hp, sway and a list
# of phases. A phase starts when health drops below its `below` fraction and
# brings its own attacks and, optionally, minions.
# =============================================================================

module Bango

  module Boss

    ENTER_Y = 285

    def self.spawn(play)
      cfg = play.stage[:boss]
      play.boss = {
        x: WORLD_W / 2, y: WORLD_H + cfg[:size],
        age: 0, hp: cfg[:hp], max_hp: cfg[:hp],
        hit_r: cfg[:hit_r], dim: cfg[:size],
        phase: 0, cds: {}, flash: 0, minion_cd: 0,
        dead: false, death_t: 0,
      }
      Effects.banner(play, cfg[:name], 120, "BOSS")
      play.sounds << "sounds/game-over.wav"
    end

    def self.cfg(play)
      play.stage[:boss]
    end

    def self.entering?(b)
      b.y > ENTER_Y + 1
    end

    # Returns true once the boss is destroyed and its explosion has finished
    def self.update(play)
      b = play.boss
      return false unless b
      b.age   += 1
      b.flash -= 1 if b.flash > 0

      return dying(play, b) if b.dead

      if entering?(b)
        b.y -= [1.2, b.y - ENTER_Y].min
        return false
      end

      t   = b.age
      b.x = WORLD_W / 2 + Math.sin(t * 0.012) * cfg(play)[:sway]
      b.y = ENTER_Y + Math.sin(t * 0.03) * 8

      phase_check(play, b)
      attack(play, b)
      false
    end

    def self.phase_check(play, b)
      phases = cfg(play)[:phases]
      frac   = b.hp / b.max_hp.to_f
      nxt    = b.phase + 1
      return unless phases[nxt] && frac < phases[nxt][:below]
      b.phase = nxt
      b.cds   = {}
      play.enemy_shots.clear
      Effects.explode(play, b.x, b.y, b.dim)
      Effects.banner(play, "PHASE #{nxt + 1}", 60)
    end

    def self.attack(play, b)
      phase = cfg(play)[:phases][b.phase]
      rate  = play.diff[:fire]
      phase[:attacks].each_with_index do |(kind, every), i|
        b.cds[i] = (b.cds[i] || every * 0.5) - rate
        next if b.cds[i] > 0
        b.cds[i] = every
        Shots.enemy_fire(play, b, kind)
      end

      minions = phase[:minions]
      return unless minions
      b.minion_cd -= 1
      return if b.minion_cd > 0
      b.minion_cd = minions[:every]
      Enemies.spawn(play, { type: minions[:type], pattern: minions[:pattern],
                            x: 0.1 + rand * 0.8, dir: rand < 0.5 ? 1 : -1, hold_y: 220 })
    end

    def self.damage(play, amount)
      b = play.boss
      return if b.nil? || b.dead || entering?(b)
      b.hp   -= amount
      b.flash = 3
      return if b.hp > 0

      b.dead    = true
      b.death_t = 0
      play.enemy_shots.clear
      play.score += cfg(play)[:score]
      Effects.popup(play, b.x, b.y, cfg(play)[:score])
      play.sounds << "sounds/game-over.wav"
    end

    # A chain of explosions, then gone
    def self.dying(play, b)
      b.death_t += 1
      if b.death_t % 8 == 0
        Effects.explode(play, b.x + (rand - 0.5) * b.dim, b.y + (rand - 0.5) * b.dim, 24 + rand * 24)
        play.sounds << "sounds/hit.wav"
      end
      play.flash = 30 if b.death_t == 90
      if b.death_t >= 100
        Effects.explode(play, b.x, b.y, b.dim * 1.6)
        play.boss = nil
        return true
      end
      false
    end

    def self.render(play, vp, out)
      b = play.boss
      return unless b
      return if b.dead && b.death_t.idiv(3).odd?
      extra = { flip_vertically: true }
      extra.merge!(r: 255, g: 150, b: 150) if b.flash > 0
      out << vp.sprite(b.x, b.y, b.dim, b.dim, Sprites.ship(cfg(play)[:ship]), extra)
    end

  end

end
