local function createHub(context)
    assert(type(context) == "table", "hub context table required")
    local Core = assert(context.Core, "context.Core required")
    local Utils = assert(context.Utils, "context.Utils required")
    local ArasakaI18n = assert(context.ArasakaI18n, "context.ArasakaI18n required")
    local player = assert(context.player, "context.player required")
    local ReplicatedStorage = assert(context.ReplicatedStorage, "context.ReplicatedStorage required")
    local SoundService = assert(context.SoundService, "context.SoundService required")
    local TweenService = assert(context.TweenService, "context.TweenService required")
    local UserInputService = assert(context.UserInputService, "context.UserInputService required")
    local targetGui = context.targetGui or player:WaitForChild("PlayerGui")
    local uiName = context.uiName or "ArasakaGratisGui"
    local UI = { Name = "UI" }
    function UI:Start()
        Core:AddCleanup("UI", function() ArasakaI18n:Stop() end)
        for _, staleName in ipairs({uiName, "ArasakaGlobalNotices", "ArasakaNotificationGui", "ArasakaChatNotifications"}) do
            local old = targetGui:FindFirstChild(staleName)
            if old and old:IsA("ScreenGui") then old:Destroy() end
        end
        for _, oldSound in ipairs(SoundService:GetChildren()) do
            if oldSound:IsA("Sound") and oldSound.Name == "ArasakaUIClick" then oldSound:Destroy() end
        end
        local clickSound = Instance.new("Sound", SoundService)
        clickSound.Name = "ArasakaUIClick"
        clickSound.SoundId = "rbxassetid://4499400560"
        clickSound.Volume = 1
        Core:AddCleanup("UI", function() if clickSound then clickSound:Destroy(); clickSound = nil end end)
        local function playClickSound()
            if clickSound then pcall(function() clickSound:Play() end) end
        end
        local screenGui = Instance.new("ScreenGui", targetGui)
        screenGui.AutoLocalize = false
        screenGui.Name = uiName
        screenGui.DisplayOrder = 1000
        screenGui.ResetOnSpawn = false
        local frame = Instance.new("Frame", screenGui)
        frame.AnchorPoint = Vector2.new(0.5, 0.5)
        frame.Position = UDim2.new(0.5, 0, 0.5, 0)
        frame.Size = UDim2.new(0, 820, 0, 520)
        frame.BackgroundColor3 = Color3.fromRGB(6, 6, 6)
        frame.BorderSizePixel = 0
        frame.Active = true
        frame.ClipsDescendants = true
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
        local mainStroke = Instance.new("UIStroke", frame)
        mainStroke.Color = Color3.fromRGB(66, 36, 39)
        mainStroke.Thickness = 1
        local titleBar = Instance.new("Frame", frame)
        titleBar.Size = UDim2.new(1, 0, 0, 55)
        titleBar.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
        titleBar.BorderSizePixel = 0
        titleBar.Active = true
        local logo = Instance.new("ImageLabel", titleBar)
        logo.BackgroundTransparency = 1
        logo.Position = UDim2.fromOffset(17, 11)
        logo.Size = UDim2.fromOffset(30, 30)
        logo.Image = "rbxassetid://132397224962668"
        logo.ScaleType = Enum.ScaleType.Fit
        local title = Instance.new("TextLabel", titleBar)
        title.BackgroundTransparency = 1
        title.Position = UDim2.fromOffset(57, 7)
        title.Size = UDim2.new(0, 300, 0, 23)
        title.Text = "ARASAKA"
        title.TextColor3 = Color3.fromRGB(244, 247, 252)
        title.Font = Enum.Font.GothamBlack
        title.TextSize = 18
        title.TextXAlignment = Enum.TextXAlignment.Left
        local subtitle = Instance.new("TextLabel", titleBar)
        subtitle.BackgroundTransparency = 1
        subtitle.Position = UDim2.fromOffset(58, 30)
        subtitle.Size = UDim2.new(0, 360, 0, 16)
        subtitle.Text = "GRÁTIS  /  PAINEL DE CONTROLE"
        subtitle.TextColor3 = Color3.fromRGB(236, 64, 88)
        subtitle.Font = Enum.Font.GothamMedium
        subtitle.TextSize = 13
        subtitle.TextXAlignment = Enum.TextXAlignment.Left
        local online = Instance.new("TextLabel", titleBar)
        online.BackgroundTransparency = 1
        online.Position = UDim2.new(1, -250, 0, 7)
        online.Size = UDim2.new(0, 190, 0, 20)
        online.Text = "● ONLINE"
        online.TextColor3 = Color3.fromRGB(236, 64, 88)
        online.Font = Enum.Font.GothamBold
        online.TextSize = 12
        online.TextXAlignment = Enum.TextXAlignment.Right
        local minimize = Instance.new("TextButton", titleBar)
        minimize.Position = UDim2.new(1, -38, 0.5, -15)
        minimize.Size = UDim2.fromOffset(30, 30)
        minimize.BackgroundColor3 = Color3.fromRGB(21, 21, 21)
        minimize.BorderSizePixel = 0
        minimize.Text = "—"
        minimize.TextColor3 = Color3.fromRGB(236, 64, 88)
        minimize.Font = Enum.Font.GothamBold
        minimize.TextSize = 16
        Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 3)
        local separator = Instance.new("Frame", frame)
        separator.Position = UDim2.fromOffset(16, 55)
        separator.Size = UDim2.new(1, -32, 0, 1)
        separator.BackgroundColor3 = Color3.fromRGB(48, 40, 40)
        separator.BorderSizePixel = 0
        local sidebar = Instance.new("ScrollingFrame", frame)
        sidebar.Position = UDim2.fromOffset(0, 57)
        sidebar.Size = UDim2.new(0, 155, 1, -57)
        sidebar.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
        sidebar.BorderSizePixel = 0
        sidebar.ScrollBarThickness = 4
        sidebar.ScrollBarImageColor3 = Color3.fromRGB(115, 25, 25)
        sidebar.ScrollingDirection = Enum.ScrollingDirection.Y
        sidebar.Active = true
        sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
        Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 10)
        local sideHeader = Instance.new("TextLabel", sidebar)
        sideHeader.Position = UDim2.fromOffset(12, 12)
        sideHeader.Size = UDim2.new(1, -24, 0, 28)
        sideHeader.BackgroundTransparency = 1
        sideHeader.Text = "NAVEGAÇÃO"
        sideHeader.TextColor3 = Color3.fromRGB(190, 190, 190)
        sideHeader.Font = Enum.Font.Code
        sideHeader.TextSize = 12
        sideHeader.TextXAlignment = Enum.TextXAlignment.Left
        local langButton = Instance.new("TextButton", sidebar)
        langButton.Name = "ArasakaLanguageButton"
        langButton.Position = UDim2.new(1, -60, 0, 12)
        langButton.Size = UDim2.fromOffset(56, 25)
        langButton.BackgroundColor3 = Color3.fromRGB(30, 10, 16)
        langButton.BorderSizePixel = 0
        langButton.TextColor3 = Color3.fromRGB(240, 96, 109)
        langButton.Font = Enum.Font.GothamBold
        langButton.TextSize = 11
        langButton.Text = "🌐 " .. string.upper(ArasakaI18n.Language)
        Instance.new("UICorner", langButton).CornerRadius = UDim.new(0, 6)
        langButton.Activated:Connect(function()
            local language = ArasakaI18n:NextLanguage()
            langButton.Text = "🌐 " .. string.upper(language)
            Core:Notify("ARASAKA", language == "pt" and "Português original; tradução desligada." or ("Idioma: " .. string.upper(language)), 2)
        end)
        local sideLine = Instance.new("Frame", sidebar)
        sideLine.Position = UDim2.fromOffset(12, 38)
        sideLine.Size = UDim2.new(1, -24, 0, 1)
        sideLine.BackgroundColor3 = Color3.fromRGB(48, 40, 40)
        sideLine.BorderSizePixel = 0
        local content = Instance.new("Frame", frame)
        content.Position = UDim2.fromOffset(155, 57)
        content.Size = UDim2.new(1, -155, 1, -57)
        content.BackgroundColor3 = Color3.fromRGB(6, 6, 6)
        content.BorderSizePixel = 0
        Instance.new("UICorner", content).CornerRadius = UDim.new(0, 10)
        local icons = {
            ["Início"]="🏠", ["Farm Força"]="💪", ["Farm Rebirth"]="🔄", ["Farm Boss"]="👑",
            ["Encantamentos"]="✨", ["Teleportes"]="📍", ["Pets"]="🐾", ["Natal"]="🎄",
            ["Doar"]="🎁", ["Visual"]="🎨", ["Configurações"]="⚙️", ["Chat"]="💬",
            ["Calculadora"]="🧮", ["Ranking"]="🏆", ["Avisos"]="📢", ["Teste Boss"]="🧪",
            ["Medal"]="🏅", ["Créditos"]="❤️", ["Mastery"]="🏅", ["Status"]="📊", ["Quests"]="📜",
        }
        local tabNames = {"Início", "Farm Força", "Farm Rebirth", "Farm Boss", "Encantamentos", "Teleportes", "Pets", "Natal", "Doar", "Visual", "Configurações", "Chat", "Calculadora", "Ranking", "Avisos", "Teste Boss", "Medal", "Créditos", "Mastery", "Status", "Quests"}
        local tabs, containers = {}, {}
        for index, name in ipairs(tabNames) do
            local button = Instance.new("TextButton", sidebar)
            button.Name = "Tab_" .. name
            button.Position = UDim2.new(0, 11, 0, 48 + (index - 1) * 40)
            button.Size = UDim2.fromOffset(133, 34)
            button.BackgroundColor3 = Color3.fromRGB(17, 17, 17)
            button.BorderSizePixel = 0
            button.Text = ""
            button.AutoButtonColor = false
            Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)
            local icon = Instance.new("TextLabel", button)
            icon.Name = "ArasakaTabIcon"
            icon.BackgroundTransparency = 1
            icon.Position = UDim2.fromOffset(7, 0)
            icon.Size = UDim2.new(0, 24, 1, 0)
            icon.Font = Enum.Font.SourceSans
            icon.Text = icons[name] or "✦"
            icon.TextSize = 20
            icon.TextColor3 = Color3.fromRGB(236, 64, 88)
            icon.ZIndex = button.ZIndex + 1
            local label = Instance.new("TextLabel", button)
            label.Name = "ArasakaTabTitle"
            label.BackgroundTransparency = 1
            label.Position = UDim2.fromOffset(34, 0)
            label.Size = UDim2.new(1, -37, 1, 0)
            label.Text = string.upper(name)
            label.TextColor3 = Color3.fromRGB(212, 212, 212)
            label.Font = Enum.Font.GothamBold
            label.TextSize = #label.Text >= 12 and 11 or 12
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.TextWrapped = true
            label.ZIndex = button.ZIndex + 1
            local activeLine = Instance.new("Frame", button)
            activeLine.Name = "ActiveLine"
            activeLine.Position = UDim2.new(0, 0, 0.175, 0)
            activeLine.Size = UDim2.new(0, 2, 0.65, 0)
            activeLine.BackgroundColor3 = Color3.fromRGB(236, 64, 88)
            activeLine.BorderSizePixel = 0
            activeLine.Visible = false
            local container = Instance.new("Frame", content)
            container.Name = "TabContent_" .. name
            container.Size = UDim2.fromScale(1, 1)
            container.BackgroundTransparency = 1
            container.Visible = false
            containers[name] = container
            tabs[name] = {button = button, container = container, title = label, line = activeLine}
            button.MouseEnter:Connect(function()
                if not container.Visible then button.BackgroundColor3 = Color3.fromRGB(29, 19, 21) end
            end)
            button.MouseLeave:Connect(function()
                if not container.Visible then button.BackgroundColor3 = Color3.fromRGB(17, 17, 17) end
            end)
            button.Activated:Connect(function()
                if clickSound then pcall(function() clickSound:Play() end) end
                for _, tab in pairs(tabs) do
                    tab.container.Visible = false
                    tab.button.BackgroundColor3 = Color3.fromRGB(17, 17, 17)
                    tab.title.TextColor3 = Color3.fromRGB(212, 212, 212)
                    tab.line.Visible = false
                end
                container.Visible = true
                button.BackgroundColor3 = Color3.fromRGB(45, 15, 18)
                label.TextColor3 = Color3.fromRGB(245, 245, 245)
                activeLine.Visible = true
            end)
        end
        minimize.Activated:Connect(function()
            frame.Visible = not frame.Visible
        end)
        tabs["Início"].container.Visible = true
        tabs["Início"].button.BackgroundColor3 = Color3.fromRGB(45, 15, 18)
        tabs["Início"].title.TextColor3 = Color3.fromRGB(245, 245, 245)
        tabs["Início"].line.Visible = true
        self.ScreenGui = screenGui
        self.Tabs = tabs
        self.Containers = containers
        return {screenGui = screenGui, frame = frame, sidebar = sidebar, content = content, tabs = tabs, containers = containers}
    end
    function UI:Stop()
        if self.ScreenGui then self.ScreenGui:Destroy(); self.ScreenGui = nil end
        self.Tabs, self.Containers = nil, nil
    end
    return UI
end

return createHub
