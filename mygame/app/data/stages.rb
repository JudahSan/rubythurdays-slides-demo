# =============================================================================
# data/stages.rb — Enemy types, stage scripts and bosses (data only, no logic)
# =============================================================================
# ENEMY_TYPES
#   ship:    Kenney ship number (game/sprites.rb)
#   size:    drawn size in world pixels; hit_r: hit radius
#   hp, speed (world px/frame), score
#   fire:    nil, or { kind:, every: frames }   kinds: game/shots.rb
#   drops:   true if it can drop a pickup when destroyed
#
# A stage's waves are [seconds, spawn] pairs. A spawn makes `count` enemies,
# `gap` frames apart, starting at x (0.0 = left edge, 1.0 = right edge) and
# stepping dx each. A spawn can add fire: to make a quiet type shoot.
# Patterns (game/enemies.rb):
#   :straight  fly down
#   :sine      fly down weaving; amp = weave width in world px
#   :swoop     enter at the top and curve sideways; dir = -1 or 1
#   :hover     drop to hold_y, strafe for hold frames, then leave
#   :dive      drop to hold_y, pause, then dive at where the player was
#
# difficulty multiplies enemy bullet speed, fire rate, health and speed.
# boss phases start when the boss's health falls below `below` (a fraction);
# attacks are [kind, every frames]; minions spawn every N frames.
# =============================================================================

module Bango

  ENEMY_TYPES = {
    scout:       { ship: 6, size: 28, hit_r: 9,  hp: 1,  speed: 1.4, score: 100,  fire: nil,                            drops: false },
    dart:        { ship: 5, size: 28, hit_r: 9,  hp: 2,  speed: 2.2, score: 150,  fire: nil,                            drops: false },
    hawk:        { ship: 7, size: 28, hit_r: 9,  hp: 2,  speed: 1.6, score: 200,  fire: nil,                            drops: false },
    interceptor: { ship: 4, size: 28, hit_r: 9,  hp: 3,  speed: 1.7, score: 250,  fire: { kind: :aimed,   every: 100 }, drops: false },
    gunner:      { ship: 1, size: 34, hit_r: 13, hp: 9,  speed: 0.9, score: 400,  fire: { kind: :aimed,   every: 55 },  drops: true  },
    tank:        { ship: 3, size: 38, hit_r: 15, hp: 26, speed: 0.6, score: 1000, fire: { kind: :spread3, every: 70 },  drops: true  },
    frigate:     { ship: 0, size: 38, hit_r: 15, hp: 22, speed: 0.6, score: 1200, fire: { kind: :ring,    every: 120 }, drops: true  },
  }

  DOWN  = { kind: :down,    every: 100 }
  AIM   = { kind: :aimed,   every: 110 }
  FAN   = { kind: :spread3, every: 90 }

  STAGES = [
    # -------------------------------------------------------------------------
    {
      id: :savannah, name: "SAVANNAH", place: "Maasai Mara", terrain: :grass,
      difficulty: { bullet: 1.0, fire: 1.2, hp: 1.0, speed: 1.0 },
      waves: [
        [2,  { type: :scout,  pattern: :straight, count: 5, x: 0.2,  dx: 0.15,  gap: 16 }],
        [4,  { type: :scout,  pattern: :straight, count: 5, x: 0.8,  dx: -0.15, gap: 16 }],
        [7,  { type: :scout,  pattern: :sine,     count: 6, x: 0.3,  gap: 14, amp: 50, fire: DOWN }],
        [8,  { type: :scout,  pattern: :sine,     count: 6, x: 0.7,  gap: 14, amp: 50, fire: DOWN }],
        [11, { type: :gunner, pattern: :hover,    count: 2, x: 0.3,  dx: 0.4, gap: 20, hold_y: 270, hold: 300 }],
        [13, { type: :scout,  pattern: :straight, count: 7, x: 0.1,  dx: 0.13, gap: 8 }],
        [17, { type: :dart,   pattern: :swoop,    count: 6, x: 0.1,  gap: 11, dir: 1 }],
        [19, { type: :dart,   pattern: :swoop,    count: 6, x: 0.9,  gap: 11, dir: -1 }],
        [22, { type: :scout,  pattern: :sine,     count: 7, x: 0.25, gap: 14, amp: 35, fire: AIM }],
        [22, { type: :scout,  pattern: :sine,     count: 7, x: 0.75, gap: 14, amp: 35, fire: AIM }],
        [25, { type: :gunner, pattern: :hover,    count: 3, x: 0.2,  dx: 0.3, gap: 12, hold_y: 290, hold: 280 }],
        [29, { type: :dart,   pattern: :swoop,    count: 6, x: 0.1,  gap: 10, dir: 1 }],
        [29, { type: :dart,   pattern: :swoop,    count: 6, x: 0.9,  gap: 10, dir: -1 }],
        [33, { type: :tank,   pattern: :hover,    count: 1, x: 0.5,  hold_y: 290, hold: 420 }],
        [35, { type: :scout,  pattern: :straight, count: 6, x: 0.1,  dx: 0.04, gap: 20, fire: DOWN }],
        [36, { type: :scout,  pattern: :straight, count: 6, x: 0.9,  dx: -0.04, gap: 20, fire: DOWN }],
        [40, { type: :gunner, pattern: :hover,    count: 2, x: 0.15, dx: 0.7, gap: 10, hold_y: 250, hold: 300 }],
        [45, { type: :dart,   pattern: :swoop,    count: 8, x: 0.1,  gap: 8, dir: 1, fire: DOWN }],
        [46, { type: :dart,   pattern: :swoop,    count: 8, x: 0.9,  gap: 8, dir: -1, fire: DOWN }],
        [50, { type: :scout,  pattern: :sine,     count: 12, x: 0.5, gap: 10, amp: 90, fire: AIM }],
        [53, { type: :tank,   pattern: :hover,    count: 2, x: 0.28, dx: 0.44, gap: 30, hold_y: 290, hold: 420 }],
        [57, { type: :gunner, pattern: :hover,    count: 3, x: 0.2,  dx: 0.3, gap: 15, hold_y: 250, hold: 300 }],
        [62, { type: :dart,   pattern: :swoop,    count: 8, x: 0.1,  gap: 8, dir: 1 }],
        [62, { type: :dart,   pattern: :swoop,    count: 8, x: 0.9,  gap: 8, dir: -1 }],
      ],
      boss: {
        name: "THE GOLDEN HULK", ship: 3, size: 64, hit_r: 24, hp: 420, score: 8000, sway: 70,
        phases: [
          { below: 1.01, attacks: [[:spread3, 50], [:aimed, 80]] },
          { below: 0.5,  attacks: [[:spread5, 45], [:ring, 140]] },
        ],
      },
    },

    # -------------------------------------------------------------------------
    {
      id: :rift_valley, name: "RIFT VALLEY", place: "Hell's Gate", terrain: :earth,
      difficulty: { bullet: 1.12, fire: 1.4, hp: 1.3, speed: 1.1 },
      waves: [
        [2,  { type: :hawk,   pattern: :dive,     count: 4, x: 0.2,  dx: 0.2, gap: 24, hold_y: 300 }],
        [5,  { type: :scout,  pattern: :sine,     count: 8, x: 0.5,  gap: 10, amp: 80, fire: DOWN }],
        [8,  { type: :gunner, pattern: :hover,    count: 2, x: 0.25, dx: 0.5, gap: 10, hold_y: 280, hold: 260 }],
        [11, { type: :hawk,   pattern: :dive,     count: 6, x: 0.1,  dx: 0.16, gap: 14, hold_y: 280 }],
        [15, { type: :dart,   pattern: :swoop,    count: 8, x: 0.1,  gap: 8, dir: 1, fire: DOWN }],
        [16, { type: :dart,   pattern: :swoop,    count: 8, x: 0.9,  gap: 8, dir: -1, fire: DOWN }],
        [20, { type: :tank,   pattern: :hover,    count: 1, x: 0.5,  hold_y: 300, hold: 360 }],
        [21, { type: :hawk,   pattern: :dive,     count: 6, x: 0.15, dx: 0.14, gap: 20, hold_y: 250 }],
        [26, { type: :gunner, pattern: :hover,    count: 3, x: 0.2,  dx: 0.3, gap: 10, hold_y: 270, hold: 280, fire: FAN }],
        [30, { type: :scout,  pattern: :straight, count: 10, x: 0.05, dx: 0.1, gap: 6, fire: AIM }],
        [34, { type: :hawk,   pattern: :dive,     count: 8, x: 0.9,  dx: -0.1, gap: 12, hold_y: 300 }],
        [38, { type: :tank,   pattern: :hover,    count: 2, x: 0.25, dx: 0.5, gap: 20, hold_y: 290, hold: 400 }],
        [41, { type: :dart,   pattern: :swoop,    count: 10, x: 0.1, gap: 7, dir: 1 }],
        [43, { type: :dart,   pattern: :swoop,    count: 10, x: 0.9, gap: 7, dir: -1 }],
        [48, { type: :scout,  pattern: :sine,     count: 10, x: 0.3, gap: 10, amp: 40, fire: AIM }],
        [48, { type: :scout,  pattern: :sine,     count: 10, x: 0.7, gap: 10, amp: 40, fire: AIM }],
        [53, { type: :gunner, pattern: :hover,    count: 4, x: 0.14, dx: 0.24, gap: 10, hold_y: 300, hold: 300, fire: FAN }],
        [57, { type: :hawk,   pattern: :dive,     count: 10, x: 0.05, dx: 0.1, gap: 10, hold_y: 270 }],
        [62, { type: :tank,   pattern: :hover,    count: 1, x: 0.5,  hold_y: 300, hold: 360 }],
        [64, { type: :dart,   pattern: :swoop,    count: 8, x: 0.1,  gap: 8, dir: 1, fire: AIM }],
        [64, { type: :dart,   pattern: :swoop,    count: 8, x: 0.9,  gap: 8, dir: -1, fire: AIM }],
      ],
      boss: {
        name: "RED GORGE", ship: 1, size: 64, hit_r: 24, hp: 620, score: 12000, sway: 80,
        phases: [
          { below: 1.01, attacks: [[:spread5, 55], [:aimed, 40]] },
          { below: 0.6,  attacks: [[:ring, 90], [:aimed, 45]], minions: { type: :hawk, pattern: :dive, every: 140 } },
          { below: 0.3,  attacks: [[:spiral, 6], [:spread5, 80]] },
        ],
      },
    },

    # -------------------------------------------------------------------------
    {
      id: :mt_kenya, name: "MT KENYA", place: "Batian Peak", terrain: :snow,
      difficulty: { bullet: 1.25, fire: 1.6, hp: 1.6, speed: 1.15 },
      waves: [
        [2,  { type: :interceptor, pattern: :sine,  count: 6, x: 0.5,  gap: 14, amp: 70 }],
        [5,  { type: :hawk,    pattern: :dive,     count: 6, x: 0.1,  dx: 0.16, gap: 12, hold_y: 290 }],
        [8,  { type: :frigate, pattern: :hover,    count: 1, x: 0.5,  hold_y: 290, hold: 360 }],
        [10, { type: :scout,   pattern: :straight, count: 10, x: 0.05, dx: 0.1, gap: 6, fire: AIM }],
        [14, { type: :dart,    pattern: :swoop,    count: 10, x: 0.1, gap: 7, dir: 1, fire: DOWN }],
        [15, { type: :dart,    pattern: :swoop,    count: 10, x: 0.9, gap: 7, dir: -1, fire: DOWN }],
        [19, { type: :gunner,  pattern: :hover,    count: 4, x: 0.14, dx: 0.24, gap: 8, hold_y: 290, hold: 260, fire: FAN }],
        [23, { type: :interceptor, pattern: :swoop, count: 8, x: 0.1, gap: 9, dir: 1 }],
        [24, { type: :interceptor, pattern: :swoop, count: 8, x: 0.9, gap: 9, dir: -1 }],
        [28, { type: :tank,    pattern: :hover,    count: 2, x: 0.25, dx: 0.5, gap: 20, hold_y: 300, hold: 360 }],
        [30, { type: :hawk,    pattern: :dive,     count: 10, x: 0.05, dx: 0.1, gap: 10, hold_y: 260 }],
        [35, { type: :frigate, pattern: :hover,    count: 2, x: 0.25, dx: 0.5, gap: 30, hold_y: 300, hold: 400 }],
        [37, { type: :scout,   pattern: :sine,     count: 12, x: 0.5, gap: 8, amp: 95, fire: AIM }],
        [42, { type: :interceptor, pattern: :sine, count: 8, x: 0.3, gap: 12, amp: 40 }],
        [42, { type: :interceptor, pattern: :sine, count: 8, x: 0.7, gap: 12, amp: 40 }],
        [47, { type: :gunner,  pattern: :hover,    count: 3, x: 0.2,  dx: 0.3, gap: 10, hold_y: 250, hold: 300, fire: FAN }],
        [49, { type: :hawk,    pattern: :dive,     count: 8, x: 0.9,  dx: -0.1, gap: 10, hold_y: 300 }],
        [54, { type: :tank,    pattern: :hover,    count: 1, x: 0.5,  hold_y: 300, hold: 400 }],
        [55, { type: :frigate, pattern: :hover,    count: 2, x: 0.15, dx: 0.7, gap: 10, hold_y: 250, hold: 400 }],
        [60, { type: :dart,    pattern: :swoop,    count: 12, x: 0.1, gap: 6, dir: 1, fire: AIM }],
        [60, { type: :dart,    pattern: :swoop,    count: 12, x: 0.9, gap: 6, dir: -1, fire: AIM }],
      ],
      boss: {
        name: "ICE WARDEN", ship: 0, size: 64, hit_r: 24, hp: 820, score: 16000, sway: 90,
        phases: [
          { below: 1.01, attacks: [[:ring, 80], [:spread3, 45]] },
          { below: 0.6,  attacks: [[:spiral, 5], [:aimed, 55]], minions: { type: :interceptor, pattern: :swoop, every: 120 } },
          { below: 0.3,  attacks: [[:rain, 9], [:ring, 70], [:spread5, 85]] },
        ],
      },
    },

    # -------------------------------------------------------------------------
    {
      id: :nairobi, name: "NAIROBI", place: "City lights", terrain: :city,
      difficulty: { bullet: 1.4, fire: 1.85, hp: 1.9, speed: 1.2 },
      waves: [
        [2,  { type: :interceptor, pattern: :swoop, count: 8, x: 0.1, gap: 8, dir: 1 }],
        [3,  { type: :interceptor, pattern: :swoop, count: 8, x: 0.9, gap: 8, dir: -1 }],
        [7,  { type: :gunner,  pattern: :hover,    count: 4, x: 0.14, dx: 0.24, gap: 8, hold_y: 290, hold: 260, fire: FAN }],
        [10, { type: :hawk,    pattern: :dive,     count: 12, x: 0.05, dx: 0.08, gap: 8, hold_y: 280 }],
        [14, { type: :frigate, pattern: :hover,    count: 1, x: 0.5,  hold_y: 300, hold: 360 }],
        [15, { type: :scout,   pattern: :sine,     count: 12, x: 0.3, gap: 8, amp: 40, fire: AIM }],
        [15, { type: :scout,   pattern: :sine,     count: 12, x: 0.7, gap: 8, amp: 40, fire: AIM }],
        [21, { type: :tank,    pattern: :hover,    count: 2, x: 0.25, dx: 0.5, gap: 20, hold_y: 300, hold: 360 }],
        [23, { type: :dart,    pattern: :swoop,    count: 12, x: 0.1, gap: 6, dir: 1, fire: DOWN }],
        [24, { type: :dart,    pattern: :swoop,    count: 12, x: 0.9, gap: 6, dir: -1, fire: DOWN }],
        [29, { type: :interceptor, pattern: :sine, count: 10, x: 0.5, gap: 10, amp: 90 }],
        [31, { type: :hawk,    pattern: :dive,     count: 10, x: 0.9, dx: -0.09, gap: 9, hold_y: 300 }],
        [35, { type: :frigate, pattern: :hover,    count: 2, x: 0.2,  dx: 0.6, gap: 20, hold_y: 290, hold: 400 }],
        [36, { type: :gunner,  pattern: :hover,    count: 2, x: 0.4,  dx: 0.2, gap: 10, hold_y: 250, hold: 300, fire: FAN }],
        [41, { type: :scout,   pattern: :straight, count: 14, x: 0.05, dx: 0.07, gap: 5, fire: AIM }],
        [44, { type: :tank,    pattern: :hover,    count: 3, x: 0.2,  dx: 0.3, gap: 20, hold_y: 300, hold: 380 }],
        [47, { type: :hawk,    pattern: :dive,     count: 12, x: 0.05, dx: 0.08, gap: 8, hold_y: 260 }],
        [52, { type: :interceptor, pattern: :swoop, count: 10, x: 0.1, gap: 7, dir: 1 }],
        [52, { type: :interceptor, pattern: :swoop, count: 10, x: 0.9, gap: 7, dir: -1 }],
        [57, { type: :frigate, pattern: :hover,    count: 3, x: 0.2,  dx: 0.3, gap: 20, hold_y: 300, hold: 400 }],
        [60, { type: :dart,    pattern: :swoop,    count: 14, x: 0.1, gap: 5, dir: 1, fire: AIM }],
        [60, { type: :dart,    pattern: :swoop,    count: 14, x: 0.9, gap: 5, dir: -1, fire: AIM }],
      ],
      boss: {
        name: "SKYLINE TYRANT", ship: 2, size: 72, hit_r: 28, hp: 1100, score: 25000, sway: 85,
        phases: [
          { below: 1.01, attacks: [[:spread5, 45], [:ring, 100]] },
          { below: 0.66, attacks: [[:spiral, 4], [:aimed, 35]], minions: { type: :interceptor, pattern: :sine, every: 110 } },
          { below: 0.33, attacks: [[:ring, 55], [:spiral, 4], [:rain, 12]] },
        ],
      },
    },
  ]

end
