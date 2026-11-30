-- Carna science pack -> K2SO tech card
-- Done in the data stage so K2SO's data-updates also generates the cooling recipe.

local PACK = "carnal-science-pack"
local DATA = "carna-k2so-mechanosynthesis-research-data"
local GFX = "__carna-k2so-compat__/graphics/"
local CARD_ICON = GFX .. "mechanosynthesis-tech-card.png"
local DATA_ICON = GFX .. "mechanosynthesis-research-data.png"
local TECH_ICON = GFX .. "mechanosynthesis-tech-card-research.png"

local item = data.raw.item[PACK] or data.raw.tool[PACK]
local recipe = data.raw.recipe[PACK]
local tech = data.raw.technology[PACK]
if not (item and recipe and tech) then return end

-- Research data item
data:extend({
  {
    type = "item",
    name = DATA,
    icon = DATA_ICON,
    icon_size = 64,
    subgroup = item.subgroup or "science-pack",
    order = (item.order or "i-d") .. "-a",
    stack_size = 200,
    weight = 1 * kg,
    default_import_location = "carna",
  },
})

-- Old pack recipe now makes research data
local data_recipe = table.deepcopy(recipe)
data_recipe.name = DATA
data_recipe.main_product = DATA
for _, result in pairs(data_recipe.results or {}) do
  if result.name == PACK then result.name = DATA end
end
data:extend({ data_recipe })

-- Pack recipe becomes the tech card recipe (research server)
data.raw.recipe[PACK] = {
  type = "recipe",
  name = PACK,
  enabled = false,
  categories = { "kr-tech-cards" },
  subgroup = recipe.subgroup,
  order = recipe.order,
  group = recipe.group,
  energy_required = 20,
  ingredients = {
    { type = "item", name = "kr-blank-tech-card", amount = 5 },
    { type = "item", name = DATA, amount = 5 },
  },
  results = { { type = "item", name = PACK, amount = 5, reset_freshness_on_craft = true } },
  main_product = PACK,
  allow_productivity = true,
  show_amount_in_title = false,
  always_show_products = true,
  always_fresh = true,
}

-- Card item look and name (single icon: K2SO's cooling recipe reads item.icon)
item.icon = CARD_ICON
item.icon_size = 64
item.icons = nil
item.pictures = nil
item.localised_name = { "item-name.carna-k2so-mechanosynthesis-tech-card" }

-- Technology also unlocks the research data recipe
tech.effects = tech.effects or {}
table.insert(tech.effects, { type = "unlock-recipe", recipe = DATA })
tech.icon = TECH_ICON
tech.icon_size = 256
tech.icons = nil
tech.localised_name = { "item-name.carna-k2so-mechanosynthesis-tech-card" }
tech.localised_description = { "technology-description.carna-k2so-mechanosynthesis-tech-card" }
