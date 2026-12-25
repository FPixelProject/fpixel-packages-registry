-- Villager News — FPixel v3 World Package (Lua Mod)
-- Bedrock Villager News addon port for FPixel v3 (Minecraft 26.3)
-- Creator: jayverrijt (https://github.com/jayverrijt)

local VillagerNews = {
  id = "villager-news",
  name = "Villager News",
  version = "1.0.0",
  author = "jayverrijt",
  enabled = true,
  anchors = {
    { id = "villager_4", name = "Villager #4", role = "Lead News Anchor" },
    { id = "villager_9", name = "Villager #9", role = "Field Reporter & Weather" },
    { id = "villager_48", name = "Villager #48", role = "Senior Investigative Reporter" },
    { id = "villager_14", name = "Villager #14", role = "Helicopter Pilot" },
  },
  headlines = {
    "Breaking news! Someone just punched a tree and nobody knows why.",
    "Reports confirm local villagers are still saying 'Hrmm' in response to all questions.",
    "Villager #9 reports that dirt blocks remain brown. More updates at noon.",
    "Alert! A creeper has been spotted claiming it is 'just here for a hug'.",
    "Traffic update: the local minecart rail is delayed due to a sheep standing on the tracks.",
    "Sports desk: Villager #4 has broken the record for staring straight ahead.",
    "Economy report: emerald prices remain completely unreasonable. Thank you.",
  },
  prefix = "[Villager News]",
}

local function pick_anchor(index)
  local count = #VillagerNews.anchors
  local idx = ((index or 1) - 1) % count + 1
  return VillagerNews.anchors[idx]
end

local function broadcast(ctx, speaker, message)
  if not VillagerNews.enabled then
    return
  end
  local formatted = string.format("%s %s: %s", VillagerNews.prefix, speaker, message)
  if ctx and ctx.broadcast then
    ctx.broadcast(formatted)
  else
    print(formatted)
  end
end

function VillagerNews.on_world_start(ctx)
  broadcast(ctx, "Villager #4", "Da-da-da-da-da-da-da-da-da-da-da Villager News!")
  broadcast(ctx, "Villager #4", "We are live! Back to the world after this short commercial break.")
end

function VillagerNews.on_player_join(ctx, player_name)
  local name = player_name or "Traveler"
  broadcast(
    ctx,
    "Villager #4",
    string.format("Breaking news! %s has just entered the world. Villager #9 is on the scene!", name)
  )
end

function VillagerNews.on_weather_change(ctx, weather)
  local w = tostring(weather or "clear"):lower()
  if w == "thunder" then
    broadcast(ctx, "Villager #9", "I am live in the Villager #14 helicopter! It is raining AND exploding! Send help!")
  elseif w == "rain" then
    broadcast(ctx, "Villager #9", "Weather update: sky water is falling. Villagers are running in circles.")
  else
    broadcast(ctx, "Villager #9", "Good news! The skies are clear. It is a wonderful day for saying Hrmm.")
  end
end

function VillagerNews.on_player_death(ctx, player_name, cause)
  local name = player_name or "Someone"
  local reason = cause and tostring(cause) or "mysterious blocky circumstances"
  broadcast(
    ctx,
    "Villager #48",
    string.format("Tragic news! %s has been defeated by %s. We are holding a 3-second Hrmm of silence.", name, reason)
  )
end

function VillagerNews.on_day_change(ctx, day_number)
  local day = tonumber(day_number) or 1
  local headline = VillagerNews.headlines[(day % #VillagerNews.headlines) + 1]
  broadcast(ctx, "Villager #4", string.format("Good morning! Day %d bulletin: %s", day, headline))
end

function VillagerNews.on_villager_interact(ctx, player_name)
  local anchor = pick_anchor(math.random(1, #VillagerNews.anchors))
  local headline = VillagerNews.headlines[math.random(1, #VillagerNews.headlines)]
  local line = string.format("%s %s (to %s): %s", VillagerNews.prefix, anchor.name, player_name or "you", headline)
  if ctx and ctx.send_player then
    ctx.send_player(player_name, line)
  else
    print(line)
  end
end

function VillagerNews.on_command(ctx, sender, args)
  local sub = tostring((args and args[1]) or "help"):lower()
  if sub == "toggle" then
    VillagerNews.enabled = not VillagerNews.enabled
    return string.format("%s Broadcasts %s.", VillagerNews.prefix, VillagerNews.enabled and "ENABLED" or "DISABLED")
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
    if msg == "" then
      msg = VillagerNews.headlines[math.random(1, #VillagerNews.headlines)]
    end
    broadcast(ctx, "Villager #4", "BREAKING NEWS! " .. msg)
    return "Breaking news broadcast!"
  end
  return VillagerNews.prefix .. " Usage: /villagernews <breaking [msg]|weather|anchors|toggle>"
end

return VillagerNews
