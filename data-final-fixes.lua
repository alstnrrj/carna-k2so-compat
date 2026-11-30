local PACK = "carnal-science-pack"
local DATA = "carna-k2so-mechanosynthesis-research-data"

-------------------------------------------------------------------------------
-- Science group (science-tab): put card and research data in K2SO rows
-------------------------------------------------------------------------------
if mods["science-tab"] then
  local items = data.raw.item
  local subgroups = data.raw["item-subgroup"]

  local function place(name, subgroup, after)
    local item = items[name]
    if not (item and subgroups[subgroup]) then return end
    item.subgroup = subgroup
    local prev = items[after]
    if prev and prev.subgroup == subgroup and prev.order then
      item.order = prev.order .. "-carna"
    end
  end

  place(DATA, "krastorio-research-data", "kr-electromagnetic-research-data")
  place(PACK, "xy-tech-card-2", "electromagnetic-science-pack")

  -- Recipes follow their item
  for _, name in pairs({ PACK, DATA }) do
    local recipe = data.raw.recipe[name]
    if recipe then
      recipe.subgroup = nil
      recipe.order = nil
    end
  end

  local cooling = data.raw.recipe[PACK .. "-cooling"]
  if cooling and items[PACK] then
    cooling.order = items[PACK].order
  end
end

-------------------------------------------------------------------------------
-- Optional: Carnan tech cards join xyrc's MLE tech cost scaling (2x)
-------------------------------------------------------------------------------
local function apply_inflation()
  local MULTI = 2
  if not settings.startup["carna-k2so-tech-inflation"].value then return end
  if not mods["xy-k2so-enhancements-nulls-fork"] then return end
  local xy = settings.startup["xy-tech-inflation"]
  if not (xy and xy.value) then return end

  local scale = 1
  local s = settings.startup["xy-tech-inflation-scale"]
  if s then scale = (tonumber(string.match(s.value, "%d+")) or 100) / 100 end

  local counts = CARNA_K2SO_COMPAT_COUNTS or {}

  local function uses_pack(tech)
    for _, ing in pairs(tech.unit.ingredients or {}) do
      if (ing[1] or ing.name) == PACK then return true end
    end
    return false
  end

  for name, tech in pairs(data.raw.technology) do
    if not tech.upgrade and tech.unit and tech.unit.count and counts[name] and uses_pack(tech) then
      -- Only the highest multiplier applies, like xyrc's scaling
      local target = math.ceil(counts[name] * MULTI * scale)
      if target > tech.unit.count then
        tech.unit.count = target
      end
    end
  end
end
apply_inflation()
