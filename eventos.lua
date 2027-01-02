-- eventos.lua - Aba Eventos (Northern Lights Auto)
    local eventoScroll = CriarFarmScroll(tabEventos)
    local NL_EVENT_ID = "NorthernLights"
    local nlAutoActive = false
    local nlGeneration = 0
    local btnNatalLightsAuto = CriarBotaoFarmScroll(natalScroll, "NORTHEN LIGHTS AUTO", 11)
    local natalLightsStatus = Instance.new("TextLabel", natalScroll)
    natalLightsStatus.Name = "NatalLightsStatus"; natalLightsStatus.LayoutOrder = 12
    natalLightsStatus.Size = UDim2.new(1, -6, 0, 44); natalLightsStatus.BackgroundTransparency = 1
    natalLightsStatus.Text = "Northen Lights Auto: OFF. Ative para ir a maquina do evento e voltar ao peso depois."
    natalLightsStatus.TextColor3 = Color3.fromRGB(170, 170, 178); natalLightsStatus.Font = Enum.Font.Gotham
    natalLightsStatus.TextSize = 11; natalLightsStatus.TextWrapped = true
    natalLightsStatus.TextXAlignment = Enum.TextXAlignment.Left; natalLightsStatus.TextYAlignment = Enum.TextYAlignment.Center
    local function setNLStatus(text)
        pcall(function() if natalLightsStatus.Parent then natalLightsStatus.Text = text end end)
    end
    local function updateNatalLightsButton()
        btnNatalLightsAuto.Text = nlAutoActive and "NORTHEN LIGHTS AUTO: ON" or "NORTHEN LIGHTS AUTO: OFF"
        btnNatalLightsAuto.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
    end
    updateNatalLightsButton()

    local NL_TE = nil
    local function nlGetTimedEvents()
        if NL_TE == nil then
            local ok, mod = pcall(function()
                return require(ReplicatedStorage.shared.modules.TimedEvents)
            end)
            if ok and type(mod) == "table" then NL_TE = mod end
        end
        return NL_TE
    end
    local function nlGetStatus()
        local TE = nlGetTimedEvents()
        if not TE then return nil end
        local ok, ev = pcall(function() return TE.Get("NorthernLights") end)
        if not ok or not ev then return nil end
        local now = workspace:GetServerTimeNow()
        local ok2, st = pcall(function() return TE.GetStatus(ev, now) end)
        if not ok2 or type(st) ~= "table" then return nil end
        local active = false
        pcall(function() active = TE.IsActive(ev, now) == true end)
        st.ActiveNow = active
        st.Now = now
        return st
    end
    local function nlCollectMachines()
        local list = {}
        local ok, tagged = pcall(function()
            return CollectionService:GetTagged(NL_MACHINE_TAG)
        end)
        if not ok or type(tagged) ~= "table" then return list end
        for _, m in ipairs(tagged) do
            if m and m:IsA("Model") and m:IsDescendantOf(workspace) then
                local id = m:GetAttribute("TimedEventId")
                if id == nil or id == NL_EVENT_ID then
                    table.insert(list, m)
                end
            end
        end
        return list
    end
    local function nlMachineSeat(m)
        local seat = m:FindFirstChild("interactSeat", true)
        if seat and seat:IsA("Seat") then return seat end
        seat = m:FindFirstChildWhichIsA("Seat", true)
        if seat then return seat end
        local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
        return part
    end
    local function nlMachinePos(m)
        local seat = nlMachineSeat(m)
        if seat then return seat.Position, seat end
        local ok, cf = pcall(function() return m:GetPivot() end)
        if ok and cf then return cf.Position, nil end
        return nil, nil
    end
    local function nlNearestMachine()
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local best, bestD = nil, math.huge
        for _, m in ipairs(nlCollectMachines()) do
            local pos = nlMachinePos(m)
            if pos then
                local d = hrp and (hrp.Position - pos).Magnitude or 0
                if d < bestD then bestD = d; best = m end
            end
        end
        return best, bestD
    end
    local function nlIsMountedOn(machine)
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return false end
        local mi = player:FindFirstChild("machineInUse")
        local mv = mi and mi.Value
        if mv and mv.Parent then
            if not machine or mv.Parent == machine or mv:IsDescendantOf(machine) then return true end
        end
        if machine then
            if hum.SeatPart and hum.SeatPart:IsDescendantOf(machine) then return true end
            if char:GetAttribute("MachineStandingMount") == true or char:GetAttribute("MachineScaleFrozen") == true then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                local pos = nlMachinePos(machine)
                if hrp and pos and (hrp.Position - pos).Magnitude <= 20 then return true end
            end
        end
        return false
    end
    local function nlMountedAnywhere()
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return false end
        local mi = player:FindFirstChild("machineInUse")
        local belt = player:FindFirstChild("treadmillInUse")
        return hum.SeatPart ~= nil or (mi and mi.Value ~= nil) or (belt and belt.Value ~= nil)
            or char:GetAttribute("MachineStandingMount") == true or char:GetAttribute("MachineScaleFrozen") == true
    end
    local function nlPressE()
        pcall(function()
            local vim = game:GetService("VirtualInputManager")
            vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
            task.wait(0.08)
            vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
        end)
    end
    local function nlTeleportToMachine(machine, abort)
        if not machine or not machine:IsDescendantOf(workspace) then return false end
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp or hum.Health <= 0 then return false end
        local pos, seat = nlMachinePos(machine)
        if not pos then return false end
        if nlMountedAnywhere() then
            pcall(function() hum.Jump = true; hum.Sit = false; hum:ChangeState(Enum.HumanoidStateType.Jumping); hum:UnequipTools() end)
            local belt = player:FindFirstChild("treadmillInUse")
            if belt and belt.Value ~= nil then
                pcall(function() hrp.CFrame = hrp.CFrame + Vector3.new(12, 12, 0) end)
            end
            local deadline = os.clock() + 2.5
            while os.clock() < deadline and nlMountedAnywhere() do
                if abort and abort() then return false end
                task.wait(0.08)
            end
            if nlMountedAnywhere() then return false end
        end
        if abort and abort() then return false end
        local c2 = player.Character
        hum = c2 and c2:FindFirstChildOfClass("Humanoid")
        hrp = c2 and c2:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return false end
        pcall(function() hum:UnequipTools() end)
        task.wait(0.15)
        c2 = player.Character
        hum = c2 and c2:FindFirstChildOfClass("Humanoid")
        hrp = c2 and c2:FindFirstChild("HumanoidRootPart")
        if not hum or not hrp then return false end
        hrp.Anchored = false; hum.PlatformStand = false
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3.2, 0))
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        task.wait(0.35)
        for _ = 1, 14 do
            if abort and abort() then return false end
            if nlIsMountedOn(machine) then return true end
            c2 = player.Character
            hum = c2 and c2:FindFirstChildOfClass("Humanoid")
            hrp = c2 and c2:FindFirstChild("HumanoidRootPart")
            if not hum or not hrp or hum.Health <= 0 then return false end
            local p2 = nlMachinePos(machine)
            if p2 and (hrp.Position - (p2 + Vector3.new(0, 3.2, 0))).Magnitude > 12 then
                hrp.CFrame = CFrame.new(p2 + Vector3.new(0, 3.2, 0))
                hrp.AssemblyLinearVelocity = Vector3.zero
                task.wait(0.25)
            end
            nlPressE()
            task.wait(0.35)
        end
        return nlIsMountedOn(machine)
    end
    local NL_REP_INTERVAL = 0.12
    local function nlTrace(...)
        local parts = {}
        for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
        print("[ARASAKA][NL] " .. table.concat(parts, " "))
    end
    local nlLastUserInputAt = nil
    Core:TrackConnection("Farms.NorthernLightsAuto", UserInputService.InputBegan:Connect(function(input)
        local t = input.UserInputType
        if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or t == Enum.UserInputType.Gamepad1 then
            nlLastUserInputAt = os.clock()
        end
    end))
    local function nlRunSession(firstMachine, generation)
        -- O farm continua rodando: a maquina do evento tambem e um peso,
        -- entao os workers de treino/rebirth seguem ativos durante o evento.
        local saved = Core:CaptureTrainingReturn(player)
        if not saved then nlTrace("sem snapshot; sessao cancelada"); return false end
        nlTrace("sessao iniciada (farm segue rodando); snapshot=", saved.Kind, saved.ToolName)
        local function cancelled()
            return not Core:IsAlive() or nlGeneration ~= generation or not nlAutoActive
        end
        local ok, err = pcall(function()
            setNLStatus("Evento Northern Lights ativo! Saindo do peso e indo para a maquina...")
            local machine = firstMachine
            local mounted = false
            for attempt = 1, 6 do
                if cancelled() then break end
                local ms = nlCollectMachines()
                if #ms == 0 then break end
                local m = nlNearestMachine()
                if not m then m = machine end
                if not m then break end
                if nlTeleportToMachine(m, cancelled) then
                    mounted = true
                    machine = m
                    break
                end
                setNLStatus("Tentando montar na maquina do evento (" .. attempt .. "/6)...")
                task.wait(0.5)
            end
            if not mounted then
                nlTrace("nao montou")
                setNLStatus("Nao consegui montar na maquina do evento. Tentando de novo...")
                return
            end
            nlTrace("montado em", machine:GetFullName())
            setNLStatus("Treinando na maquina do Northern Lights. Ficando ate o evento acabar.")
            local nextRep = 0
            while not cancelled() do
                local st = nlGetStatus()
                local active = st and st.ActiveNow == true
                local ms = nlCollectMachines()
                if not active or #ms == 0 or not machine or not machine:IsDescendantOf(workspace) then
                    nlTrace("fim do loop: active=", active, "maquinas=", #ms, "maquinaViva=", tostring(machine ~= nil and machine:IsDescendantOf(workspace)), "cancelado=", cancelled())
                    break
                end
                local c2 = player.Character
                local h2 = c2 and c2:FindFirstChildOfClass("Humanoid")
                if not h2 or h2.Health <= 0 then
                    setNLStatus("Personagem morreu; aguardando respawn...")
                    task.wait(0.5)
                else
                    if not nlIsMountedOn(machine) then
                        nlTeleportToMachine(machine, cancelled)
                    end
                    local now = os.clock()
                    if now >= nextRep then
                        nextRep = now + NL_REP_INTERVAL
                        local ev = Utils.GetMuscleEvent(player)
                        local seat = nlMachineSeat(machine)
                        if ev then
                            pcall(function()
                                if seat and seat.Parent then ev:FireServer("rep", seat) else ev:FireServer("rep") end
                            end)
                        end
                    end
                    task.wait(0.05)
                end
            end
            setNLStatus("Evento Northern Lights terminou. Voltando ao peso/treino anterior...")
        end)
        if not ok then
            nlTrace("erro na sessao:", err)
            warn("[ARASAKA][WORKER:Farms.NorthernLightsAuto] Erro na sessao:", err)
        end
        local function abort()
            return not Core:IsAlive()
        end
        local function stillAtSaved()
            local c = player.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if not r or not h or not saved or not saved.CFrame then return false end
            if (r.Position - saved.CFrame.Position).Magnitude > 15 then return false end
            if saved.Kind == "Ferramenta" then
                local tool = c:FindFirstChildWhichIsA("Tool")
                if not tool or (saved.ToolName and tool.Name ~= saved.ToolName) then return false end
                if saved.Expected and not Core:TrainingGainsRecent({"Strength", "Durability", "Agility"}, 6) then return false end
            elseif saved.Kind == "Máquina" then
                local currentMachine = player:FindFirstChild("machineInUse")
                if not (currentMachine and currentMachine.Value == saved.Seat) then return false end
            elseif saved.Kind == "Esteira" then
                local currentBelt = player:FindFirstChild("treadmillInUse")
                if not (currentBelt and currentBelt.Value == saved.Belt) then return false end
            end
            return true
        end
        local function beginSavedWeightTraining()
            if saved.Kind ~= "Ferramenta" or not saved.TrainingWeight then return false end
            local c = player.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            local backpack = player:FindFirstChild("Backpack")
            local tool = c and c:FindFirstChild(saved.ToolName or "Weight")
                or (backpack and backpack:FindFirstChild(saved.ToolName or "Weight"))
            local event = Utils.GetMuscleEvent(player)
            if not c or not h or h.Health <= 0 or not tool or not tool:IsA("Tool") or not event then return false end
            if tool.Parent ~= c then h:EquipTool(tool) end
            if tool.Parent ~= c then return false end
            if saved.Expected then pcall(function() tool:Activate() end) end
            local root = c:FindFirstChild("HumanoidRootPart")
            local before = {}
            for _, key in ipairs({"Strength", "Durability", "Agility"}) do
                local v = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild(key)
                    or player:FindFirstChild(key)
                if v then before[key] = tonumber(v.Value) end
            end
            local finish = os.clock() + 5
            repeat
                if abort() or not Core:IsAlive() then return false end
                c = player.Character
                h = c and c:FindFirstChildOfClass("Humanoid")
                root = c and c:FindFirstChild("HumanoidRootPart")
                if not c or not h or h.Health <= 0 or not root then return false end
                tool = c:FindFirstChild(saved.ToolName or "Weight")
                if not tool then
                    local bp = player:FindFirstChild("Backpack")
                    tool = bp and bp:FindFirstChild(saved.ToolName or "Weight")
                    if tool then h:EquipTool(tool) end
                end
                if not tool or tool.Parent ~= c then return false end
                if (root.Position - saved.CFrame.Position).Magnitude > 15 then return false end
                pcall(function() event:FireServer("rep") end)
                task.wait(0.12)
            until os.clock() >= finish
            local gains = false
            for _, key in ipairs({"Strength", "Durability", "Agility"}) do
                local v = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild(key)
                    or player:FindFirstChild(key)
                if v and before[key] and tonumber(v.Value) > before[key] then gains = true end
            end
            return gains
        end
        local function ensureSavedTraining()
            if saved.Kind == "Ferramenta" and saved.TrainingWeight then
                return beginSavedWeightTraining()
            end
            return stillAtSaved()
        end
        local restored = false
        for attempt = 1, 6 do
            if abort() then break end
            local rOk, rRes = pcall(function()
                return Core:RestoreTrainingReturn(player, saved, abort)
            end)
            nlTrace("restore tentativa", attempt, "ok=", rOk, "resultado=", rRes)
            if rOk and rRes then
                restored = true
                task.wait(1.2)
                if stillAtSaved() then break end
                nlTrace("jogador saiu do local restaurado; restaurando de novo")
                restored = false
            end
            task.wait(0.8)
        end
        if restored and saved.Kind == "Ferramenta" and saved.TrainingWeight then
            local confirmed = false
            for attempt = 1, 6 do
                if abort() then break end
                local c = player.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                local root = c and c:FindFirstChild("HumanoidRootPart")
                local weight = c and c:FindFirstChild(saved.ToolName or "Weight")
                if not weight then
                    local backpack = player:FindFirstChild("Backpack")
                    weight = backpack and backpack:FindFirstChild(saved.ToolName or "Weight")
                    if weight and h then h:EquipTool(weight) end
                end
                if h and h.Health > 0 and root and weight and weight.Parent == c
                    and (root.Position - saved.CFrame.Position).Magnitude <= 15 then
                    if saved.Expected then pcall(function() weight:Activate() end) end
                    local event = Utils.GetMuscleEvent(player)
                    local before = {}
                    for _, key in ipairs({"Strength", "Durability", "Agility"}) do
                        local ls = player:FindFirstChild("leaderstats")
                        local value = (ls and ls:FindFirstChild(key)) or player:FindFirstChild(key)
                        if value then before[key] = tonumber(value.Value) end
                    end
                    local finish = os.clock() + 3
                    while os.clock() < finish and not abort() do
                        if event then pcall(function() event:FireServer("rep") end) end
                        task.wait(0.12)
                    end
                    for _, key in ipairs({"Strength", "Durability", "Agility"}) do
                        local ls = player:FindFirstChild("leaderstats")
                        local value = (ls and ls:FindFirstChild(key)) or player:FindFirstChild(key)
                        if value and before[key] and tonumber(value.Value) > before[key] then confirmed = true end
                    end
                end
                if confirmed then break end
                task.wait(0.5)
            end
            if not confirmed then
                restored = false
                nlTrace("peso equipado, mas ganho nao confirmou treino")
            else
                nlTrace("treino no peso confirmado por ganho de status")
            end
        end
        if restored then
            pcall(function() Core:VerifyTrainingReturn(player, nil) end)
            nlTrace("restaurado com sucesso")
            setNLStatus("Voltou ao peso/treino anterior. Northern Lights Auto aguardando o proximo evento.")
        else
            nlTrace("restore nao confirmado")
            setNLStatus("Evento terminou; retorno ao treino anterior nao confirmado.")
        end
        if restored and saved.Kind == "Ferramenta" and saved.TrainingWeight then
            local trainingOk = false
            for attempt = 1, 3 do
                if abort() then break end
                local okTrain, resultTrain = pcall(ensureSavedTraining)
                nlTrace("retomar treino no peso", attempt, "ok=", okTrain, "resultado=", resultTrain)
                if okTrain and resultTrain then trainingOk = true; break end
                task.wait(0.5)
            end
            if not trainingOk then
                restored = false
                nlTrace("peso restaurado, mas treino nao confirmou ganho")
                setNLStatus("Voltei ao peso, mas o treino não confirmou ganho; mantendo tentativa de recuperação.")
            end
        end
        return restored
    end
    local function nlStartWorker()
        local generation = nlGeneration
        local started = Core:StartWorker("Farms.NorthernLightsAuto", function(isAlive)
            while isAlive() and nlAutoActive and nlGeneration == generation do
                local st = nlGetStatus()
                if st and st.ActiveNow == true then
                    local ms = nlCollectMachines()
                    if #ms > 0 then
                        nlRunSession(nlNearestMachine(), generation)
                        task.wait(0.5)
                    else
                        setNLStatus("Evento ativo, aguardando a maquina do Northern Lights aparecer...")
                        task.wait(0.5)
                    end
                else
                    local now = st and st.Now or workspace:GetServerTimeNow()
                    if st and st.StartsAt and st.StartsAt < math.huge then
                        local untilStart = math.max(0, st.StartsAt - now)
                        if st.Phase == "Warning" then
                            setNLStatus(string.format("Northern Lights comeca em %ds. Aguardando a maquina...", math.floor(untilStart)))
                        else
                            setNLStatus(string.format("Northern Lights Auto: aguardando evento (em %dm %02ds).", math.floor(untilStart / 60), math.floor(untilStart % 60)))
                        end
                    else
                        setNLStatus("Northern Lights Auto: aguardando evento...")
                    end
                    task.wait(1)
                end
            end
        end)
        if not started then
            setNLStatus("Nao foi possivel iniciar o worker do Northern Lights Auto.")
        end
    end
    btnNatalLightsAuto.Activated:Connect(function()
        playClickSound()
        nlAutoActive = not nlAutoActive
        nlGeneration += 1
        nlTrace("toggle ->", nlAutoActive and "ON" or "OFF", "inputHa=", nlLastUserInputAt and string.format("%.2fs", os.clock() - nlLastUserInputAt) or "nunca")
        updateNatalLightsButton()
        if nlAutoActive then
            setNLStatus("Northern Lights Auto: ON. Procurando o evento...")
            nlStartWorker()
        else
            Core:StopWorker("Farms.NorthernLightsAuto")
            setNLStatus("Northern Lights Auto: OFF.")
        end
    end)
