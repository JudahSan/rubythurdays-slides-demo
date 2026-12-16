# =============================================================================
# game/background.rb — Endless scrolling terrain from Kenney tiles
# =============================================================================
# The ground is a grid of 16x16 tiles, 15 across. Each row's tiles are picked
# from a hash of (row, column), so the map is the same every run and never
# needs storing: row 5000 looks the same whenever you reach it.
# =============================================================================

module Bango

  module Background

    TILE = 16
    COLS = WORLD_W.idiv(TILE)   # 15 (DragonRuby: Integer / Integer is a Float, so idiv)

    # Tile sets per terrain (Kenney Pixel Shmup tile numbers)
    TERRAIN = {
      grass: { base: [50, 110, 110, 110], trees: [48, 60], houses: [72, 84], field: [109], village: 120, clumps: 260 },
      earth: { base: [56, 116, 116, 116], trees: [54, 66], houses: [78, 90], field: [115], village: 90,  clumps: 200 },
      snow:  { base: [42, 42, 42, 42],    trees: [42],     houses: [70, 64], field: [42],  village: 50,  clumps: 0 },
      city:  { base: [116, 56, 116, 116], trees: [54],     houses: [72, 84, 78, 90], field: [109, 115], village: 560, clumps: 80 },
    }

    def self.update(play)
      play.scroll += Tuning[:scroll_speed]
    end

    def self.render(play, vp, out)
      set   = TERRAIN[play.stage[:terrain]] || TERRAIN[:grass]
      first = (play.scroll / TILE).floor
      shift = play.scroll - first * TILE
      rows  = WORLD_H.idiv(TILE) + 2

      rows.times do |i|
        row = first + i
        y   = i * TILE - shift + TILE / 2.0
        COLS.times do |col|
          tile = pick(set, row, col)
          out << vp.sprite(col * TILE + TILE / 2.0, y, TILE, TILE, Sprites.tile(tile))
        end
      end
    end

    # Deterministic noise in 0...1000
    def self.noise(row, col)
      ((row * 73_856_093) ^ (col * 19_349_663) ^ (row * col * 83_492_791)) % 1000
    end

    # Trees grow in clumps, villages sit in bands
    def self.pick(set, row, col)
      clump   = noise(row.idiv(4), col.idiv(3))
      village = noise(row.idiv(12), 7) < set[:village] && (col % 7 == 2 || col % 7 == 3)
      n       = noise(row, col)

      if village && n < 300
        set[:houses][n % set[:houses].length]
      elsif village && n < 420
        set[:field][n % set[:field].length]
      elsif clump < set[:clumps] && n < 700
        set[:trees][n % set[:trees].length]
      else
        set[:base][n % set[:base].length]
      end
    end

  end

end
