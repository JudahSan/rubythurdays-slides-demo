# =============================================================================
# core/input.rb — Pointer tracking (mouse + touch) and UI hit-testing
# Depends on: nothing
#
# Gameplay controls (keyboard / gamepad / touch drag) live in game/controls.rb;
# this file only answers "where are the pointers and what did they press".
# =============================================================================

module Main

  # Normalises touch points and the held left mouse button into
  # args.state.ptrs = [{x:, y:}, ...]. Any real touch turns the touch UI on.
  def update_pointers(args)
    list    = []
    touch   = args.inputs.respond_to?(:touch) ? args.inputs.touch : nil
    touches = []
    touches = touch.respond_to?(:values) ? touch.values : touch.to_a if touch

    if touches.length > 0
      args.state.touch_ui = true
      touches.each { |t| list << { x: t.x, y: t.y } }
    elsif args.inputs.mouse.button_left
      list << { x: args.inputs.mouse.x, y: args.inputs.mouse.y }
    end

    args.state.ptrs_prev = args.state.ptrs || []
    args.state.ptrs      = list
  end

  def touch_ui?(args)
    args.state.touch_ui == true
  end

  # Font size helper: bigger text when the touch UI is on
  def fs(args, size)
    size + (touch_ui?(args) ? MOBILE_FONT_BOOST : 0)
  end

  def portrait?(args)
    args.grid.h > args.grid.w
  end

  def inside?(point, rect)
    return false if point.nil? || rect.nil?
    point.x >= rect.x && point.x <= rect.x + rect.w &&
      point.y >= rect.y && point.y <= rect.y + rect.h
  end

  def any_inside?(points, rect)
    return false if points.nil? || rect.nil? || points.empty?
    points.any? { |p| inside?(p, rect) }
  end

  # True while any pointer is inside the rect this frame
  def button_down?(args, rect)
    return false if rect.nil?
    any_inside?(args.state.ptrs, rect)
  end

  # True only on the frame a pointer first enters the rect
  def button_pressed?(args, rect)
    return false if rect.nil?
    button_down?(args, rect) && !any_inside?(args.state.ptrs_prev, rect)
  end

  # True when a brand-new touch begins (nothing was down last frame)
  def tap_started?(args)
    args.state.ptrs.length > 0 && args.state.ptrs_prev.length == 0
  end

  # A new tap that is not on any of the given rects
  def tap_outside?(args, rects)
    return false unless tap_started?(args)
    pt = args.state.ptrs.first
    rects.none? { |r| inside?(pt, r) }
  end

  # Keyboard / gamepad "confirm" used by menus
  def confirm_input?(args)
    kb = args.inputs.keyboard
    c  = args.inputs.controller_one
    kb.key_down.z || kb.key_down.j || kb.key_down.space ||
      c.key_down.a || c.key_down.start
  end

end
