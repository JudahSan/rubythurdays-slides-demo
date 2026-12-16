# =============================================================================
# game/effects.rb — Explosions, sparks, score popups, banners, screen flash
# =============================================================================

module Bango

  module Effects

    FRAME_HOLD = 5   # frames per explosion image

    def self.explode(play, x, y, size)
      play.effects << { kind: :boom, x: x, y: y, dim: size, age: 0 }
    end

    def self.spark(play, x, y)
      play.effects << { kind: :boom, x: x, y: y, dim: 10, age: FRAME_HOLD * 2 }
    end

    def self.popup(play, x, y, amount)
      play.effects << { kind: :popup, x: x, y: y, text: amount.to_s, age: 0 }
    end

    # Big centred text over the field (stage intro, power-ups...)
    def self.banner(play, text, frames, sub = nil)
      play.banner = { text: text, sub: sub, age: 0, life: frames }
    end

    def self.update(play)
      play.effects.each { |f| f.age += 1 }
      play.effects.reject! do |f|
        f.kind == :boom ? f.age >= FRAME_HOLD * Sprites::EXPLOSION.length : f.age > 45
      end
      play.flash -= 1 if play.flash > 0
      if (b = play.banner)
        b.age += 1
        play.banner = nil if b.age > b.life
      end
    end

    def self.render(play, vp, out)
      play.effects.each do |f|
        next unless f.kind == :boom
        img = Sprites::EXPLOSION[f.age.idiv(FRAME_HOLD).clamp(0, Sprites::EXPLOSION.length - 1)]
        out << vp.sprite(f.x, f.y, f.dim, f.dim, img)
      end
    end

    # Labels go on top of sprites, in screen space
    def self.render_labels(args, play, vp, ui)
      labels = []
      play.effects.each do |f|
        next unless f.kind == :popup
        labels << { x: vp.sx(f.x), y: vp.sy(f.y + f.age * 0.4),
                    text: f.text, size_enum: vp.scale >= 3 ? 2 : 0,
                    alignment_enum: 1, vertical_alignment_enum: 1,
                    r: 255, g: 240, b: 160, a: (255 - f.age * 5).clamp(0, 255) }
      end

      if (b = play.banner)
        fade = [b.age * 20, (b.life - b.age) * 12, 255].min.clamp(0, 255)
        cx   = vp.x + vp.w / 2
        cy   = vp.y + vp.h * 0.6
        labels << { x: cx, y: cy, text: b.text, size_enum: vp.scale >= 3 ? 12 : 8,
                    alignment_enum: 1, vertical_alignment_enum: 1,
                    r: 255, g: 214, b: 80, a: fade }
        if b.sub
          labels << { x: cx, y: cy - (vp.scale >= 3 ? 70 : 50), text: b.sub,
                      size_enum: vp.scale >= 3 ? 4 : 2,
                      alignment_enum: 1, vertical_alignment_enum: 1,
                      r: 230, g: 235, b: 255, a: fade }
        end
      end
      args.outputs.labels << ui.with_shadow(labels)

      return unless play.flash > 0
      args.outputs.sprites << vp.rect.merge(path: :solid, r: 255, g: 250, b: 230,
                                            a: (play.flash * 6).clamp(0, 140))
    end

  end

end
