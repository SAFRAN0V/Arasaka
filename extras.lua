-- extras.lua ? Aba "Visual/Configura??es" do Arasaka Gratis
    local UI.Tabs["Visual"].container = CriarAba("Visual", "VISUAL")
    UI:BuildArasakaStyles(UI.Tabs["Visual"].container)
    local UI.Tabs["Configura??es"].container = CriarAba("Configurações", "CONFIGURAÇÕES")
    local ArasakaOptionSizing = {
        Root = UI.Content,
        Mode = UserInputService.TouchEnabled and 2 or 1,
        Originals = setmetatable({}, {__mode = "k"}),
        Connected = false,
    }
    function ArasakaOptionSizing:Apply(obj)
        if not obj or not obj.Parent or not obj:IsDescendantOf(self.Root) then return end
        if obj:FindFirstAncestor("ArasakaSharedChat")then return end
        if obj:GetAttribute("ArasakaChatTranslationUI") == true or obj:GetAttribute("ArasakaDonationUI") == true or obj:GetAttribute("ArasakaPetSpinUI") == true then return end
        if not (obj:IsA("TextButton") or obj:IsA("TextLabel") or obj:IsA("TextBox")) then return end
        local original = self.Originals[obj]
        if not original then
            original = { textSize = obj.TextSize, size = obj.Size, wrapped = obj.TextWrapped }
            self.Originals[obj] = original
        end
        local mode = self.Mode
        if mode == 1 then
            if obj.TextSize ~= original.textSize then obj.TextSize = original.textSize end
            if obj.Size ~= original.size then obj.Size = original.size end
            if obj.TextWrapped ~= original.wrapped then obj.TextWrapped = original.wrapped end
            return
        end
        local factor = mode == 2 and 1.48 or 1.75
        local minFont = mode == 2 and 16 or 19
        local targetFont = math.max(original.textSize, math.clamp(math.floor(original.textSize * factor + 0.5), minFont, 28))
        local baseHeight = original.size.Y.Offset
        local parent = obj.Parent
        local inVerticalList = parent:IsA("ScrollingFrame")
            and parent:FindFirstChildOfClass("UIListLayout") ~= nil
            and original.size.Y.Scale == 0
            and baseHeight >= 24 and baseHeight <= 66
        if inVerticalList and (obj:IsA("TextButton") or obj:IsA("TextBox")) then
            local minHeight = mode == 2 and 52 or 62
            local height = math.min(98, math.max(minHeight, math.floor(baseHeight * factor + 0.5)))
            obj.Size = UDim2.new(original.size.X.Scale, original.size.X.Offset, 0, height)
            obj.TextWrapped = true
        else
            obj.Size = original.size
            obj.TextWrapped = original.wrapped
            if original.size.Y.Scale == 0 and baseHeight > 0 then
                targetFont = math.min(targetFont, math.max(original.textSize, baseHeight - 4))
            end
        end
        if obj.TextScaled then
            return
        end
        if obj.TextSize ~= targetFont then obj.TextSize = targetFont end
    end
    function ArasakaOptionSizing:SetMode(mode)
        self.Mode = math.clamp(tonumber(mode) or 1, 1, 3)
        for _, obj in ipairs(self.Root:GetDescendants()) do
            self:Apply(obj)
        end
    end
    function ArasakaOptionSizing:Start()
        if self.Connected then return end
        self.Connected = true
        Core:TrackConnection("UI", self.Root.DescendantAdded:Connect(function(obj)
            if obj:IsA("TextButton") or obj:IsA("TextLabel") or obj:IsA("TextBox") then
                task.defer(function()
                    if obj.Parent and ArasakaOptionSizing.Connected then
                        ArasakaOptionSizing:Apply(obj)
                    end
                end)
            end
        end))
        self:SetMode(self.Mode)
    end
