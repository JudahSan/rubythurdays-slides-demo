# =============================================================================
# scenes/slides.rb — Slide deck data, rendering, and navigation
# Depends on: constants.rb, ui/minimal.rb, ui/layout.rb
# Back returns to a paused run if one is in progress, else the main menu.
# =============================================================================

module Main

  # ---------------------------------------------------------------------------
  # Slide data
  # ---------------------------------------------------------------------------

  SLIDES = [
    { title: "2D Game Dev & the Kenyan Gaming Ecosystem",
      lines: ["DragonRuby GTK, and the Kenyan ecosystem"] },

    { title: "About Me",
      lines: [
        "Me: reads slide",
        "Audience: reads slide",
        "",
        "[VISIBLE CONFUSION]",
        "",
        "We're both reading it for the first time",
      ] },

    { title: "Connecting Play & Game design",
      lines: [
        "What was the very first digital game you ever played?",
        "What is your favourite non-digital game growing up?",
      ] },

    { title: "Notable Mentions",
      lines: [
        "Snake, bounce, Doom, super mario, nfs",
        "Kati, stick of death, bano, kalongolongo",
      ] },

    { title: "Evolution of Video Games",
      lines: [
        "1947-1972 (Pre-Industry): Hobbyist patents & Spacewar!",
        "1972-1983 (Atari Era): Coin-op monetization born; ended in the 1983 US crash.",
        "1983-1989 (Nintendo Era): NES licensing safeguards the market and gatekeeps developers.",
        "1989-1995 (Console Wars Era): Sega Genesis vs. Nintendo; 16-bit market polycentrism.",
        "1995-2006 (PC & 3D Era): PlayStation, Xbox, and 3D graphics hardware.",
        "2006-Present (Post-Revolution Era): The indie revolution and casual/mobile platforms.",
      ] },

    { title: "Evolution of Game Engines: From Custom Code to Modding Culture",
      lines: [
        "The Olden Days: Developers wrote memory allocation, graphics pipelines, and physics from scratch for every single game.",
        "id Software, creators of Doom, Quake and Wolfenstein 3D, pioneered the modern engine.",
        "Modern Engine Onset: Unity, Unreal, and Godot standardized development through visual editors and component systems.",
      ] },

    { title: "Cont...",
      lines: [
        "Modding existing games is the best entertainment and hands-on learning environment for beginners.",
        "Modders inspect game loops, tweak variables, and add content without building from scratch.",
        "Notable example: Euro Truck Simulator 2.",
        "Some 'bad actors' were able to jailbreak the PS5.",
        "Modding bridges the gap between playing and professional engineering.",
      ] },

    { title: "Production Lifecycle",
      lines: [
        "The 4-Phase Pipeline",
        "Ideation to Pre-Production (GDD and Prototyping) to Full Production to Post-Production/Live Ops.",
        "Playcentric Research",
        "Start playtesting as early as possible. Conduct user research, gather feedback, and iterate on your game design.",
        "Defining player experience goals prevent scope creep and ensure studio sustainability.",
      ] },

    { title: "Why DragonRuby?",
      lines: [
        "Ruby: expressive, built for developer happiness.",
        "Pure 2D, array/hash based rendering.",
        "Live reload: edit code while the game runs.",
        "DragonRuby launches instantly, eliminating waiting for heavy engine compiles.",
        "One command to ship to web, desktop, mobile.",
      ] },

    { title: "Why NOT DragonRuby?",
      lines: [
        "Paid license model: pay a fee to build for mobile and unlock premium features.",
        "Strictly 2D: No native 3D rendering pipeline — 3D projects require Unity, Godot, or Unreal.",
      ] },

    { title: "Live demo",
      lines: [
        "Press TAB to jump into the game",
        "Press TAB again to come back here",
      ],
      touch_lines: [
        "Tap Back (bottom right) to jump into the game",
        "Tap Slides (top bar) to come back here",
      ] },

    { title: "Market landscape",
      lines: [
        "Mobile Dominance: Mobile gaming drives nearly 90% of African gaming revenues.",
        "South Africa $266M+, Nigeria $249M, Kenya $46M",
        "Mobile-first: 63.2% mobile adoption, 76% digital payments",
      ] },

    { title: "Africa's Mobile Market Growth & Habit Loop Player Monetization",
      lines: [] },

    { title: "Regional Market Landscape",
      lines: [
        "Mobile Dominance: Mobile gaming drives nearly 90% of African gaming revenues.",
        "South Africa & Nigeria: South Africa ($266M-$333M) and Nigeria ($249M) lead continental revenues.",
        "Kenya Market ($46M Revenue): Backed by 63.2% mobile adoption and 76% digital payment penetration.",
        "Urban Paying Players: Over 30% of urban mobile gamers in Nairobi make regular in-app purchases.",
      ] },

    { title: "Case Study: Habit Loop Monetization",
      lines: [
        "Animal Crossing: Pocket Camp Experience: Played despite region lock restrictions requiring a VPN to access!",
        "Why Consider In-App Purchases? Not paywalls, but building a meaningful daily habit loop and long-term retention.",
        "The Game Design Lesson: Monetization happens when players form a genuine daily relationship with your game world.",
      ] },

    { title: "Navigating the Creative, Ethical & Human Touch Debate Surrounding AI",
      lines: [] },

    { title: "The 'Human Touch' & Ethical Split",
      lines: [
        "Artist Concerns: Critics argue AI art erodes original human craft, authenticity, and artist compensation.",
        "IP & Dataset Consent: Unresolved legal questions regarding training data copyright and stolen assets.",
        "The Developer's Choice: AI is a speed amplifier. Final artistic direction, soul, and ethical standards remain in human hands.",
      ] },

    { title: "Speed, Prototyping & Security",
      lines: [
        "Rapid Prototyping: Solo devs turn rough concepts into playable prototypes in a single day.",
        "Code Analysis & Reverse Engineering: Devs use LLMs to deconstruct legacy assembly code and analyze game binaries.",
        "Console Exploits & Modding: AI assists researchers in identifying memory vulnerabilities and building homebrew software.",
      ] },

    { title: "Local Champions Shaping Global & Regional Game Franchises",
      lines: [] },

    { title: "Local Champions",
      lines: [
        "Maliyo Games (Nigeria): 40+ mobile titles released (Whot King); partnered with Disney Games to launch 'Disney Iwaju: Rising Chef' globally.",
        "Leti Arts (Ghana/Kenya): Pioneering African superhero IP ('Sweave') integrating traditional cultural symbols and Riot Games collabs.",
        "Mekan Games (Kenya): Creators of 'The President' (#1 viral hit in US/UK/Canada with 27M+ players) and everyday mobility games.",
        "Kunta Content (Kenya): Developing rich narrative games like 'Hiru' and releasing 'Bankush' on the global Minecraft Marketplace.",
      ] },

    { title: "Overcoming Policy Hurdles & Leveraging Esports as Marketing Engines",
      lines: [] },

    { title: "Policy & Infrastructure Barriers",
      lines: [
        "Government Misconception: Kenya & regional policymakers mistakenly conflate video game development with the gambling/betting industry.",
        "Funding Shortage: Only 3% of African game developers have ever received direct government funding support.",
        "Infrastructure Challenges: Power instability, variable internet bandwidth, and payment gateway friction.",
      ] },

    { title: "Esports as a Growth Catalyst",
      lines: [
        "Community-Powered Marketing: Esports isn't just playing games. It builds brand-new consumer markets from scratch.",
        "Rapid Adoption: Grassroots tournaments and university leagues drive youth engagement across Kenya.",
        "Monetization Potential: Sponsorships, broadcast rights, and brand partnerships powering local talent.",
      ] },

    { title: "Mixing Creative Studio Culture with Smart Capital & Impact Gaming",
      lines: [] },

    { title: "Smart Money Funding Options",
      lines: [
        "The VC Challenge: Traditional VCs struggle with gaming IP predictability; studios must mix artistry with agile startup culture.",
        "Non-Dilutive Grants: Great for early prototyping seed capital, but non-recurring.",
        "Publisher Deals: High-win corporate co-productions (e.g. Maliyo x Disney, Leti Arts x Riot).",
        "Creative VCs & Community: Specialized gaming funds understanding studio development lifecycles.",
      ] },

    { title: "Gamifying Real Life (Impact Games)",
      lines: [
        "Green Tech Integration: Pokemon GO-style tree planting verified against real carbon credits.",
        "Real Estate & Construction: Gamifying architecture, 3D visualizers, and urban planning.",
        "Financial Literacy: Nedbank 'Chow Town' on Roblox teaching youth entrepreneurship.",
      ] },

    { title: "Getting Investor-Ready to Scale African Gaming to Global Prominence",
      lines: [] },

    { title: "Investor Readiness Checklist",
      lines: [
        "Clean Cap Table: Uncomplicated ownership structures without legal disputes.",
        "Tax & Regulatory Compliance: Full registration and compliance with local tax authorities.",
        "2 Years Clean Financials: Transparent accounting and revenue tracking.",
        "3-Year Strategic Plan: Clear roadmap for IP expansion, UA, and monetization.",
        "Corporate Governance: Basic advisory board and financial controls in place.",
      ] },

    { title: "THE BIG TAKEAWAY",
      lines: [
        "Gaming and Esports are not just entertainment. They are engine blocks for digital economy expansion, youth employment, and cultural export across Africa.",
        "With lightweight 2D tools like DragonRuby GTK and AI workflows, your imagination is the only limitation!",
      ] },

    { title: "Thank You!",
      lines: [
        "Arigato!",
        "",
        "Questions? Let's talk games.",
        "by Judahsan",
      ] },
  ]

  # Second deck, for a DragonRuby-focused talk. Same format: the first and last
  # slides are heroes, a slide with no lines is a section divider, and
  # "Head: text" draws Head in the accent colour.
  DRAGONRUBY_SLIDES = [
    { title: "DragonRuby Game Toolkit",
      lines: ["How it works, what's under the hood, and why it's built for game jams"] },

    { title: "What is DragonRuby GTK?",
      lines: [
        "A 2D game engine: you write Ruby, it ships native games",
        "Its own Ruby runtime, built on mruby with Ruby 2.x syntax",
        "C side by Ryan C. Gordon (of SDL fame), Ruby side by Amir Rajan",
        "Zero dependencies: unzip it and run. No installer, no gems",
      ] },

    { title: "How it works", lines: [] },

    { title: "The whole engine is one method",
      lines: [
        "tick(args): the engine calls it 60 times a second",
        "args.state: your game's memory, kept between frames",
        "args.inputs: keyboard, mouse, touch and gamepads, already merged",
        "args.outputs: push what to draw this frame. The engine draws it, then clears it",
      ] },

    { title: "Everything is data",
      lines: [
        "A sprite is a hash with x, y, w, h and a path to a PNG",
        "Labels, solids, lines and sounds work the same way",
        "No scene graph, no editor, no components to wire up",
        "Immediate mode: describe the whole frame, every frame",
      ] },

    { title: "The development loop",
      lines: [
        "Hot reload: save a file and the running game picks it up, state intact",
        "Console: press ~ to inspect and change the live game",
        "Replays: --record a session, then --replay it to catch a bug",
        "Errors: shown in the game window, and written to a log file",
      ] },

    { title: "Under the hood", lines: [] },

    { title: "A multilevel runtime",
      lines: [
        "Levels 1-2: mruby, tuned for the platforms it targets",
        "Level 3: portable C libraries with Ruby bindings",
        "Level 4: SDL for windows, input, audio and graphics",
        "Level 5: generated glue to each platform's native APIs",
        "Level 6: an LLVM compiler for very fast code paths",
      ] },

    { title: "One codebase, many platforms",
      lines: [
        "Desktop: Windows, macOS, Linux and Raspberry Pi",
        "Web: WebAssembly, so itch.io can run it in the browser",
        "Mobile and consoles: on the Pro and higher licences",
        "One command: dragonruby-publish --package builds every target",
      ] },

    { title: "Gotchas from building this game",
      lines: [
        "It's mruby: no gems, and a subset of the standard library",
        "Integer / Integer gives a Float here: 360 / 16 is 22.5",
        "hash.size is Hash#size, not your :size key",
        "Frame budget: allocate little inside tick, it runs at 60 fps",
      ] },

    { title: "Why it's great for game jams", lines: [] },

    { title: "Jam-ready from minute one",
      lines: [
        "Unzip and run: nothing to install over venue Wi-Fi",
        "Small: the Linux engine binary is about 6 MB, and it starts instantly",
        "Hot reload keeps you in flow when the clock is ticking",
        "Web build: judges play your game in the browser on itch.io",
      ] },

    { title: "Scope stays small",
      lines: [
        "No editor to learn: your text editor and the bundled docs",
        "Over 200 sample games ship in the zip to copy from",
        "Plain Ruby: teammates can read each other's code",
        "2D only, which is exactly the size of a jam game",
      ] },

    { title: "Cost and access",
      lines: [
        "It's paid software, and the team asks people who can afford it to pay",
        "Free licence: students, under-18s, teachers and mentors",
        "Free licence: anyone earning under $2,000 a month",
        "Community: the DragonRuby Discord answers questions fast",
      ] },

    { title: "Live demo: Bango Bie Riders",
      lines: [
        "Press TAB to jump into the game",
        "Four stages, four bosses, about 3,300 lines of Ruby",
        "Landscape and portrait, keyboard, gamepad and touch",
        "Press TAB again to come back here",
      ] },

    { title: "Bango Bie Riders under the hood",
      lines: [
        "Waves and bosses are data: data/stages.rb",
        "Every gameplay number lives in one table: game/tuning.rb",
        "The 240x360 world is scaled by whole numbers, so pixels stay crisp",
        "The dragon sprite is drawn by a 113-line Python script",
      ] },

    { title: "Thank You!",
      lines: [
        "Go make something in 48 hours.",
        "",
        "Questions?",
        "by Judahsan",
      ] },
  ]

  # The decks the title menu can open. args.state.deck indexes this list.
  DECKS = [
    { name: "Kenya ecosystem", slides: SLIDES },
    { name: "DragonRuby",      slides: DRAGONRUBY_SLIDES },
  ]
  DECK_FILE = "bango-deck.txt"

  def deck_index(args)
    if args.state.deck.nil?
      saved = args.gtk.read_file(DECK_FILE).to_s.strip
      args.state.deck = saved.empty? ? 0 : saved.to_i.clamp(0, DECKS.length - 1)
    end
    args.state.deck
  end

  def deck_slides(args)
    DECKS[deck_index(args)][:slides]
  end

  # Step to the next or previous deck, start it at slide 1 and remember it
  def switch_deck(args, dir)
    args.state.deck        = (deck_index(args) + dir) % DECKS.length
    args.state.slide_index = 0
    args.gtk.write_file(DECK_FILE, args.state.deck.to_s)
  end

  # [font size_enum, line_height, wrap_width_in_chars]
  # First step whose card bottom clears the footer (y >= 88) wins.
  SLIDE_STEPS_DESKTOP  = [[6, 52, 58], [5, 46, 66], [4, 40, 76], [3, 36, 86]]
  SLIDE_STEPS_TOUCH    = [[9, 62, 42], [8, 56, 48], [7, 50, 54], [6, 44, 60], [5, 38, 68]]
  # Portrait has a narrower canvas (720 logical px) so wrap widths are tighter
  SLIDE_STEPS_PORTRAIT = [[5, 46, 34], [4, 40, 40], [3, 34, 46]]

  # ---------------------------------------------------------------------------
  # Navigation — Back always returns to the main menu ("title")
  # ---------------------------------------------------------------------------

  # TAB (or the Slides / Back buttons) flips between the deck and the game.
  # A run in progress is paused, not lost: Back from the deck returns to it.
  def toggle_slides(args)
    args.state.drag_at = nil

    if args.state.scene == "slides"
      play_click(args)
      if args.state.play
        args.state.scene = "play"
        set_paused(args, true)
      else
        args.state.scene = "title"
        args.state.title_arrived_at = Kernel.tick_count
      end
    else
      set_paused(args, true) if args.state.scene == "play"
      args.state.scene = "slides"
    end
  end

  # ---------------------------------------------------------------------------
  # Slide classification helpers
  # ---------------------------------------------------------------------------

  # Section counter increments at every empty-body (divider) slide
  def slide_section(slides, index)
    n = 0
    (0..index).each { |i| n += 1 if slides[i][:lines].empty? }
    n
  end

  def slide_kind(slides, index)
    return :hero    if index == 0 || index == slides.length - 1
    return :section if slides[index][:lines].empty?
    :content
  end

  # 0..255 fade-in over the first 10 frames after a slide change
  def slide_alpha(args)
    age = Kernel.tick_count - (args.state.slide_shown_at || 0)
    [age * 255 / 10, 255].min
  end

  def text_width(args, text, size)
    args.gtk.calcstringbox(text, size)[0]
  rescue
    text.length * (11 + size * 2)
  end

  # Collapses internal newlines from multi-line string literals then word-wraps
  def wrap_lines(text, width)
    flat    = text.split("\n").map(&:strip).join(" ")
    wrapped = flat.wrap(width)
    wrapped.is_a?(String) ? wrapped.split("\n") : wrapped
  end

  # Returns [flattened_text, head_char_count] — "Key: value" gets coloured key
  def split_head(text)
    flat     = text.split("\n").map(&:strip).join(" ")
    idx      = flat.index(": ")
    head_len = (idx && idx > 0 && idx <= 42) ? idx + 1 : 0
    [flat, head_len]
  end

  # ---------------------------------------------------------------------------
  # Look: flat ink page, big left-aligned title, one accent rule, plain text.
  # Each section (divider slide) takes the next stage accent colour.
  # ---------------------------------------------------------------------------

  def slide_margin(args)
    portrait?(args) ? 48 : 96
  end

  def slide_label(args, x, y, str, size_px, rgb, alpha, align = 0)
    args.outputs.labels << { x: x, y: y, text: str, size_px: size_px, alignment_enum: align,
                             vertical_alignment_enum: 1,
                             r: rgb[0], g: rgb[1], b: rgb[2], a: alpha }.merge(font_opts)
  end

  # Thin progress line, page counter, hint and Back
  def draw_slide_footer(args, index, accent, touch)
    back = layout(args).btn_back
    w    = args.grid.w
    rule(args, 0, 0, w, SURFACE, 4)
    rule(args, 0, 0, (w * (index + 1) / deck_slides(args).length).round, accent, 4)

    mid = back.y + back.h / 2
    text(args, back.x - 28, mid, "#{(index + 1).to_s.rjust(2, '0')} / #{deck_slides(args).length}", 1, MUTED, align: 2)
    unless portrait?(args)
      text(args, slide_margin(args), mid, touch ? "Tap left / right" : "\u2190 \u2192  or  Space", 0, MUTED)
    end
    flat_button(args, back, "Back", accent, 2)
  end

  # First and last slide: the title, large
  def draw_hero_slide(args, slide, accent, touch, alpha)
    port  = portrait?(args)
    x     = slide_margin(args)
    h     = args.grid.h
    px    = port ? 64 : 84
    step  = (px * 1.15).round
    lines = wrap_lines(slide[:title], port ? 16 : 26)
    y     = port ? h - 220 : h - 170

    lines.each_with_index { |t, i| slide_label(args, x, y - i * step, t, px, PAPER, alpha) }
    y -= (lines.length - 1) * step + step * 0.8
    rule(args, x + 4, y, 72, accent, 6, alpha)
    y -= 64

    ((touch && slide[:touch_lines]) || slide[:lines]).each_with_index do |line, i|
      if line.strip.empty?
        y -= 24
        next
      end
      wrap_lines(line, port ? 30 : 56).each do |part|
        slide_label(args, x, y, part, port ? 30 : 34, i == 0 ? accent : MUTED, alpha)
        y -= port ? 46 : 50
      end
    end
  end

  # Divider slide: "Part n" and the section title
  def draw_section_slide(args, slide, accent, touch, alpha, index)
    port  = portrait?(args)
    x     = slide_margin(args)
    px    = port ? 56 : 72
    step  = (px * 1.15).round
    lines = wrap_lines(slide[:title], port ? 18 : 30)
    y     = (args.grid.h / 2 + (lines.length - 1) * step / 2 + 40).round

    slide_label(args, x, y + step, "Part #{slide_section(deck_slides(args), index)}", port ? 30 : 32, accent, alpha)
    lines.each_with_index { |t, i| slide_label(args, x, y - i * step, t, px, PAPER, alpha) }
    rule(args, x + 4, y - (lines.length - 1) * step - step * 0.8, 72, accent, 6, alpha)
  end

  # Content slide: title, rule, bullets that shrink to fit above the footer
  def draw_content_slide(args, slide, accent, touch, alpha, index)
    port   = portrait?(args)
    x      = slide_margin(args)
    h      = args.grid.h
    labels = []

    title_lines = wrap_lines(slide[:title], port ? 24 : 40)
    title_step  = port ? 52 : 60
    title_lines.each_with_index do |t, i|
      labels << { x: x, y: h - 90 - i * title_step, text: t, size_enum: port ? 7 : 9,
                  vertical_alignment_enum: 1, r: PAPER[0], g: PAPER[1], b: PAPER[2], a: alpha }
    end
    last_title_y = h - 90 - (title_lines.length - 1) * title_step
    rule(args, x + 2, last_title_y - 44, 56, accent, 5, alpha)

    body_top     = last_title_y - (port ? 110 : 120)
    footer_floor = layout(args).btn_back.y + layout(args).btn_back.h + 24
    lines        = (touch && slide[:touch_lines]) || slide[:lines]
    steps        = port ? SLIDE_STEPS_PORTRAIT : (touch ? SLIDE_STEPS_TOUCH : SLIDE_STEPS_DESKTOP)

    size = steps.last[0]; line_h = steps.last[1]; entries = nil
    steps.each do |step|
      candidate  = lines.map { |l| flat, hl = split_head(l); [flat, hl, wrap_lines(flat, step[2])] }
      height     = candidate.sum { |e| e[2].length * step[1] + 18 }
      size       = step[0]; line_h = step[1]; entries = candidate
      break if body_top - height >= footer_floor
    end

    text_x = x + 34
    y      = body_top
    entries.each do |_flat, head_len, parts|
      next if parts.empty?
      args.outputs.sprites << { x: x + 2, y: (y - 4).round, w: 10, h: 10, path: :solid,
                                r: accent[0], g: accent[1], b: accent[2], a: alpha }
      offset = 0
      parts.each do |part|
        start      = offset
        offset    += part.length + 1
        head_chars = (head_len - start).clamp(0, part.length)
        if head_chars > 0
          head_text = part[0, head_chars]
          labels << { x: text_x, y: y, text: head_text, size_enum: size, vertical_alignment_enum: 1,
                      r: accent[0], g: accent[1], b: accent[2], a: alpha }
          rest = part[head_chars, part.length - head_chars].to_s.lstrip
          unless rest.empty?
            labels << { x: text_x + text_width(args, head_text, size) + 10, y: y, text: rest, size_enum: size,
                        vertical_alignment_enum: 1, r: PAPER[0], g: PAPER[1], b: PAPER[2], a: alpha }
          end
        else
          labels << { x: text_x, y: y, text: part, size_enum: size, vertical_alignment_enum: 1,
                      r: PAPER[0], g: PAPER[1], b: PAPER[2], a: alpha }
        end
        y -= line_h
      end
      y -= 18
    end

    args.outputs.labels << labels.map { |l| l.merge(font_opts) }
  end

  # ---------------------------------------------------------------------------
  # slides_tick
  # ---------------------------------------------------------------------------

  def slides_tick(args)
    args.state.slide_index ||= 0
    previous_index = args.state.slide_index
    kb    = args.inputs.keyboard
    touch = touch_ui?(args)

    if kb.key_down.right || kb.key_down.space || kb.key_down.page_down
      args.state.slide_index += 1
    elsif kb.key_down.left || kb.key_down.page_up
      args.state.slide_index -= 1
    elsif tap_started?(args)
      pt = args.state.ptrs.first
      unless inside?(pt, layout(args).btn_back)
        args.state.slide_index += pt.x < args.grid.w * 0.35 ? -1 : 1
      end
    end
    slides = deck_slides(args)
    args.state.slide_index = args.state.slide_index.clamp(0, slides.length - 1)

    index = args.state.slide_index
    args.state.slide_shown_at = Kernel.tick_count if index != previous_index || args.state.slide_shown_at.nil?

    slide  = slides[index]
    accent = STAGE_ACCENTS[slide_section(slides, index) % STAGE_ACCENTS.length]
    alpha  = slide_alpha(args)

    ink_background(args)

    case slide_kind(slides, index)
    when :hero    then draw_hero_slide(args, slide, accent, touch, alpha)
    when :section then draw_section_slide(args, slide, accent, touch, alpha, index)
    else               draw_content_slide(args, slide, accent, touch, alpha, index)
    end

    draw_slide_footer(args, index, accent, touch)
  end

end
