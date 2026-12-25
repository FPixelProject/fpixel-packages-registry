-- Villager News — FPixel v3 World Package (v1.1.0)
-- Full FPixel v3 Lua port of the Villager News Bedrock Addon (v1.1) for Minecraft 26.3
-- Creator: jayverrijt (https://github.com/jayverrijt)
--
-- Features:
--   1. Voiced Dialogue & Reactions + On-Screen Subtitles (Villagers, Wandering Traders, Baby Villagers)
--   2. Expressive Animations & Lip Sync (mood profiles, syllable cadence, voice pitch cues)
--   3. Reputation & Gossip System (-100..+100 standing, tiers, villager-to-villager gossip)
--   4. Special Characters & Items (The Mayor + Mayor Hat, Testificate Man + Testificate Helmet,
--      Untouchable Villager, Wooly the Sheep, Villager News Handbook, Shearing a Villager's Nose)

local VillagerNews = {
  id = "villager-news",
  name = "Villager News",
  version = "1.1.0",
  author = "jayverrijt",
  author_url = "https://github.com/jayverrijt",
  prefix = "[Villager News]",
  settings = {
    enabled = true,
    subtitles = true,
    voices = true,
    lip_sync = true,
    gossip = true,
    chat_transcript = false,
    frequency = "normal", -- low | normal | high
  },
  state = {
    reputation = {},
    sheared_noses = {},
  },
}

-- Core cast & special characters
VillagerNews.anchors = {
  { id = "villager_4", name = "Villager #4", role = "Lead News Anchor", pitch = 0.95 },
  { id = "villager_9", name = "Villager #9", role = "Field Reporter & Weather", pitch = 1.05 },
  { id = "villager_48", name = "Villager #48", role = "Senior Investigative Reporter", pitch = 0.88 },
  { id = "villager_14", name = "Villager #14", role = "Helicopter Pilot", pitch = 1.12 },
}

VillagerNews.special_characters = {
  mayor = {
    id = "the_mayor",
    tag = "fpixel_vn:mayor",
    name = "The Mayor",
    title = "Mayor of Villager News",
    pitch = 0.78,
    unique_trade = {
      cost = { item = "emerald", count = 16 },
      reward = { item = "golden_helmet", name = "Mayor Hat" },
    },
    lines = {
      "By official decree of the Mayor, all villagers must now say 'Hrmm' twice before breakfast!",
      "As Mayor, I promised lower emerald taxes. I didn't say I'd keep that promise!",
      "Admiring my Mayor Hat? Sixteen emeralds and you too can look suspiciously important.",
      "Do I see a citizen? Excellent. Please ignore the budget deficit.",
      "Breaking decree: Mondays are cancelled. Wait... I can't cancel Mondays.",
    },
  },
  testificate = {
    id = "testificate_man",
    tag = "fpixel_vn:testificate",
    name = "Testificate Man",
    title = "Protector of the Realm",
    pitch = 0.82,
    unique_trade = {
      cost = { item = "emerald", count = 12 },
      reward = { item = "leather_helmet", name = "Testificate Helmet", color = 0x1E88E5 },
    },
    lines = {
      "Never fear! Testificate Man is here... right after I figure out which way is north.",
      "A true hero wears a blue helmet and shouts dramatically at creepers!",
      "Do you seek the power of the Testificate Helmet? Twelve emeralds, citizen!",
      "Justice never sleeps! Well, except between sunset and sunrise in a cozy bed.",
      "Hold on, did you just hear that? Sounded like a job for... me!",
    },
  },
  untouchable = {
    id = "untouchable_villager",
    tag = "fpixel_vn:untouchable",
    name = "Untouchable Villager",
    title = "Master of Dodging",
    pitch = 1.18,
    dodge_lines = {
      "Ha! Missed me! You can't touch this!",
      "Whoa! Nice swing, slowpoke. Too slow!",
      "I am the Untouchable Villager! Try harder!",
      "Nope! Dodged it before you even clicked!",
      "Did you really think that would land? Cute!",
    },
  },
  wooly = {
    id = "wooly_the_sheep",
    tag = "fpixel_vn:wooly",
    name = "Wooly the Sheep",
    title = "Live Field Correspondent",
    pitch = 1.10,
    lines = {
      "Baaa! This is Wooly reporting live from the grassy patch!",
      "Baaa-king news! The grass here tastes exceptionally green today.",
      "Hey! Watch those shears unless you have a press pass!",
      "Baaa! Tell Villager #4 I want a raise in wheat.",
    },
  },
}

-- Expressive animation & lip-sync mood profiles
VillagerNews.moods = {
  happy      = { sound = "villager_yes",       pitch_mult = 1.08, particle = "happy_villager", cadence = 3, shake = false },
  shocked    = { sound = "villager_no",        pitch_mult = 1.25, particle = "angry_villager", cadence = 2, shake = true  },
  suspicious = { sound = "villager_ambient",   pitch_mult = 0.85, particle = "cloud",          cadence = 4, shake = true  },
  heroic     = { sound = "villager_celebrate", pitch_mult = 0.82, particle = "enchant",        cadence = 3, shake = false },
  panicked   = { sound = "villager_hurt",      pitch_mult = 1.32, particle = "angry_villager", cadence = 2, shake = true  },
  proud      = { sound = "villager_celebrate", pitch_mult = 0.90, particle = "note",           cadence = 3, shake = false },
  playful    = { sound = "villager_ambient",   pitch_mult = 1.58, particle = "heart",          cadence = 3, shake = false },
  angry      = { sound = "villager_no",        pitch_mult = 0.78, particle = "angry_villager", cadence = 2, shake = true  },
  news       = { sound = "villager_ambient",   pitch_mult = 1.00, particle = "note",           cadence = 3, shake = false },
}

-- Reputation configuration (-100..+100)
VillagerNews.reputation_deltas = {
  trade = 4,
  cure = 25,
  hurt = -15,
  kill = -35,
  golem_kill = -25,
  shear_nose = -12,
}

VillagerNews.reputation_tiers = {
  { min = 60,   name = "Hero of Villager News" },
  { min = 25,   name = "Trusted Friend" },
  { min = 5,    name = "Friendly" },
  { min = -14,  name = "Neutral" },
  { min = -39,  name = "Suspicious" },
  { min = -100, name = "Public Menace" },
}

-- Categorized dialogue pools
VillagerNews.headlines = {
  "Breaking news! Someone just punched a tree and nobody knows why.",
  "Reports confirm local villagers are still saying 'Hrmm' in response to all questions.",
  "Villager #9 reports that dirt blocks remain brown. More updates at noon.",
  "Alert! A creeper has been spotted claiming it is 'just here for a hug'.",
  "Traffic update: the local minecart rail is delayed due to a sheep standing on the tracks.",
  "Sports desk: Villager #4 has broken the record for staring straight ahead.",
  "Economy report: emerald prices remain completely unreasonable. Thank you.",
  "Lifestyle: is sleeping indoors overrated? Local zombie says 'Please open the door'.",
  "Science desk: scientists confirm water is still wet and lava is still very spicy.",
  "Public service announcement: stop putting boats in the fountain.",
}

VillagerNews.held_item_lines = {
  emerald = {
    "Ooh! Shiny green rock! My eyes are sparkling!",
    "Is that an emerald? We are best friends immediately!",
    "I'll give you two dirt blocks and a wink for that emerald.",
  },
  weapon = {
    "Whoa there! Easy with that pointy thing!",
    "Please tell me you're hunting zombies and not... me.",
    "Security! Someone brought a sharp object to the newsroom!",
  },
  tnt = {
    "OH NO! Why are you holding a red spicy box?!",
    "Put the TNT down! Think of the doors! Think of the wheat!",
    "Villager #14, start the helicopter! It's TNT!",
  },
  shears = {
    "Hold on... keep those shears away from my nose!",
    "I just got my nose polished! Don't you dare!",
    "You're here for the sheep, right? RIGHT?!",
  },
  food = {
    "Mmm! That smells way better than rotten carrots!",
    "Sharing is caring! Just saying!",
    "A gourmet meal? Wait, did you bake that yourself?",
  },
  valuable = {
    "Fancy! Look at Mr. Big Spender over here!",
    "So shiny! Can I borrow that for a news segment?",
    "Whoa, don't drop that in lava!",
  },
  nose = {
    "Is... is that a VILLAGER NOSE?! You monster!",
    "Put that back! Do you know how hard those are to smell with?!",
    "I'm calling The Mayor! You can't just carry noses around!",
  },
}

VillagerNews.build_lines = {
  tnt = { "Do NOT place that here! I just finished sweeping!", "NOPE! I'm moving to another village!" },
  emerald_block = { "A whole block of emerald?! Make them The Mayor!", "Pure luxury! Can I touch it?" },
  bed = { "Ooh, a fresh bed! Is that mine? I call dibs!", "More beds means more naps! Great architecture." },
  door = { "Yes! A door! Zombies hate this one weird trick!", "Now that's what I call home security." },
  workstation = { "Ooh, a new job station! Time to double my prices!", "Employment rate just went up 100%!" },
  chest = { "Ooo, storage! Hope you don't mind if I stare at it.", "Put your valuables in there! I totally won't look." },
  dirt = { "Ah, classic dirt architecture. Bold choice.", "A dirt house? Really? In this economy?" },
  generic = { "Nice build! Very blocky!", "I'm giving that construction an 8 out of 10 Hrmms." },
}

VillagerNews.mob_lines = {
  creeper = { "CREEPER! It's green! It's hissing! RUUUN!", "Oh no, a walking bush with anger issues!" },
  zombie = { "ZOMBIE! Lock the doors! Hide the bread!", "He wants my brains! Jokes on him, I only have Hrmm!" },
  skeleton = { "Incoming bony archer! Take cover!", "Why does he always have such good aim?!" },
  raider = { "RAIDERS! Sound the bell! Where's Testificate Man?!", "Uh oh, they brought banners AND bad attitudes!" },
  spider = { "Giant spider! Nope, nope, nope!", "It has too many legs for this broadcast!" },
  enderman = { "Don't look at the tall purple guy! He steals dirt!", "Tall, dark, and teleports. Very unprofessional." },
  generic = { "Monster nearby! Somebody call the Iron Golem!", "Hostile spotted! Act natural!" },
}

VillagerNews.weather_lines = {
  thunder = {
    "I am live in the Villager #14 helicopter! It is raining AND exploding! Send help!",
    "THUNDER! My nose hair is standing straight up!",
  },
  rain = {
    "Weather update: sky water is falling. Villagers are running in circles.",
    "Oh great, now my robe is soggy. Thanks, sky.",
  },
  clear = {
    "Good news! The skies are clear. It is a wonderful day for saying Hrmm.",
    "Sunshine! Perfect weather for staring awkwardly at players.",
  },
}

VillagerNews.trade_lines = {
  "Pleasure doing business with you! No refunds!",
  "Cha-ching! Another completely fair deal!",
  "Tell your friends about my prices! Actually, don't.",
  "A fine trade! My kids are going to college with these emeralds!",
}

VillagerNews.cure_lines = {
  "Whoa! I feel alive again! Thank you for curing me!",
  "I had the craziest dream that I was green and groaning! You're a hero!",
  "Lifetime discount vibe unlocked! Breaking news: you're awesome!",
}

VillagerNews.hurt_lines = {
  "OW! Hey! That's going in my gossip report!",
  "Rude! I'm telling the Iron Golem!",
  "Stop hitting me! I'm a journalist, not a training dummy!",
}

VillagerNews.nose_sheared_lines = {
  "MY NOSE! YOU JUST TOOK MY NOSE! AAAAAAAAH!",
  "SNIP?! Did you just—MY BEAUTIFUL SYMMETRICAL NOSE!",
  "I can't smell anything! Guards! The Mayor! HELP!",
}

-- Separate Baby Villager dialogue pool
VillagerNews.baby_lines = {
  ambient = {
    "Hehe! Wanna play tag? I'm faster than I look!",
    "When I grow up, I'm gonna be Villager #4!",
    "Why is my head so big? Everyone keeps smiling at me!",
    "Hrmm! (Did I do it right?)",
    "Have you seen Wooly? I wanna ride a sheep!",
  },
  held_emerald = {
    "Ooh! Green shiny candy? Wait... don't eat it?",
    "Whoa! You're super rich! Can I have one?",
  },
  held_weapon = {
    "Whoa! Cool stick! Are you a knight?",
    "Don't poke the cows! Well, maybe gently.",
  },
  held_shears = {
    "Eep! Don't cut my tiny baby nose!",
    "Nooo! I'm too young for a haircut!",
  },
  mob = {
    "Eek! Scary monster! Grown-ups, do something!",
    "Mommy! There's a green boom-guy outside!",
  },
  weather_rain = {
    "Yay, puddles! Splash splash splash!",
    "Sky water! Catch it on your tongue!",
  },
  build = {
    "Whoa! Are you building a giant castle for me?",
    "Put more blocks! Taller! Taller!",
  },
}

-- Separate Wandering Trader dialogue pool
VillagerNews.trader_lines = {
  ambient = {
    "Exotic wares from distant lands! Totally didn't find them in a ditch!",
    "Don't mind the llamas. They spit when they're bored.",
    "Limited time offer! Wait, I say that every day.",
    "Two llamas, zero maps, 100% hustle!",
  },
  trade = {
    "A wise purchase from the finest wandering entrepreneur!",
    "No refunds across biomes! Thank you!",
  },
  weather_rain = {
    "Even the rain can't stop a traveling businessman! Only creepers can.",
    "My llamas are getting frizzy! Buy something fast!",
  },
  held_emerald = {
    "Ah, emeralds! My favorite biome!",
    "Step right up! Today's special: rare blue dye and pure vibes!",
  },
}

-- Villager-to-villager gossip templates
VillagerNews.gossip_templates = {
  high_rep = {
    "Psst! Did you hear? %s is basically a %s around here!",
    "Between us, %s cured my cousin and tips great emeralds. Respect!",
    "If %s walks in, roll out the green carpet! Rating: %s.",
  },
  neutral = {
    "Have you seen %s? They're staring at blocks again.",
    "Rumors say %s is %s. Let's keep watching.",
    "Hrmm... %s walked right past my stall without trading.",
  },
  low_rep = {
    "Watch out for %s! Word on the street is they're a %s!",
    "Keep your noses safe! %s has been causing trouble again!",
    "I heard %s upset the Iron Golem. Definitely a %s!",
  },
}

local function clamp(val, lo, hi)
  if val < lo then return lo end
  if val > hi then return hi end
  return val
end

local function pick(list)
  if not list or #list == 0 then return "" end
  return list[math.random(1, #list)]
end

function VillagerNews.get_reputation(player_id)
  return VillagerNews.state.reputation[tostring(player_id or "default")] or 0
end

function VillagerNews.get_reputation_tier(score)
  local s = tonumber(score) or 0
  for _, tier in ipairs(VillagerNews.reputation_tiers) do
    if s >= tier.min then
      return tier.name
    end
  end
  return "Public Menace"
end

function VillagerNews.adjust_reputation(player_id, delta_key_or_num)
  local key = tostring(player_id or "default")
  local delta = type(delta_key_or_num) == "number"
    and delta_key_or_num
    or (VillagerNews.reputation_deltas[delta_key_or_num] or 0)
  local updated = clamp(VillagerNews.get_reputation(key) + delta, -100, 100)
  VillagerNews.state.reputation[key] = updated
  return updated, VillagerNews.get_reputation_tier(updated)
end

local function emit(ctx, speaker, mood, message, broadcast_all, player_name)
  if not VillagerNews.settings.enabled then return end
  local profile = VillagerNews.moods[mood] or VillagerNews.moods.news
  local line = string.format("%s %s: %s", VillagerNews.prefix, speaker, message)
  if ctx and ctx.speak then
    ctx.speak({
      speaker = speaker,
      mood = mood,
      text = message,
      sound = profile.sound,
      pitch_mult = profile.pitch_mult,
      particle = profile.particle,
      cadence = profile.cadence,
      shake = profile.shake,
      subtitles = VillagerNews.settings.subtitles,
      voices = VillagerNews.settings.voices,
      lip_sync = VillagerNews.settings.lip_sync,
      target = player_name,
      broadcast = broadcast_all == true,
    })
  elseif broadcast_all and ctx and ctx.broadcast then
    ctx.broadcast(line)
  elseif player_name and ctx and ctx.send_player then
    ctx.send_player(player_name, line)
  else
    print(line)
  end
end

function VillagerNews.on_world_start(ctx)
  emit(ctx, "Villager #4", "news", "Da-da-da-da-da-da-da-da-da-da-da Villager News!", true)
  emit(ctx, "Villager #4", "happy", "Version 1.1 is live! Subtitles, lip sync, gossip, and special characters online!", true)
end

function VillagerNews.on_player_join(ctx, player_name)
  local name = player_name or "Traveler"
  emit(ctx, "Villager #4", "news", string.format("Breaking news! %s has entered the world. Use /vn handbook for settings!", name), true)
end

function VillagerNews.on_weather_change(ctx, weather)
  local w = tostring(weather or "clear"):lower()
  if w == "thunder" then
    emit(ctx, "Villager #9", "panicked", pick(VillagerNews.weather_lines.thunder), true)
  elseif w == "rain" then
    emit(ctx, "Villager #9", "suspicious", pick(VillagerNews.weather_lines.rain), true)
  else
    emit(ctx, "Villager #9", "happy", pick(VillagerNews.weather_lines.clear), true)
  end
end

function VillagerNews.on_player_death(ctx, player_name, cause)
  local name = player_name or "Someone"
  local reason = cause and tostring(cause) or "mysterious blocky circumstances"
  emit(ctx, "Villager #48", "shocked", string.format("Tragic news! %s has been defeated by %s. Three seconds of Hrmm.", name, reason), true)
end

function VillagerNews.on_day_change(ctx, day_number)
  local day = tonumber(day_number) or 1
  local headline = VillagerNews.headlines[(day % #VillagerNews.headlines) + 1]
  emit(ctx, "Villager #4", "news", string.format("Good morning! Day %d bulletin: %s", day, headline), true)
end

function VillagerNews.on_villager_interact(ctx, player_name, opts)
  local is_baby = opts and opts.is_baby
  local is_trader = opts and opts.is_trader
  local special = opts and opts.special
  if special and VillagerNews.special_characters[special] then
    local sc = VillagerNews.special_characters[special]
    emit(ctx, sc.name, special == "testificate" and "heroic" or "proud", pick(sc.lines or sc.dodge_lines), false, player_name)
    return
  end
  if is_baby then
    emit(ctx, "Baby Villager", "playful", pick(VillagerNews.baby_lines.ambient), false, player_name)
    return
  end
  if is_trader then
    emit(ctx, "Wandering Trader", "happy", pick(VillagerNews.trader_lines.ambient), false, player_name)
    return
  end
  local anchor = pick(VillagerNews.anchors)
  emit(ctx, anchor.name, "news", pick(VillagerNews.headlines), false, player_name)
end

function VillagerNews.on_shear_nose(ctx, player_name, villager_id)
  local id = tostring(villager_id or "villager")
  if VillagerNews.state.sheared_noses[id] then
    emit(ctx, "Villager", "angry", "MY NOSE IS ALREADY GONE! LEAVE ME ALONE!", false, player_name)
    return false
  end
  VillagerNews.state.sheared_noses[id] = true
  local rep, tier = VillagerNews.adjust_reputation(player_name, "shear_nose")
  emit(ctx, "Villager", "shocked", pick(VillagerNews.nose_sheared_lines), false, player_name)
  return true, rep, tier
end

function VillagerNews.on_gossip(ctx, player_name)
  if not VillagerNews.settings.gossip then return end
  local score = VillagerNews.get_reputation(player_name)
  local tier = VillagerNews.get_reputation_tier(score)
  local pool = score >= 20 and VillagerNews.gossip_templates.high_rep
    or (score <= -15 and VillagerNews.gossip_templates.low_rep or VillagerNews.gossip_templates.neutral)
  local line = string.format(pick(pool), player_name or "that traveler", tier)
  emit(ctx, "Village Gossip", score <= -15 and "suspicious" or "news", line, false, player_name)
end

function VillagerNews.on_command(ctx, sender, args)
  local sub = tostring((args and args[1]) or "help"):lower()
  if sub == "toggle" then
    VillagerNews.settings.enabled = not VillagerNews.settings.enabled
    return string.format("%s Broadcasts %s.", VillagerNews.prefix, VillagerNews.settings.enabled and "ENABLED" or "DISABLED")
  elseif sub == "subtitles" then
    VillagerNews.settings.subtitles = not VillagerNews.settings.subtitles
    return string.format("%s Subtitles %s.", VillagerNews.prefix, VillagerNews.settings.subtitles and "ON" or "OFF")
  elseif sub == "voices" then
    VillagerNews.settings.voices = not VillagerNews.settings.voices
    return string.format("%s Voiced dialogue %s.", VillagerNews.prefix, VillagerNews.settings.voices and "ON" or "OFF")
  elseif sub == "lipsync" then
    VillagerNews.settings.lip_sync = not VillagerNews.settings.lip_sync
    return string.format("%s Expressive lip sync %s.", VillagerNews.prefix, VillagerNews.settings.lip_sync and "ON" or "OFF")
  elseif sub == "gossip" then
    VillagerNews.settings.gossip = not VillagerNews.settings.gossip
    return string.format("%s Gossip system %s.", VillagerNews.prefix, VillagerNews.settings.gossip and "ON" or "OFF")
  elseif sub == "chat" then
    VillagerNews.settings.chat_transcript = not VillagerNews.settings.chat_transcript
    return string.format("%s Chat transcript %s.", VillagerNews.prefix, VillagerNews.settings.chat_transcript and "ON" or "OFF")
  elseif sub == "frequency" then
    local f = tostring((args and args[2]) or "normal"):lower()
    if f == "low" or f == "normal" or f == "high" then
      VillagerNews.settings.frequency = f
    end
    return string.format("%s Frequency set to %s.", VillagerNews.prefix, VillagerNews.settings.frequency)
  elseif sub == "reputation" then
    local s = VillagerNews.get_reputation(sender)
    return string.format("%s Reputation: %d (%s)", VillagerNews.prefix, s, VillagerNews.get_reputation_tier(s))
  elseif sub == "weather" then
    VillagerNews.on_weather_change(ctx, (args and args[2]) or "clear")
    return "Weather report broadcast!"
  elseif sub == "anchors" then
    local names = {}
    for _, a in ipairs(VillagerNews.anchors) do
      names[#names + 1] = string.format("%s (%s)", a.name, a.role)
    end
    return string.format("%s Anchors: %s", VillagerNews.prefix, table.concat(names, ", "))
  elseif sub == "breaking" then
    local parts = {}
    for i = 2, #(args or {}) do
      parts[#parts + 1] = tostring(args[i])
    end
    local msg = table.concat(parts, " ")
    if msg == "" then msg = pick(VillagerNews.headlines) end
    emit(ctx, "Villager #4", "news", "BREAKING NEWS! " .. msg, true)
    return "Breaking news broadcast!"
  end
  return VillagerNews.prefix .. " Usage: /vn <handbook|reputation|subtitles|voices|lipsync|gossip|chat|frequency|spawn|breaking|toggle>"
end

return VillagerNews
