-- loader.lua — Carregador do Arasaka Gratis
local BASE = "https://raw.githubusercontent.com/SAFRAN0V/Arasaka/main/"

local function httpGet(url)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" and res ~= "" then return res end
    return nil
end

local src = httpGet(BASE .. "hub.lua")
if type(src) == "string" and src ~= "" then
    local fn = loadstring(src)
    if fn then fn() else warn("Erro de compilação") end
else
    warn("Falha ao baixar hub.lua")
end
