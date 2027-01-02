-- loader.lua — Carregador do Arasaka Gratis (modular)
-- Baixa e executa hub.lua, que chama as abas em cadeia.
local BASE = "https://raw.githubusercontent.com/SAFRAN0V/Arasaka/main/"

local function httpGet(url)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and type(res) == "string" and res ~= "" then return res end
    local okHttp, http = pcall(function() return game:GetService("HttpService") end)
    if okHttp and http then
        local ok2, res2 = pcall(function() return http:GetAsync(url) end)
        if ok2 and type(res2) == "string" and res2 ~= "" then return res2 end
    end
    if type(syn) == "table" and type(syn.request) == "function" then
        local ok3, r = pcall(function() return syn.request({Url = url, Method = "GET"}) end)
        if ok3 and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then return r.Body end
    end
    if type(request) == "function" then
        local ok4, r = pcall(function() return request({Url = url, Method = "GET"}) end)
        if ok4 and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then return r.Body end
    end
    if type(http_request) == "function" then
        local ok5, r = pcall(function() return http_request({Url = url, Method = "GET"}) end)
        if ok5 and type(r) == "table" and type(r.Body) == "string" and r.Body ~= "" then return r.Body end
    end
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

-- Ordem de execução (mesma do repositório Premium)
local files = {
    "hub.lua",
    "inicio.lua",
    "doar.lua",
    "extras.lua",
    "calculadora.lua",
    "chat.lua",
    "farms.lua",
    "encantamentos.lua",
    "teleportes.lua",
    "pets.lua",
    "visual.lua",
    "configuracoes.lua",
}

for _, name in ipairs(files) do
    if not runFile(name) then break end
end
