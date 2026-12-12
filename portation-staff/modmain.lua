PrefabFiles = { "portation_staff" }

GLOBAL.TUNING.PORTATION_STAFF_USES = GetModConfigData("staff_uses") or 5

GLOBAL.STRINGS.NAMES.PORTATION_STAFF = "Portation Staff"
GLOBAL.STRINGS.RECIPE_DESC.PORTATION_STAFF = "Roads? Where you're going, you don't need roads."

local inspect_lines = {
    GENERIC = "beats walkin",
    WILLOW = "Does it catch on fire?",
    WOLFGANG = "Skipping leg day, but with magic.",
    WENDY = "Abigail says I'm cheating. She walks through walls anyway.",
    WX78 = "I WILL CALL IT THE MINION_MOVER_9000",
    WICKERBOTTOM = "At appears that space is the thing that's moving",
    WOODIE = "This makes me feel a little funny, Luce.",
    WAXWELL = "A shortcut through... a higher dimension.",
    WATHGRITHR = "There were dragöns in my youth. Nöw, a stick!",
    WEBBER = "Do all our feet get there at the same time?",
    WINONA = "You're telling me a portation orb teleported this staff?",
    WARLY = "It's like I'm dashing, to a door.",
    WORTOX = "And yet mortals complain of AI taking their jobs...",
    WORMWOOD = "Poof stick",
    WURT = "Prettiest rock, on a stick!",
    WALTER = "If we put one at camp, we can stay out till dark, Woby!",
    WANDA = "Behold! It's portable.",
}

for character, line in pairs(inspect_lines) do
    GLOBAL.STRINGS.CHARACTERS[character].DESCRIBE.PORTATION_STAFF = line
end

local Ingredient = GLOBAL.Ingredient

AddRecipe2("portation_staff", {
    Ingredient("telestaff", 1),
    Ingredient("vault_orb", 1),
    Ingredient("nightmarefuel", 2),
}, GLOBAL.TECH.MAGIC_THREE, {
    atlas = "images/inventoryimages/portation_staff.xml",
    image = "portation_staff.tex",
}, { "MAGIC" })

local actions = GLOBAL.ACTIONS

-- Hide Focus On in the bag so right-click equips the staff.
-- In the hand slot, Focus On takes priority over Unequip and opens the map.
AddComponentAction("INVENTORY", "vaultorbteleporter", function(inst, doer, available)
    if inst.prefab ~= "portation_staff" or doer.replica.inventory == nil
        or doer.replica.inventory:GetEquippedItem(GLOBAL.EQUIPSLOTS.HANDS) == inst then
        return
    end

    for index, action in ipairs(available) do
        if action == actions.STARTVAULTORBTELEPORT then
            table.remove(available, index)
            return
        end
    end
end)
