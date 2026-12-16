# =============================================================================
# game/waves.rb — Turns a stage script into a timed spawn queue
# =============================================================================

module Bango

  module Waves

    FPS = 60

    # Expands every [seconds, spawn] entry into one queue item per enemy,
    # sorted by the frame it appears on.
    def self.build(stage)
      queue = []
      stage[:waves].each do |seconds, spec|
        count = spec[:count] || 1
        count.times do |i|
          queue << spec.merge(
            frame: (seconds * FPS).round + i * (spec[:gap] || 0),
            x:     (spec[:x] + i * (spec[:dx] || 0)).clamp(0.0, 1.0),
          )
        end
      end
      queue.sort_by { |q| q[:frame] }
    end

    # Spawns everything due by play.wave_t; returns true once the queue is empty
    def self.update(play)
      play.wave_t += 1
      while (nxt = play.queue.first) && nxt[:frame] <= play.wave_t
        Enemies.spawn(play, play.queue.shift)
      end
      play.queue.empty?
    end

    def self.progress(play)
      return 1.0 if play.queue_total == 0
      1.0 - play.queue.length / play.queue_total.to_f
    end

  end

end
