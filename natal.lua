-- natal.lua ? Aba "Natal" do Arasaka Gratis
    local natalScroll = CriarFarmScroll(tabNatal)
        natalScroll,
    local btnNatalAutoBoss = CriarBotaoFarmScroll(natalScroll, "MATAR BOSSES DE NATAL ⚔️", 2)
    local btnNatalBossConfig = CriarBotaoFarmScroll(natalScroll, "ESCOLHER BOSS NATAL ⚙️", 3)
    local natalBossInfo = Instance.new("TextLabel", natalScroll)
    natalBossInfo.Name = "NatalBossInfo";natalBossInfo.LayoutOrder = 4
    natalBossInfo.Size = UDim2.new(1,-6,0,48);natalBossInfo.BackgroundTransparency = 1
    natalBossInfo.Text = "Derrote cada boss natalino, colete o baú correspondente e avance ao próximo."
    natalBossInfo.TextColor3 = Color3.fromRGB(170,170,178);natalBossInfo.Font = Enum.Font.Gotham
    natalBossInfo.TextSize = 11;natalBossInfo.TextWrapped = true
    natalBossInfo.TextXAlignment = Enum.TextXAlignment.Left;natalBossInfo.TextYAlignment = Enum.TextYAlignment.Center
-- ARASAKA_NATAL_AUTOSHOP_BEGIN
    local natalShop = { Enabled = false, Generation = 0, Items = {}, Order = {}, Selected = {}, NextAttempt = {}, ModalGui = nil, RenderItems = nil, ModalInfo = nil }
    local btnNatalShopOpen = CriarBotaoFarmScroll(natalScroll, "SHOP", 5)
    btnNatalShopOpen.Text = "SHOP // VER ITENS"
    local btnNatalShopToggle = CriarBotaoFarmScroll(natalScroll, "AUTO BUY", 6)
    local natalShopStatus = Instance.new("TextLabel", natalScroll)
    natalShopStatus.Name = "NatalShopStatus"; natalShopStatus.LayoutOrder = 7
    natalShopStatus.Size = UDim2.new(1, -6, 0, 30); natalShopStatus.BackgroundTransparency = 1
    natalShopStatus.Text = "Status: carregando loja de Natal."
    natalShopStatus.TextColor3 = Color3.fromRGB(170, 170, 178); natalShopStatus.Font = Enum.Font.Gotham
    natalShopStatus.TextSize = 11; natalShopStatus.TextWrapped = true
    natalShopStatus.TextXAlignment = Enum.TextXAlignment.Left
    local natalShopSelectionInfo = Instance.new("TextLabel", natalScroll)
    natalShopSelectionInfo.Name = "NatalShopSelectionInfo"; natalShopSelectionInfo.LayoutOrder = 8
    natalShopSelectionInfo.Size = UDim2.new(1, -6, 0, 24); natalShopSelectionInfo.BackgroundTransparency = 1
    natalShopSelectionInfo.Text = "Selecionados: 0 // escolha pelo botão SHOP"
    natalShopSelectionInfo.TextColor3 = Color3.fromRGB(205, 205, 205); natalShopSelectionInfo.Font = Enum.Font.GothamBold
    natalShopSelectionInfo.TextSize = 11; natalShopSelectionInfo.TextXAlignment = Enum.TextXAlignment.Left
    local function getNatalShopRows()
    local function getNatalShopCard(itemId)
        local rows = getNatalShopRows()
    local function selectedNatalShopCount()
        for _, itemId in ipairs(natalShop.Order) do
            if natalShop.Selected[itemId] then count += 1 end
    local function updateNatalShopControls()
        local count = selectedNatalShopCount()
        natalShopSelectionInfo.Text = "Selecionados: " .. tostring(count) .. " // escolha pelo botão SHOP"
        if natalShop.ModalInfo then
            natalShop.ModalInfo.Text = tostring(count) .. " item(ns) selecionado(s)."
        if natalShop.Enabled then
            btnNatalShopToggle.Text = "AUTO BUY: ON "
            btnNatalShopToggle.BackgroundColor3 = Color3.fromRGB(40, 160, 40)
            btnNatalShopToggle.Active = true
            btnNatalShopToggle.Text = "AUTO BUY: OFF "
            btnNatalShopToggle.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
            btnNatalShopToggle.Active = true
            btnNatalShopToggle.Text = "AUTO BUY: ESCOLHA ITENS"
            btnNatalShopToggle.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
            btnNatalShopToggle.Active = false
    local function scanNatalShopCatalog()
        local rows = getNatalShopRows()
            natalShopStatus.Text = "Status: loja de Natal não carregada; abra a loja e tente novamente."
        natalShop.Items, natalShop.Order = {}, {}
            natalShop.Items[item.id] = item
            table.insert(natalShop.Order, item.id)
            if natalShop.Selected[item.id] == nil then natalShop.Selected[item.id] = false end
        updateNatalShopControls()
        if natalShop.RenderItems then natalShop.RenderItems() end
        natalShopStatus.Text = "Status: " .. tostring(#natalShop.Order) .. " itens encontrados na loja de Natal."
        return #natalShop.Order
        local card = getNatalShopCard(itemId)
    local function closeNatalShopModal()
        natalShop.RenderItems = nil
        natalShop.ModalInfo = nil
        if natalShop.ModalGui then pcall(function() natalShop.ModalGui:Destroy() end) end
        natalShop.ModalGui = nil
    local function openNatalShopModal()
        scanNatalShopCatalog()
            natalShopStatus.Text = "Status: interface do jogador indisponível."
        local old = playerGui:FindFirstChild("ArasakaNatalShopModal")
        modalGui.Name = "ArasakaNatalShopModal"; modalGui.IgnoreGuiInset = true
        natalShop.ModalGui = modalGui
        title.BackgroundTransparency = 1; title.Text = "ARASAKA // SHOP NATAL"
        close.Activated:Connect(closeNatalShopModal)
        natalShop.ModalInfo = info
            scanNatalShopCatalog()
            closeNatalShopModal()
            for index, itemId in ipairs(natalShop.Order) do
                local item = natalShop.Items[capturedId]
                local selected = natalShop.Selected[capturedId] == true
                    natalShop.Selected[capturedId] = not natalShop.Selected[capturedId]
                    updateNatalShopControls()
            updateNatalShopControls()
        natalShop.RenderItems = renderItems
    local function getNatalShopCurrency()
    local function setNatalShopEnabled(enabled)
        if enabled and selectedNatalShopCount() == 0 then
            natalShopStatus.Text = "Status: abra SHOP e marque os itens que deseja comprar."
            updateNatalShopControls()
        natalShop.Generation += 1
        local generation = natalShop.Generation
        natalShop.Enabled = enabled == true
        updateNatalShopControls()
        if not natalShop.Enabled then
            natalShopStatus.Text = "Status: Auto Buy natalino desativado."
        if #natalShop.Order == 0 then scanNatalShopCatalog() end
            while Core:IsAlive() and natalShop.Enabled and natalShop.Generation == generation do
                for _, itemId in ipairs(natalShop.Order) do
                    if not (Core:IsAlive() and natalShop.Enabled and natalShop.Generation == generation) then break end
                    if natalShop.Selected[itemId] then
                        if now >= (natalShop.NextAttempt[itemId] or 0) then
                            local item = natalShop.Items[itemId]
                            local card = getNatalShopCard(itemId)
                                natalShopStatus.Text = "Status: aguardando a loja de Natal carregar."
                                natalShopStatus.Text = "Status: entre na ChristmasGym para comprar os itens."
                                natalShopStatus.Text = "Status: aguardando estoque de " .. itemName .. "."
                                natalShopStatus.Text = "Status: item indisponível — " .. itemName .. "."
                                natalShopStatus.Text = "Status: o executor não disponibilizou o acionamento da loja."
                                local currency = getNatalShopCurrency()
                                natalShop.NextAttempt[itemId] = now + 10
                                natalShopStatus.Text = "Status: comprando " .. itemName .. "."
                                    natalShopStatus.Text = "Status: falha ao acionar a compra de " .. itemName .. "."
                                    warn("[ARASAKA NATAL SHOP]", err)
                                    while Core:IsAlive() and natalShop.Enabled and natalShop.Generation == generation and os.clock() < deadline do
                                        natalShopStatus.Text = "Status: compra confirmada — " .. itemName .. "."
                                        natalShopStatus.Text = "Status: compra não confirmada — confira estoque e Candy Canes."
                                    if natalShop.RenderItems then natalShop.RenderItems() end
                if not hasSelection then natalShopStatus.Text = "Status: marque os itens que deseja comprar." end
    btnNatalShopOpen.Activated:Connect(function()
        openNatalShopModal()
    btnNatalShopToggle.Activated:Connect(function()
        setNatalShopEnabled(not natalShop.Enabled)
    scanNatalShopCatalog()
    updateNatalShopControls()
-- ARASAKA_NATAL_AUTOSHOP_END
    local btnNatalCorridorTest = CriarBotaoFarmScroll(natalScroll, "AUTO BOSS CORREDOR // TESTE", 9)
    local natalCorridorTestStatus = Instance.new("TextLabel", natalScroll)
    natalCorridorTestStatus.Name = "NatalCorridorTestStatus"; natalCorridorTestStatus.LayoutOrder = 10
    natalCorridorTestStatus.Size = UDim2.new(1, -6, 0, 30); natalCorridorTestStatus.BackgroundTransparency = 1
    natalCorridorTestStatus.Text = "Teste separado: Gilded Gingerbread Wanderer."
    natalCorridorTestStatus.TextColor3 = Color3.fromRGB(170, 170, 178); natalCorridorTestStatus.Font = Enum.Font.Gotham
    natalCorridorTestStatus.TextSize = 11; natalCorridorTestStatus.TextWrapped = true
    natalCorridorTestStatus.TextXAlignment = Enum.TextXAlignment.Left
    local natalCorridorTestActive = false
    local natalCorridorTestGeneration = 0
    local natalCorridorSavedCharacter, natalCorridorSavedCFrame = nil, nil
    local natalCorridorCapturedFarm = false
    local function updateNatalCorridorTestButton()
        btnNatalCorridorTest.Text = natalCorridorTestActive and "AUTO BOSS CORREDOR // ON " or "AUTO BOSS CORREDOR // TESTE: OFF "
        btnNatalCorridorTest.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
    updateNatalCorridorTestButton()
    local btnNatalLightsAuto = CriarBotaoFarmScroll(natalScroll, "NORTHEN LIGHTS AUTO", 11)
    local natalLightsStatus = Instance.new("TextLabel", natalScroll)
    natalLightsStatus.Name = "NatalLightsStatus"; natalLightsStatus.LayoutOrder = 12
    natalLightsStatus.Size = UDim2.new(1, -6, 0, 44); natalLightsStatus.BackgroundTransparency = 1
    natalLightsStatus.Text = "Northen Lights Auto: OFF. Ative para ir a maquina do evento e voltar ao peso depois."
    natalLightsStatus.TextColor3 = Color3.fromRGB(170, 170, 178); natalLightsStatus.Font = Enum.Font.Gotham
    natalLightsStatus.TextSize = 11; natalLightsStatus.TextWrapped = true
    natalLightsStatus.TextXAlignment = Enum.TextXAlignment.Left; natalLightsStatus.TextYAlignment = Enum.TextYAlignment.Center
        pcall(function() if natalLightsStatus.Parent then natalLightsStatus.Text = text end end)
    local function updateNatalLightsButton()
        btnNatalLightsAuto.Text = nlAutoActive and "NORTHEN LIGHTS AUTO: ON" or "NORTHEN LIGHTS AUTO: OFF"
        btnNatalLightsAuto.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
    updateNatalLightsButton()
    btnNatalLightsAuto.Activated:Connect(function()
        updateNatalLightsButton()
    local function updateNatalBossButton()
        local active=autoFarmActive and bossEventMode=="Natal"
        btnNatalAutoBoss.Text=active and "AUTO BOSS NATAL: ON "or"AUTO BOSS NATAL: OFF "
        btnNatalAutoBoss.BackgroundColor3=Color3.fromRGB(14,14,14)
        if bossEventMode=="Natal"then return nil end
    local NATAL_BOSS_SELECTION_KEYS={}
    for _,def in ipairs(CHRISTMAS_BOSSES)do table.insert(NATAL_BOSS_SELECTION_KEYS,def.key)end
    local BossSelection,NatalBossSelection={},{}
    for _,key in ipairs(NATAL_BOSS_SELECTION_KEYS)do NatalBossSelection[key]=true end
        if CHRISTMAS_BOSSES_BY_KEY[name]then return bossEventMode=="Natal"and NatalBossSelection[name]==true end
        if not saved.detached and Core.BossEventMode~="Natal" then
        if Core.BossEventMode=="Natal" then team=saved.pets end
        if Core.BossEventMode~="Natal" and not switchDamagePets(team,abort,options and options.UnequipBeforeJump and not saved.petAttempted)then
        if Core.BossEventMode~="Natal" and not switchDamagePets(saved.pets,abort,false)then status("Time anterior ainda não confirmado.");return false end
        if Core.BossEventMode=="Natal" then return true end
        local entries={{Mode="Normal",Name=normalBossConfig.CHEST_OPENED_EVENT_NAME or "bossChestOpenedEvent"},{Mode="Natal",Name="christmasBossChestOpened"}}
                        if (entry.Mode=="Natal"and seasonal)or(entry.Mode=="Normal"and not seasonal)then confirmBossReward(chest)end
        if bossEventMode=="Natal" and os.clock()-(BossReward.WaitStarted or os.clock())>=25 then BossReward.Unavailable=true;BossReward.UnavailableReason="Tempo de coleta esgotado";return true end
        if (bossEventMode=="Normal"or bossEventMode=="Natal")and normalBossChestClaimed then BossReward.Claimed=true;return true end
        if def then local target=nil;local wantId=BOSS_ID_BY_NAME[def.name];for _,m in ipairs(workspace:GetChildren())do if m.Name==def.name and m:IsA("Model")then local id=m:GetAttribute("BossId");local idOk=(wantId==nil) or id==nil or id==wantId;local hp=m:GetAttribute("Health");if idOk and(hp==nil or hp>0)then target=m;break end end end;if target then BOSS_STREAM_POS[key]=target:GetPivot().Position;return getBossTargetInstancePosition(target)end;if bossEventMode=="Natal" then local sp=BOSS_STREAM_POS[key];if sp then task.spawn(function()pcall(function()player:RequestStreamAroundAsync(sp)end)end)end end;return nil end
        if bossEventMode=="Natal"then for _,key in ipairs(NATAL_BOSS_SELECTION_KEYS)do if NatalBossSelection[key]then table.insert(keys,1,key)end end
        if Core.BossEventMode=="Natal" then return end
    BossAutoEnabled = function() return autoFarmActive and (bossEventMode=="Normal"or bossEventMode=="Natal") end
        if Core.BossEventMode=="Natal" then return end
    local function finishNatalCorridorTest(message, generation)
        if generation and generation ~= natalCorridorTestGeneration then return end
        natalCorridorTestActive = false
        updateNatalCorridorTestButton()
        if natalCorridorSavedCharacter and natalCorridorSavedCFrame and player.Character == natalCorridorSavedCharacter then
            local root = natalCorridorSavedCharacter:FindFirstChild("HumanoidRootPart")
                root.CFrame = natalCorridorSavedCFrame
        natalCorridorSavedCharacter, natalCorridorSavedCFrame = nil, nil
        if natalCorridorCapturedFarm then
            natalCorridorCapturedFarm = false
        if message then natalCorridorTestStatus.Text = message end
    local function toggleNatalCorridorTest()
        if natalCorridorTestActive then
            natalCorridorTestGeneration += 1
            natalCorridorTestActive = false
            Core:StopWorker("Farms.NatalCorridorTest")
            finishNatalCorridorTest("Auto Boss Corredor de teste parado.", natalCorridorTestGeneration)
            natalCorridorTestStatus.Text = "Desative o Auto Boss atual e aguarde a restauração da farm para iniciar o teste."
        natalCorridorTestGeneration += 1
        local generation = natalCorridorTestGeneration
        natalCorridorTestActive = true
        natalCorridorCapturedFarm = false
        natalCorridorSavedCharacter, natalCorridorSavedCFrame = nil, nil
        updateNatalCorridorTestButton()
        natalCorridorTestStatus.Text = "Aguardando o Gilded Gingerbread Wanderer aparecer."
        local started = Core:StartWorker("Farms.NatalCorridorTest", function(isAlive)
            while isAlive() and natalCorridorTestActive and natalCorridorTestGeneration == generation do
                    natalCorridorTestStatus.Text = "Aguardando o Gilded Gingerbread Wanderer aparecer."
                        natalCorridorTestStatus.Text = "Aguardando o personagem ficar pronto."
                        if not natalCorridorCapturedFarm then
                            natalCorridorSavedCharacter, natalCorridorSavedCFrame = character, root.CFrame
                            natalCorridorCapturedFarm = true
                        elseif character ~= natalCorridorSavedCharacter then
                            natalCorridorSavedCharacter, natalCorridorSavedCFrame = character, root.CFrame
                            natalCorridorTestStatus.Text = string.format("Gilded Gingerbread Wanderer // golpes registrados: %d / 20", hitsRegistered)
                            natalCorridorTestStatus.Text = "Aguardando o ponto de ataque do Wanderer."
            finishNatalCorridorTest(finishMessage, generation)
            finishNatalCorridorTest("Não foi possível iniciar o worker do teste.", generation)
    Core:AddCleanup("NatalCorridorTest", function()
        if natalCorridorTestActive then
            natalCorridorTestGeneration += 1
            natalCorridorTestActive = false
            Core:StopWorker("Farms.NatalCorridorTest")
            finishNatalCorridorTest("Teste do corredor encerrado ao descarregar o script.", natalCorridorTestGeneration)
                            if previousPrompt and(bossEventMode=="Normal"or bossEventMode=="Natal")then refusedBossChestPrompts[previousPrompt]=true end
                            if bossEventMode=="Natal" then resetBossSelectionSequence() end
                        local chestPrompt=(bossEventMode=="Normal"or bossEventMode=="Natal")and getActiveBossChestPrompt()
        local normalCount,natalCount=0,0
        for _,key in ipairs(NATAL_BOSS_SELECTION_KEYS)do if NatalBossSelection[key]then natalCount+=1 end end
        btnNatalBossConfig.Text=string.format("ESCOLHER BOSS NATAL ⚙️ // %d/%d",natalCount,#NATAL_BOSS_SELECTION_KEYS)
    local function openBossSelectionMenu(natalOnly)
        local panel=Instance.new("Frame",gui);panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.Size=UDim2.new(0,430,0,natalOnly and 395 or 438);panel.BackgroundColor3=Color3.fromRGB(7,7,7);panel.BorderSizePixel=0
        title.Text=natalOnly and "ARASAKA // SELEÇÃO DE BOSSES NATAL"or"ARASAKA // SELEÇÃO DE BOSSES";title.TextColor3=Color3.fromRGB(244,247,252);title.Font=Enum.Font.GothamBlack;title.TextSize=13;title.TextXAlignment=Enum.TextXAlignment.Left
        sub.Text=natalOnly and "ESCOLHA ENTRE OS BOSSES NATALINOS T1–T5"or"ESCOLHA APENAS OS BOSSES NORMAIS 1–6";sub.TextColor3=Color3.fromRGB(145,40,40);sub.Font=Enum.Font.Code;sub.TextSize=8;sub.TextXAlignment=Enum.TextXAlignment.Left
        local list=Instance.new("ScrollingFrame",panel);list.Position=UDim2.new(0,14,0,70);list.Size=UDim2.new(1,-28,0,natalOnly and 230 or 276);list.BackgroundTransparency=1;list.BorderSizePixel=0;list.ScrollBarThickness=4;list.ScrollBarImageColor3=Color3.fromRGB(150,25,25);list.ScrollingDirection=Enum.ScrollingDirection.Y
        local selection=natalOnly and NatalBossSelection or BossSelection;local rows={}
        if natalOnly then for _,def in ipairs(CHRISTMAS_BOSSES)do table.insert(rows,{key=def.key,label="NATAL T"..tostring(def.tier),internal=def.name})end
    btnNatalBossConfig.Activated:Connect(function()playClickSound();openBossSelectionMenu(true)end)
        updateNatalBossButton()
        if natalCorridorTestActive then
            natalCorridorTestStatus.Text = "Desative o Auto Boss Corredor de teste antes de iniciar outro Auto Boss."
        local natalBossStatus=statusLabel(natalScroll,"NatalBossRuntimeStatus")
                if autoFarmActive and (bossEventMode=="Normal"or bossEventMode=="Natal")then
                        local selection=bossEventMode=="Natal"and NatalBossSelection or BossSelection
                natalBossStatus.Text="Status: "..message
    btnNatalAutoBoss.Activated:Connect(function()toggleBossMode("Natal")end)
    btnNatalCorridorTest.Activated:Connect(function()
        toggleNatalCorridorTest()
