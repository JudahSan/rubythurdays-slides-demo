# =============================================================================
# game/play.rb — One run of a stage: state, update order, render order
# =============================================================================
# All run state is a single hash (args.state.play) so it survives hot reload
# and is easy to inspect in the console: $args.state.play.
#
# Phases:  :intro  stage title shown, enemies held back
#          :fight  waves spawn from the stage script
#          :boss   waves done and the sky empty: the boss arrives
#          :clear  boss destroyed
#          :over   out of lives
# Play.update returns :clear or :over once that phase has finished showing.
# The scene then starts the next stage with Play.create(..., carry: play).
# =============================================================================

module Bango

  module Play

    def self.create(stage_index: 0, high_score: 0, carry: nil)
      stage  = STAGES[stage_index]
      queue  = Waves.build(stage)
      player = Player.create
      if carry
        player.shot_level = carry.player.shot_level
        player.special    = carry.player.special
      end
      {
        stage_index: stage_index,
        stage:       stage,
        phase:       :intro,
        phase_t:     0,
        diff:        stage[:difficulty],
        player:      player,
        lives:       carry ? carry.lives : Tuning[:lives],
        score:       carry ? carry.score : 0,
        boss:        nil,
        high_score:  high_score,
        shots:       [],
        enemy_shots: [],
        enemies:     [],
        pickups:     [],
        effects:     [],
        banner:      nil,
        flash:       0,
        scroll:      0.0,
        wave_t:      0,
        queue:       queue,
        queue_total: queue.length,
        sounds:      [],
      }
    end

    def self.update(play, ctl)
      play.phase_t += 1

      case play.phase
      when :intro
        if play.phase_t == 1
          Effects.banner(play, "STAGE #{play.stage_index + 1}", Tuning[:stage_intro_frames], play.stage[:name])
        end
        enter(play, :fight) if play.phase_t >= Tuning[:stage_intro_frames] - 30
      when :fight
        done = Waves.update(play)
        if done && play.enemies.empty?
          enter(play, :boss)
          Boss.spawn(play)
        end
      when :boss
        if Boss.update(play)
          enter(play, :clear)
          bonus = clear_bonus(play)
          Effects.banner(play, "STAGE CLEAR", Tuning[:stage_clear_frames], "+#{bonus} BONUS")
          play.score += bonus
        end
      when :clear
        return :clear if play.phase_t >= Tuning[:stage_clear_frames]
      when :over
        return :over if play.phase_t >= 150
      end

      Background.update(play)
      Player.update(play, ctl) unless play.phase == :over
      Shots.update(play)
      Enemies.update(play)
      Pickups.update(play)
      Collisions.update(play) if play.phase == :fight || play.phase == :boss
      Effects.update(play)

      if play.lives <= 0 && play.phase != :over
        enter(play, :over)
        Effects.banner(play, "GAME OVER", 150)
      end

      nil
    end

    def self.enter(play, phase)
      play.phase   = phase
      play.phase_t = 0
    end

    def self.clear_bonus(play)
      (play.stage_index + 1) * 2000 + play.lives * 1000
    end

    def self.last_stage?(play)
      play.stage_index >= STAGES.length - 1
    end

    # World sprites in draw order; HUD and labels are drawn by the scene.
    def self.render(play, vp)
      out = []
      Background.render(play, vp, out)
      Pickups.render(play, vp, out)
      Enemies.render(play, vp, out)
      Boss.render(play, vp, out)
      Player.render(play, vp, out) unless play.phase == :over
      Shots.render(play, vp, out)
      Effects.render(play, vp, out)
      out
    end

  end

end
