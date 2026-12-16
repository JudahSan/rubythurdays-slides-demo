# =============================================================================
# game/controls.rb — One set of controls from keyboard, gamepad and touch
# =============================================================================
# Controls.read returns a plain hash the rest of the game uses, so nothing
# else ever looks at a key or a finger:
#   move_x, move_y   -1..1 from keys / stick
#   drag_x, drag_y   world pixels moved by a touch or mouse drag this frame
#   fire             held
#   special, pause   pressed this frame
#
# Keyboard: arrows / WASD move · Z, J or Space fire · X, K or Shift roar
#           Enter / Esc pause
# Gamepad:  stick / d-pad move · A fire · B roar · Start pause
# Touch:    drag anywhere to fly (the dragon follows your finger's motion,
#           not its position) · fire is automatic · ROAR and PAUSE buttons
# =============================================================================

module Bango

  module Controls

    def self.read(args, vp)
      inp = args.inputs
      kb  = inp.keyboard
      pad = inp.controller_one

      ctl = {
        move_x:  inp.left_right_perc,
        move_y:  inp.up_down_perc,
        drag_x:  0.0,
        drag_y:  0.0,
        fire:    kb.key_held.z || kb.key_held.j || kb.key_held.space || pad.key_held.a ||
                 kb.key_down.z || kb.key_down.j || kb.key_down.space || pad.key_down.a,
        special: kb.key_down.x || kb.key_down.k || kb.key_down.shift || pad.key_down.b,
        pause:   kb.key_down.enter || kb.key_down.escape || pad.key_down.start,
      }

      buttons = [vp.pause_button, vp.special_hit]
      ctl[:pause]   ||= pressed?(args, vp.pause_button)
      ctl[:special] ||= pressed?(args, vp.special_hit)

      read_drag(args, vp, buttons, ctl)
      ctl[:fire] ||= args.state.touch_ui == true
      ctl
    end

    def self.inside?(p, r)
      p.x >= r.x && p.x <= r.x + r.w && p.y >= r.y && p.y <= r.y + r.h
    end

    # A pointer entered the rect this frame
    def self.pressed?(args, rect)
      now  = (args.state.ptrs || []).any? { |p| inside?(p, rect) }
      prev = (args.state.ptrs_prev || []).any? { |p| inside?(p, rect) }
      now && !prev
    end

    # Relative drag: follow the pointer that is not on a button and is
    # nearest to where the drag was last frame.
    def self.read_drag(args, vp, buttons, ctl)
      ptrs = (args.state.ptrs || []).reject { |p| buttons.any? { |b| inside?(p, b) } }
      last = args.state.drag_at

      if ptrs.empty?
        args.state.drag_at = nil
        return
      end

      ptr = if last
              ptrs.min_by { |p| (p.x - last.x)**2 + (p.y - last.y)**2 }
            else
              ptrs.first
            end

      if last
        follow = Tuning[:touch_follow] / vp.scale.to_f
        ctl[:drag_x] = (ptr.x - last.x) * follow
        ctl[:drag_y] = (ptr.y - last.y) * follow
      end
      args.state.drag_at = { x: ptr.x, y: ptr.y }
    end

  end

end
