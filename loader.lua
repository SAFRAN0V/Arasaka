-- loader.lua — Carregador do Arasaka Gratis (modular)
local BASE = "https://raw.githubusercontent.com/SAFRAN0V/Arasaka/main/"

local function httpGet(url)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" and res ~= "" then return res end
    return nil
end

local function runFile(name)
    local src = httpGet(BASE .. name)
    if type(src) ~= "string" or src == "" then
        warn("[ArasakaGratis] Falha ao baixar " .. name)
        return false
    end
    local fn, err = (loadstring or load)(src, "@" .. name)
    if not fn then
        warn("[ArasakaGratis] Erro de compilação em " .. name .. ": " .. tostring(err))
        return false
    end
    local ok, runErr = xpcall(fn, debug.traceback)
    if not ok then
        warn("[ArasakaGratis] Erro ao executar " .. name .. ": " .. tostring(runErr))
        return false
    end
    return true
end

local files = {
    "hub.lua",
    "inicio.lua",
    "doar.lua",
    "extras.lua",
    "calculadora.lua",
    "chat.lua",
    "farms.lua",
    "eventos.lua",
    "encantamentos.lua",
    "teleportes.lua",
    "pets.lua",
    "visual.lua",
    "configuracoes.lua",
}

for _, name in ipairs(files) do
    if not runFile(name) then break end
end
