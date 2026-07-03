global("FOODTAGDEFINITIONS")
FOODTAGDEFINITIONS = FOODTAGDEFINITIONS or {}

global("AddFoodTag")
AddFoodTag = function(tag, data)
	local mergedData = FOODTAGDEFINITIONS[tag] or {}

	for k, v in pairs(data) do
		mergedData[k] = v
	end

	FOODTAGDEFINITIONS[tag] = mergedData
end

local ModAtlas = "images/ingredientimages/cac_ingredientimages.xml"

AddFoodTag("bread",      { name = STRINGS.NAMES.INGREDIENTS_BREAD,      atlas = ModAtlas })
AddFoodTag("flour",      { name = STRINGS.NAMES.INGREDIENTS_FLOUR,      atlas = ModAtlas })
AddFoodTag("foliage",    { name = STRINGS.NAMES.INGREDIENTS_FOLIAGE,    atlas = ModAtlas })
AddFoodTag("chicken",    { name = STRINGS.NAMES.INGREDIENTS_CHICKEN,    atlas = ModAtlas })
AddFoodTag("chickenegg", { name = STRINGS.NAMES.INGREDIENTS_CHICKENEGG, atlas = ModAtlas })
AddFoodTag("pepper",     { name = STRINGS.NAMES.INGREDIENTS_PEPPER,     atlas = ModAtlas })
AddFoodTag("spotspice",  { name = STRINGS.NAMES.INGREDIENTS_SPOTSPICE,  atlas = ModAtlas })