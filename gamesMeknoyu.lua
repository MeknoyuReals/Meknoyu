-- [[ SUPPORTED GAMES LIST ]] --

local CurrentPlaceId = game.PlaceId

local SupportedGames = {
    [80469437126309] = { Name = "Murder Mystery 2 Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/mm2.lua" },
    [120219252362013] = { Name = "Throw a Food for Animals Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/ThrowaFoodAnim.lua" },
    [83645629621104] = { Name = "Forsaken Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/Forsaken.lua" },
    [815405518] = { Name = "The Floor Is Lava Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/thefloorislava.lua" },
    [4580204640] = { Name = "Survive the Killer Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/SurvivetheKiller.lua" },
    [121268060261990] = { Name = "Suspect Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/Suspect.lua" },
    [126922689754590] = { Name = "Quiet or Die Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/QuietorDie.lua" },
    [93978595733734] = { Name = "Violence District Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/ViolenceDistrict.lua" },
    [126884695634066] = { Name = "Grow a Garden Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/GrowaGarden.lua" },
    [80978566387592] = { Name = "Steal An Egg Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/StealAnEgg.lua" },
    [155615604] = { Name = "Prison Life Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/Prisonlife.lua" },
    [189707] = { Name = "Natural Disaster Survival Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/Naturaldisastersurvival.lua" },
    [6516141723] = { Name = "Doors Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/Doors.lua" },
    [123969755970816] = { Name = "Ant Evolution Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/AntEvo.lua" },
    [9273658706] = { Name = "Backrooms Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/Backrooms.lua" },
    [87018676608089] = { Name = "Pistol Arena Script", Url = "https://raw.githubusercontent.com/MeknoyuReals/Meknoyu/refs/heads/main/PistolArena.lua" },
}

local function checkGame(targetPlaceId)
    local placeId = tonumber(targetPlaceId) or CurrentPlaceId
    if not placeId then
        return false, nil
    end

    local gameData = SupportedGames[placeId]
    if gameData then
        return true, gameData
    end

    return false, nil
end

local env = (getgenv and getgenv()) or _G
env.SupportedGames = SupportedGames
env.IsSupportedGame = checkGame

return checkGame(CurrentPlaceId)
