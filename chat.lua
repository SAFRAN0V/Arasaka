-- chat.lua ? Aba "Chat" do Arasaka Gratis
function Chat:Build(UI.Tabs["Chat"].container, playClickSound)
    local Http = game:GetService("HttpService")
    local player = game:GetService("Players").LocalPlayer
    local endpoint = "wss://chatprivado-cwu3.onrender.com/chat"
    local edition = "Grátis"
    local alive, connected, socket, connecting = true, false, nil, false
    local epoch, retryAt, backoff, lastSend = 0, 0, 2, -math.huge
    local openTask,lastWireAt,lastPingAt=nil,0,0
    local diagnostic={attempts=0,retries=0,last="Nenhum erro registrado"}
    local allConnections, socketConnections, messages, seen, seenOrder = {}, {}, {}, {}, {}
    local Invite=(function()
local I={Prefix="ARASAKA // CONVITE DE SERVIDOR\n"}
local function validJob(job)
    return type(job)=="string"and #job==36
        and job:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$")~=nil
end
local function validPlace(place)
    return type(place)=="number"and place==place and place>0 and place<=9007199254740991 and place%1==0
end
function I.Encode(place,job)
    if not validPlace(place)or not validJob(job)then return nil end
    return I.Prefix.."https://www.roblox.com/games/start?placeId="..string.format("%.0f",place).."&gameInstanceId="..job
end
function I.Decode(text)
    if type(text)~="string"or #text>512 or text:sub(1,#I.Prefix)~=I.Prefix then return nil end
    local place,job=text:sub(#I.Prefix+1):match("^https://www%.roblox%.com/games/start%?placeId=(%d+)&gameInstanceId=([%x%-]+)$")
    place=tonumber(place)
    if not validPlace(place)or not validJob(job)then return nil end
    return{placeId=place,jobId=job}
end
function I.CanJoin(invite,place,job)
    if type(invite)~="table"or not validPlace(invite.placeId)or not validJob(invite.jobId)then return false,"Convite inválido."end
    if invite.placeId~=place then return false,"Este convite é de outro jogo/local."end
    if invite.jobId==job then return false,"Você já está nesse servidor."end
    return true
end
return I

    end)()
    local HISTORY_LIMIT = 75
    local cacheEnv = (getgenv and getgenv()) or _G
    cacheEnv.ArasakaChatHistoryV1 = cacheEnv.ArasakaChatHistoryV1 or {}
    local cacheKey = endpoint .. ":" .. tostring(player.UserId)
    local cacheFile = "Arasaka_Chat_Historico_" .. tostring(player.UserId) .. ".json"
    local history, historyById = {}, {}
    local function remember(data)
        if type(data) ~= "table" or type(data.id) ~= "string" or #data.id > 160
            or type(data.text) ~= "string" or #data.text > 3200 or historyById[data.id] then return false end
        local stamp = tonumber(data.at) or 0
        if stamp ~= stamp or math.abs(stamp) == math.huge then stamp = 0 end
        local entry = {id=data.id, text=data.text, at=stamp,
            userId=tostring(data.userId or ""):sub(1,32), name=tostring(data.name or "Jogador"):sub(1,64),
            displayName=tostring(data.displayName or data.name or "Jogador"):sub(1,200),
            edition=tostring(data.edition or "Grátis"):sub(1,32)}
        historyById[entry.id] = entry
        local index = #history + 1
        while index > 1 and history[index-1].at > stamp do index -= 1 end
        table.insert(history, index, entry)
        while #history > HISTORY_LIMIT do historyById[table.remove(history,1).id] = nil end
        return historyById[entry.id] ~= nil
    end
    local function restore(entries)
        if type(entries) ~= "table" then return end
        for _, entry in ipairs(entries) do remember(entry) end
    end
    pcall(function()
        if type(isfile)=="function" and type(readfile)=="function" and isfile(cacheFile) then
            local raw=readfile(cacheFile)
            if #raw <= 400000 then
                local saved=Http:JSONDecode(raw)
                if type(saved)=="table" and saved.endpoint==endpoint then restore(saved.messages) end
            end
        end
    end)
    restore(cacheEnv.ArasakaChatHistoryV1[cacheKey])
    cacheEnv.ArasakaChatHistoryV1[cacheKey] = history
    local function flushHistory()
        if type(writefile)=="function" then
            pcall(function() writefile(cacheFile,Http:JSONEncode({endpoint=endpoint,messages=history})) end)
        end
    end
    local savePending = false
    local function saveHistory()
        if savePending then return end
        savePending=true
        task.delay(0.4,function()
            savePending=false
            if alive then flushHistory() end
        end)
    end

    local function make(class, props, parent)
        local obj = Instance.new(class)
        for k,v in pairs(props) do obj[k]=v end
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            obj.Font, obj.TextSize, obj.RichText = Enum.Font.GothamBold, 15, false
        end
        if props.Name=="ChatSender" or props.Name=="ChatMessageBody" then obj:SetAttribute("ArasakaNoTranslate",true) end
        obj.Parent=parent
        return obj
    end
    local holder=make("Frame",{Name="ArasakaSharedChat",Size=UDim2.new(1,-20,1,-20),Position=UDim2.fromOffset(10,10),BackgroundTransparency=1},UI.Tabs["Chat"].container)
    local function label(text,pos,size,color)
        return make("TextLabel",{Text=text,Position=pos,Size=size,BackgroundTransparency=1,
            TextColor3=color or Color3.fromRGB(245,245,245),TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true},holder)
    end
    label("ARASAKA // CHAT GLOBAL",UDim2.fromOffset(4,0),UDim2.new(1,-8,0,28))
    local status=label("Conectando...",UDim2.fromOffset(4,29),UDim2.new(1,-8,0,38),Color3.fromRGB(180,180,180))
    local list=make("ScrollingFrame",{Name="ChatMessages",Position=UDim2.fromOffset(0,70),Size=UDim2.new(1,0,1,-128),
        BackgroundColor3=Color3.fromRGB(10,10,10),BorderSizePixel=0,ScrollBarThickness=4,
        CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarImageColor3=Color3.fromRGB(180,30,30)},holder)
    make("UICorner",{CornerRadius=UDim.new(0,10)},list)
    list.Active=true;list.ScrollingEnabled=true;list.ScrollingDirection=Enum.ScrollingDirection.Y
    make("UIListLayout",{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder},list)
    list.ClipsDescendants=true
    local previousChatBottom=0
    table.insert(allConnections,list:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function()
        local follow=list.CanvasPosition.Y>=previousChatBottom-32
        previousChatBottom=math.max(0,list.AbsoluteCanvasSize.Y-list.AbsoluteWindowSize.Y)
        if follow then
            task.defer(function()
                if alive and list.Parent then
                    list.CanvasPosition=Vector2.new(0,math.max(0,list.AbsoluteCanvasSize.Y-list.AbsoluteWindowSize.Y))
                end
            end)
        end
    end))

    make("UIPadding",{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)},list)
    local input=make("TextBox",{Name="ChatInput",Position=UDim2.new(0,0,1,-47),Size=UDim2.new(1,-152,0,43),
        Text="",PlaceholderText="Escreva sua mensagem...",ClearTextOnFocus=false,MultiLine=false,
        BackgroundColor3=Color3.fromRGB(20,20,20),TextColor3=Color3.fromRGB(245,245,245),BorderSizePixel=0},holder)
    local send=make("TextButton",{Name="ChatSend",Position=UDim2.new(1,-96,1,-47),Size=UDim2.fromOffset(96,43),
        Text="ENVIAR",BackgroundColor3=Color3.fromRGB(180,30,30),TextColor3=Color3.fromRGB(245,245,245),BorderSizePixel=0},holder)
    make("UICorner",{CornerRadius=UDim.new(0,5)},input);make("UICorner",{CornerRadius=UDim.new(0,5)},send)
    local function connect(signal,fn,bucket)
        local c=signal:Connect(fn);table.insert(bucket or allConnections,c);return c
    end
    local function setStatus(text)
        if alive and status.Parent then status.Text=text end
    end
    local inviteModal
    local joinBusy=false
    local joinAttempt=0
    local function closeInviteModal()
        local old=inviteModal;inviteModal=nil
        if old then old:Destroy()end
    end
    local function confirmInviteAction(question,confirmText,confirmed)
        if not alive then return end
        closeInviteModal()
        local screen=holder:FindFirstAncestorOfClass("ScreenGui")
        if not screen then setStatus("Não foi possível abrir a confirmação.");return end
        local modal=make("ScreenGui",{Name="ArasakaChatInviteConfirm",ResetOnSpawn=false,DisplayOrder=screen.DisplayOrder+100,IgnoreGuiInset=false},screen.Parent)
        inviteModal=modal
        local shade=make("TextButton",{Name="InviteShade",Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=.35,Text="",AutoButtonColor=false},modal)
        local panel=make("Frame",{Name="InviteConfirmPanel",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.new(1,-24,0,238),BackgroundColor3=Color3.fromRGB(17,17,22),BorderSizePixel=0,Active=true},modal)
        make("UISizeConstraint",{MaxSize=Vector2.new(430,238)},panel)
        make("UICorner",{CornerRadius=UDim.new(0,12)},panel)
        make("TextLabel",{Position=UDim2.fromOffset(18,14),Size=UDim2.new(1,-36,0,30),BackgroundTransparency=1,Text="ARASAKA // CONFIRMAÇÃO",TextColor3=Color3.fromRGB(235,65,80),TextXAlignment=Enum.TextXAlignment.Left},panel)
        make("TextLabel",{Name="InviteQuestion",Position=UDim2.fromOffset(18,54),Size=UDim2.new(1,-36,0,108),BackgroundTransparency=1,Text=question,TextColor3=Color3.fromRGB(235,235,240),TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top},panel)
        local cancel=make("TextButton",{Name="InviteCancel",Position=UDim2.new(0,18,1,-62),Size=UDim2.new(.5,-24,0,44),Text="CANCELAR",BackgroundColor3=Color3.fromRGB(43,35,41),TextColor3=Color3.new(1,1,1),BorderSizePixel=0},panel)
        local yes=make("TextButton",{Name="InviteConfirm",Position=UDim2.new(.5,6,1,-62),Size=UDim2.new(.5,-24,0,44),Text="SIM (3)",Active=false,AutoButtonColor=false,BackgroundColor3=Color3.fromRGB(88,32,42),TextColor3=Color3.fromRGB(190,180,185),BorderSizePixel=0},panel)
        yes.TextSize=14;yes.TextWrapped=true
        make("UICorner",{CornerRadius=UDim.new(0,8)},cancel);make("UICorner",{CornerRadius=UDim.new(0,8)},yes)
        local localConnections={};local used=false;local readyAt=os.clock()+3
        local function bind(signal,fn)table.insert(localConnections,signal:Connect(fn))end
        local function close()
            if inviteModal==modal then inviteModal=nil end
            modal:Destroy()
        end
        bind(modal.Destroying,function()for _,c in ipairs(localConnections)do c:Disconnect()end end)
        bind(cancel.Activated,close);bind(shade.Activated,close)
        bind(yes.Activated,function()
            if used or not alive or inviteModal~=modal or os.clock()<readyAt then return end
            used=true;close()
            task.spawn(function()
                if not alive then return end
                local ok,err=pcall(confirmed)
                if not ok and alive then setStatus("Ação não concluída: "..tostring(err))end
            end)
        end)
        task.spawn(function()
            while alive and inviteModal==modal and modal.Parent and os.clock()<readyAt do
                yes.Text="SIM ("..math.ceil(readyAt-os.clock())..")";task.wait(.05)
            end
            if alive and inviteModal==modal and modal.Parent then
                yes.Text=confirmText;yes.Active=true;yes.AutoButtonColor=true
                yes.BackgroundColor3=Color3.fromRGB(180,30,45);yes.TextColor3=Color3.new(1,1,1)
            end
        end)
    end
    local function joinChatInvite(invite)
        local allowed,reason=Invite.CanJoin(invite,game.PlaceId,game.JobId)
        if not allowed then setStatus(reason);return end
        if joinBusy then setStatus("Uma entrada em servidor já está em andamento.");return end
        confirmInviteAction("Você está prestes a entrar em outro servidor e sair do servidor atual. Tem certeza?","SIM, ENTRAR",function()
            local can,why=Invite.CanJoin(invite,game.PlaceId,game.JobId)
            if not can then setStatus(why);return end
            if joinBusy then return end
            joinBusy=true;joinAttempt+=1;local attempt=joinAttempt;setStatus("Entrando no servidor convidado...")
            local ok,err=pcall(function()game:GetService("TeleportService"):TeleportToPlaceInstance(invite.placeId,invite.jobId,player)end)
            if not ok then joinBusy=false;setStatus("Não foi possível entrar: "..tostring(err));return end
            task.delay(20,function()if alive and joinBusy and joinAttempt==attempt then joinBusy=false;setStatus("Entrada não confirmada. O servidor pode estar cheio, fechado ou sem acesso.")end end)
        end)
    end
    connect(game:GetService("TeleportService").TeleportInitFailed,function(who,result,message)
        if alive and joinBusy and who==player then joinBusy=false;setStatus("Não foi possível entrar no servidor: "..tostring(message or result))end
    end)
    local share=make("TextButton",{Name="ChatShareServer",Position=UDim2.new(1,-146,1,-47),Size=UDim2.fromOffset(44,43),Text="↗",BackgroundColor3=Color3.fromRGB(96,25,38),TextColor3=Color3.fromRGB(250,230,235),BorderSizePixel=0},holder)
    share.TextSize=24
    -- Bounded multiline composer: the text scrolls inside its own clipped area.
    do
        local composer=make("ScrollingFrame",{Name="ChatComposerScroll",BackgroundColor3=Color3.fromRGB(20,20,20),BorderSizePixel=0,
            ClipsDescendants=true,ScrollBarThickness=3,ScrollBarImageColor3=Color3.fromRGB(180,30,45),
            ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=UDim2.new(),Active=true},holder)
        make("UICorner",{CornerRadius=UDim.new(0,6)},composer)
        input.Parent=composer;input.BackgroundTransparency=1;input.MultiLine=true;input.TextWrapped=true
        input.TextXAlignment=Enum.TextXAlignment.Left;input.TextYAlignment=Enum.TextYAlignment.Top
        input.TextSize=15;input.ClipsDescendants=true
        input:SetAttribute("ArasakaNoTranslate",true)
        local pad=make("UIPadding",{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10),PaddingTop=UDim.new(0,11),PaddingBottom=UDim.new(0,10)},input)
        local measure=game:GetService("TextService")
        local updating=false
        local function layoutComposer(followCaret)
            if updating or not alive or not composer.Parent then return end
            updating=true
            local narrow=holder.AbsoluteSize.X<430
            local sendWidth=narrow and 70 or 96
            local reserved=sendWidth+56
            local width=math.max(50,holder.AbsoluteSize.X-reserved-24)
            local text=input.Text~=""and input.Text or input.PlaceholderText
            local bounds=measure:GetTextSize(text.." ",input.TextSize,input.Font,Vector2.new(width,100000))
            local height=math.max(43,bounds.Y+24)
            local maxHeight=math.clamp(math.floor(holder.AbsoluteSize.Y*.32),64,142)
            local visible=math.min(height,maxHeight)
            composer.Size=UDim2.new(1,-reserved,0,visible)
            composer.Position=UDim2.new(0,0,1,-visible-4)
            composer.CanvasSize=UDim2.fromOffset(0,height)
            input.Position=UDim2.new();input.Size=UDim2.new(1,-4,0,height)
            send.Size=UDim2.fromOffset(sendWidth,43);send.Position=UDim2.new(1,-sendWidth,1,-47)
            share.Position=UDim2.new(1,-sendWidth-50,1,-47)
            list.Size=UDim2.new(1,0,1,-(70+visible+12))
            local mentions=holder:FindFirstChild("ChatMentions")
            if mentions then mentions.Position=UDim2.new(0,0,1,-visible-12)end
            if followCaret and input.CursorPosition>0 then
                local prefix=input.Text:sub(1,input.CursorPosition-1)
                local caretY=measure:GetTextSize(prefix.." ",input.TextSize,input.Font,Vector2.new(width,100000)).Y+11
                local y=composer.CanvasPosition.Y
                if caretY>y+visible-8 then y=caretY-visible+8 elseif caretY-20<y then y=caretY-20 end
                composer.CanvasPosition=Vector2.new(0,math.clamp(y,0,math.max(0,height-visible)))
            end
            updating=false
        end
        connect(input:GetPropertyChangedSignal("Text"),function()layoutComposer(true)end)
        connect(input:GetPropertyChangedSignal("CursorPosition"),function()layoutComposer(true)end)
        connect(holder:GetPropertyChangedSignal("AbsoluteSize"),function()layoutComposer(false)end)
        task.defer(layoutComposer)
    end

    make("UICorner",{CornerRadius=UDim.new(0,5)},share)
    connect(share.Activated,function()
        if not connected or not socket then setStatus("Aguarde a conexão antes de compartilhar.");return end
        local place,job=game.PlaceId,game.JobId
        local payload=Invite.Encode(place,job)
        if not payload then setStatus("Este servidor não tem uma identificação válida para compartilhar.");return end
        confirmInviteAction("Você está prestes a compartilhar o link do seu servidor atual com todos no chat. Tem certeza?","SIM, COMPARTILHAR",function()
            if not connected or not socket then setStatus("Conexão perdida; tente compartilhar novamente.");return end
            if game.PlaceId~=place or game.JobId~=job then setStatus("O servidor mudou. Confirme um novo convite.");return end
            if os.clock()-lastSend<.5 then setStatus("Aguarde um instante para compartilhar.");return end
            lastSend=os.clock()
            local ok=pcall(function()socket:Send(Http:JSONEncode({type="MESSAGE",text=payload}))end)
            if ok then setStatus("Convite enviado ao chat.");playClickSound()else setStatus("Não foi possível enviar o convite. Verifique a conexão.")end
        end)
    end)

    local function chatEdition(data)
        local edition=tostring(data.edition or "Grátis"):lower()
        return edition=="premium"and "Premium"or "Grátis"
    end
    local function senderSuffix(data)
        if tonumber(data.userId)==ArasakaDev.OwnerId then return "" end
        local account=ArasakaDev.IsOwner and(" (@"..tostring(data.name or "?")..")")or""
        return account.." // "..chatEdition(data)
    end
    local function senderTitle(data)
        local name=tonumber(data.userId)==ArasakaDev.OwnerId and"Presas"or tostring(data.displayName or data.name or "Jogador")
        return ArasakaDev.Title(name,data.userId,senderSuffix(data))
    end
    local function brasiliaTime(stamp)
        local value=tonumber(stamp)
        if not value or value<=0 then return "--:--" end
        if value>100000000000 then value=value/1000 end
        return os.date("!%H:%M",math.floor(value)-10800)
    end
    -- Independent overlay: remains visible while the hub is minimized.
    local toastGui=make("ScreenGui",{AutoLocalize=false,Name="ArasakaChatNotifications",ResetOnSpawn=false,DisplayOrder=900,IgnoreGuiInset=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},UI.Tabs["Chat"].container:FindFirstAncestorOfClass("ScreenGui").Parent)
    local Tween=game:GetService("TweenService")
    local queue,showing={},false
    local function readingChat()
        local node=UI.Tabs["Chat"].container
        while node do
            if node:IsA("GuiObject") and not node.Visible then return false end
            if node:IsA("ScreenGui") then return node.Enabled end
            node=node.Parent
        end
        return false
    end
    local function notifyMessage(data)
        if tostring(data.userId)==tostring(player.UserId) or readingChat() then return end
        if #queue>=5 then table.remove(queue,1) end
        table.insert(queue,{userId=data.userId,displayName=data.displayName,username=data.name,suffix=senderSuffix(data),name=senderTitle(data),text=data.text,time=brasiliaTime(data.at)})
        if showing then return end
        showing=true
        task.spawn(function()
            while alive and #queue>0 do
                local item=table.remove(queue,1)
                if not readingChat() then
                    local bubble=make("TextButton",{Name="ChatNotification",AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,-130),Size=UDim2.new(1,-24,0,82),Text="",AutoButtonColor=false,BackgroundColor3=Color3.fromRGB(24,30,32),BackgroundTransparency=.04,BorderSizePixel=0,ClipsDescendants=true},toastGui)
                    make("UISizeConstraint",{MaxSize=Vector2.new(420,82)},bubble)
                    make("UICorner",{CornerRadius=UDim.new(0,16)},bubble)
                    make("UIStroke",{Color=Color3.fromRGB(68,80,78),Transparency=.35,Thickness=1,LineJoinMode=Enum.LineJoinMode.Round},bubble)
                    make("ImageLabel",{Name="ArasakaLogo",Image="rbxassetid://132397224962668",BackgroundTransparency=1,Position=UDim2.fromOffset(14,23),Size=UDim2.fromOffset(36,36),ScaleType=Enum.ScaleType.Fit},bubble)
                    local name=make("TextLabel",{Name="ChatSender",RichText=true,Text=item.name,Position=UDim2.fromOffset(64,10),Size=UDim2.new(1,-125,0,24),BackgroundTransparency=1,TextColor3=Color3.fromRGB(246,248,247),TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd},bubble)
                    ArasakaDev.Decorate(name,item.userId,item.displayName or item.username,item.username,item.suffix)
                    local body=make("TextLabel",{Name="ChatMessageBody",Text=item.text,Position=UDim2.fromOffset(64,36),Size=UDim2.new(1,-80,0,34),BackgroundTransparency=1,TextColor3=Color3.fromRGB(198,210,205),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,TextTruncate=Enum.TextTruncate.AtEnd},bubble)
                    name.TextSize=16;body.TextSize=14;body.Font=Enum.Font.Gotham
                    local time=make("TextLabel",{Name="ChatTimestamp",Text=item.time,Position=UDim2.new(1,-59,0,13),Size=UDim2.fromOffset(45,18),BackgroundTransparency=1,TextColor3=Color3.fromRGB(155,169,163),TextXAlignment=Enum.TextXAlignment.Right},bubble)
                    time.TextSize=11;time.Font=Enum.Font.Gotham

                    local dismissed=false
                    local click=bubble.Activated:Connect(function()dismissed=true end)
                    Tween:Create(bubble,TweenInfo.new(.38,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=UDim2.new(.5,0,0,12)}):Play()
                    local deadline=os.clock()+5
                    repeat task.wait(.1) until not alive or dismissed or readingChat() or os.clock()>=deadline
                    if alive then
                        Tween:Create(bubble,TweenInfo.new(.28,Enum.EasingStyle.Quart,Enum.EasingDirection.In),{Position=UDim2.new(.5,0,0,-130)}):Play()
                        task.wait(.3)
                    end
                    click:Disconnect();bubble:Destroy()
                end
            end
            showing=false
        end)
    end
    Core:AddCleanup("Chat",function()queue={};toastGui:Destroy()end)

    local sequence=0
    local cardsById = {}
    local Translation=(function()
        local T={Cache={},Order={},Busy=false,LastAt=-math.huge}
        local strings={
            en={"Translate","Show original","Translating…","Translation unavailable. Tap to retry.","Translated","Wait for the previous translation."},
            pt={"Traduzir","Ver original","Traduzindo…","Tradução indisponível. Toque para tentar novamente.","Traduzido","Aguarde a tradução anterior."},
            es={"Traducir","Ver original","Traduciendo…","Traducción no disponible. Toca para reintentar.","Traducido","Espera la traducción anterior."},
            fr={"Traduire","Voir l’original","Traduction…","Traduction indisponible. Réessayer.","Traduit","Attendez la traduction précédente."},
            de={"Übersetzen","Original anzeigen","Übersetzung…","Übersetzung nicht verfügbar. Erneut versuchen.","Übersetzt","Vorherige Übersetzung abwarten."},
            ru={"Перевести","Показать оригинал","Перевод…","Перевод недоступен. Повторите попытку.","Переведено","Дождитесь предыдущего перевода."},
            ja={"翻訳","原文を表示","翻訳中…","翻訳できません。再試行してください。","翻訳済み","前の翻訳をお待ちください。"},
            zh={"翻译","显示原文","翻译中…","暂时无法翻译，请重试。","已翻译","请等待上一次翻译完成。"},
            ko={"번역","원문 보기","번역 중…","번역할 수 없습니다. 다시 시도하세요.","번역됨","이전 번역이 끝날 때까지 기다려 주세요."},
        }
        function T.Locale()
            local locale
            pcall(function()locale=game:GetService("LocalizationService").RobloxLocaleId end)
            if type(locale)~="string"or locale==""then pcall(function()locale=player.LocaleId end)end
            locale=tostring(locale or"en-us"):lower():gsub("_","-")
            if locale:sub(1,2)=="zh"then
                if locale:find("tw",1,true)or locale:find("hant",1,true)or locale:find("hk",1,true)then return"zh-TW"end
                return"zh-CN"
            end
            local language=locale:match("^([a-z][a-z])")or"en"
            if language=="fi"and locale:sub(1,3)=="fil"then return"tl"end
            return language
        end
        function T.Decode(raw)
            if type(raw)~="string"or #raw>200000 then return nil end
            local ok,data=pcall(Http.JSONDecode,Http,raw)
            if not ok or type(data)~="table"or type(data[1])~="table"then return nil end
            local pieces={}
            for _,segment in ipairs(data[1])do
                if type(segment)=="table"and type(segment[1])=="string"then table.insert(pieces,segment[1])end
            end
            local result=table.concat(pieces)
            if result==""or #result>20000 then return nil end
            return result
        end
        function T.Fetch(text,target)
            T.Backoff=T.Backoff or {}
            local fn=request or http_request or(syn and syn.request)
            local function get(url,provider)
                if (T.Backoff[provider]or 0)>os.clock()then return nil,"rateLimited"end
                local ok,response=pcall(function()
                    if type(fn)=="function"then return fn({Url=url,Method="GET",Timeout=15})end
                    return {StatusCode=200,Body=game:HttpGet(url)}
                end)
                if not ok or type(response)~="table"then return nil,"unavailable"end
                local status=tonumber(response.StatusCode)
                if status==429 then T.Backoff[provider]=os.clock()+60;return nil,"rateLimited"end
                if status~=200 then return nil,"unavailable"end
                return response.Body
            end
            local raw,reason=get("https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&dt=t&tl="..Http:UrlEncode(target).."&q="..Http:UrlEncode(text),"Google")
            local value=raw and T.Decode(raw)
            if value then return value,nil,"Google"end
            -- Independent backup, with its own limits; no retries against a blocked provider.
            local chunks,chunk={},""
            for _,codepoint in utf8.codes(text)do
                local char=utf8.char(codepoint)
                if #chunk+#char>450 then table.insert(chunks,chunk);chunk=""end
                chunk..=char
            end
            if chunk~=""then table.insert(chunks,chunk)end
            local translated={}
            for _,part in ipairs(chunks)do
                local body,problem=get("https://api.mymemory.translated.net/get?q="..Http:UrlEncode(part).."&langpair="..Http:UrlEncode("autodetect|"..target),"MyMemory")
                if not body then return nil,problem or reason end
                local ok,data=pcall(Http.JSONDecode,Http,body)
                if not ok or type(data)~="table"then return nil,"unavailable"end
                if data.quotaFinished or tonumber(data.responseStatus)==429 then
                    T.Backoff.MyMemory=os.clock()+60;return nil,"rateLimited"
                end
                local result=data.responseData and data.responseData.translatedText
                if tonumber(data.responseStatus)~=200 or type(result)~="string"or result==""then return nil,"unavailable"end
                result=result:gsub("&#(%d+);",function(n)local cp=tonumber(n);if cp and cp<=1114111 and not(cp>=55296 and cp<=57343)then return utf8.char(cp)end;return "&#"..n..";"end)
                for entity,char in pairs({["&quot;"]='"',["&#39;"]="'",["&lt;"]="<",["&gt;"]=">",["&amp;"]="&"})do result=result:gsub(entity,function()return char end)end
                table.insert(translated,result)
            end
            return table.concat(translated," "),nil,"MyMemory"
        end
        function T.Remember(key,value)
            if not T.Cache[key]then table.insert(T.Order,key)end
            T.Cache[key]=value
            while #T.Order>150 do local old=table.remove(T.Order,1);T.Cache[old]=nil end
        end
        function T.Attach(header,body,content,data)
            local original=data.text
            local target=T.Locale()
            local ui=strings[target:match("^([a-z]+)")]or strings.en
            local shown=false
            local translated=nil
            local busy=false
            local provider="Google"
            local key=target..":"..tostring(data.id)..":"..original
            local button=make("TextButton",{Name="ChatTranslate",Text="文A",Position=UDim2.new(1,-34,0,0),Size=UDim2.fromOffset(32,28),BackgroundColor3=Color3.fromRGB(35,35,43),BorderSizePixel=0,TextColor3=Color3.fromRGB(210,215,225),AutoButtonColor=true},header)
            button.Font=Enum.Font.SourceSansBold;button.TextSize=17
            button:SetAttribute("ArasakaNoTranslate",true);button:SetAttribute("TranslationTarget",target)
            button:SetAttribute("ArasakaChatTranslationUI",true)
            button:SetAttribute("ActionLabel",ui[1]);button:SetAttribute("TranslationProvider","Google")
            make("UICorner",{CornerRadius=UDim.new(0,6)},button)
            local note=make("TextLabel",{Name="ChatTranslationNote",Text="",LayoutOrder=3,Visible=false,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,TextColor3=Color3.fromRGB(150,160,170),TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left},content)
            note.Font=Enum.Font.Gotham;note.TextSize=11;note:SetAttribute("ArasakaNoTranslate",true)
            local function info(text)if note.Parent then note.Text=text;note.Visible=text~=""end end
            local function apply()
                if not alive or not body.Parent or not button.Parent then return end
                body.RichText=false
                body.Text=shown and translated or original
                button.Text=shown and"↶"or"文A"
                button.TextColor3=shown and Color3.fromRGB(105,210,170)or Color3.fromRGB(210,215,225)
                button:SetAttribute("ActionLabel",shown and ui[2]or ui[1])
                info(shown and(ui[5].." · "..target.." · "..provider.." · "..ui[2])or"")
            end
            local function toggle()
                if busy or not alive then return end
                if shown then shown=false;apply();return end
                target=T.Locale();ui=strings[target:match("^([a-z]+)")]or strings.en
                key=target..":"..tostring(data.id)..":"..original
                button:SetAttribute("TranslationTarget",target)
                translated=T.Cache[key]
                if translated then shown=true;apply();return end
                if T.Busy or os.clock()-T.LastAt<1 then info(ui[6]);return end
                busy=true;T.Busy=true;T.LastAt=os.clock()
                button.Text="…";info(ui[3])
                -- A slow request keeps its lock: another click never duplicates it.
                task.delay(16,function()if busy and alive and button.Parent then info(ui[3].." · Google")end end)
                task.spawn(function()
                    local ok,value,reason,usedProvider=pcall(T.Fetch,original,target)
                    T.Busy=false;busy=false
                    if not alive or not button.Parent or not body.Parent then return end
                    if ok and type(value)=="string"and value~=""then
                        provider=usedProvider or "Google";T.Remember(key,value);translated=value;shown=true;apply()
                    else button.Text="文A";body.Text=original;button:SetAttribute("TranslationError",reason or "unavailable");info(ui[4]..(reason=="rateLimited"and" · HTTP 429"or""))end
                end)
            end
            -- Owned by this message's GUI; destroying the card disconnects it.
            button.Activated:Connect(toggle)
            return{Button=button,Toggle=toggle,Note=note}
        end
        return T
    end)()

    -- Explicit heights avoid stale nested AutomaticSize results when opening history.
    local function bindChatCardLayout(card)
        local content=card:FindFirstChild("MessageContent")
        local header=content and content:FindFirstChild("ChatMessageHeader")
        local sender=header and header:FindFirstChild("ChatSender")
        if not sender then return end
        local body=content:FindFirstChild("ChatMessageBody")
        local note=content:FindFirstChild("ChatTranslationNote")
        local stamp=content:FindFirstChild("ChatTimestamp")
        local joinButton=content:FindFirstChild("ChatInviteJoin")
        local textService=game:GetService("TextService")
        local connections={}
        local queued=false
        local disposed=false
        card.ClipsDescendants=true
        card.AutomaticSize=Enum.AutomaticSize.None
        content.AutomaticSize=Enum.AutomaticSize.None
        header.AutomaticSize=Enum.AutomaticSize.None
        for _,label in ipairs({sender,body,note,stamp})do
            label.AutomaticSize=Enum.AutomaticSize.None
        end
        local function height(label,width,minimum)
            local text=label.Text
            if label.RichText then text=text:gsub("<[^>]->","")end
            local bounds=textService:GetTextSize(text,label.TextSize,label.Font,Vector2.new(math.max(1,width),100000))
            return math.max(minimum,math.ceil(bounds.Y)+2)
        end
        local function resize()
            queued=false
            if disposed or not card.Parent then return end
            local width=math.max(1,content.AbsoluteSize.X)
            local headHeight=height(sender,width-42,28)
            sender.Size=UDim2.new(1,-42,0,headHeight)
            header.Size=UDim2.new(1,0,0,headHeight)
            local bodyHeight=height(body,width,body.TextSize)
            body.Size=UDim2.new(1,0,0,bodyHeight)
            local noteHeight=note.Visible and height(note,width,note.TextSize)or 0
            note.Size=UDim2.new(1,0,0,noteHeight)
            local stampHeight=math.max(16,stamp.TextSize+2)
            stamp.Size=UDim2.new(1,0,0,stampHeight)
            local total=headHeight+bodyHeight+stampHeight+10
            if note.Visible then total+=noteHeight+5 end
            if joinButton and joinButton.Visible then total+=joinButton.Size.Y.Offset+5 end
            content.Size=UDim2.new(1,-54,0,math.max(42,total))
            card.Size=UDim2.new(1,-4,0,math.max(42,total)+16)
        end
        local function schedule()
            if disposed or queued then return end
            queued=true;task.defer(resize)
        end
        local function watch(object,property)
            table.insert(connections,object:GetPropertyChangedSignal(property):Connect(schedule))
        end
        watch(content,"AbsoluteSize")
        for _,label in ipairs({sender,body,note,stamp})do
            for _,property in ipairs({"Text","TextSize","Font","RichText","Visible"})do watch(label,property)end
        end
        table.insert(connections,card.Destroying:Connect(function()
            disposed=true
            for _,connection in ipairs(connections)do connection:Disconnect()end
        end))
        resize();schedule()
    end

    -- Suggestions use the authors of the last ten messages, without changing the server protocol.
    local mentionPopup=make("Frame",{Name="ChatMentions",AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,0,1,-54),Size=UDim2.new(1,0,0,180),Visible=false,BackgroundColor3=Color3.fromRGB(23,23,28),BorderSizePixel=0,ZIndex=25,ClipsDescendants=true},holder)
    make("UICorner",{CornerRadius=UDim.new(0,9)},mentionPopup)
    local mentionTitle=make("TextLabel",{Text="MENCIONAR // ÚLTIMAS 10 MENSAGENS",Position=UDim2.fromOffset(10,0),Size=UDim2.new(1,-20,0,30),BackgroundTransparency=1,TextColor3=Color3.fromRGB(235,80,95),TextXAlignment=Enum.TextXAlignment.Left,ZIndex=26},mentionPopup)
    mentionTitle.TextSize=12
    local mentionList=make("ScrollingFrame",{Name="MentionChoices",Position=UDim2.fromOffset(6,32),Size=UDim2.new(1,-12,1,-38),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=5,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),Active=true,ScrollingEnabled=true,ScrollingDirection=Enum.ScrollingDirection.Y,ZIndex=26},mentionPopup)
    make("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},mentionList)
    local suppressedMentionText
    local function recentMentions(query)
        local result,users={},{}
        query=(query or ""):lower()
        for i=#history,math.max(1,#history-9),-1 do
            local entry=history[i]
            local key=tostring(entry.userId or entry.name or "")
            if key==""then key=tostring(entry.name)end
            if not users[key]then
                users[key]=true
                local name=tostring(entry.displayName or entry.name or "Jogador"):gsub("[\r\n@]","")
                if query==""or name:lower():find(query,1,true)then table.insert(result,{id=tostring(entry.userId or ""),name=name})end
            end
        end
        return result
    end
    local function refreshMentions()
        local text=input.Text
        local start,query=text:match("()@([^@\r\n]*)$")
        if not start or suppressedMentionText==text then mentionPopup.Visible=false;return end
        local choices=recentMentions(query)
        for _,row in ipairs(mentionList:GetChildren())do if row:IsA("GuiObject")then row:Destroy()end end
        if #choices==0 then mentionPopup.Visible=false;return end
        mentionPopup.Size=UDim2.new(1,0,0,math.min(32+#choices*46,math.max(90,holder.AbsoluteSize.Y-88)))
        for i,entry in ipairs(choices)do
            local row=make("TextButton",{Name="MentionChoice",Text="",LayoutOrder=i,Size=UDim2.new(1,-6,0,42),BackgroundColor3=Color3.fromRGB(31,30,35),BorderSizePixel=0,ZIndex=27},mentionList)
            make("UICorner",{CornerRadius=UDim.new(0,6)},row)
            local image=make("ImageLabel",{Size=UDim2.fromOffset(30,30),Position=UDim2.fromOffset(6,6),BackgroundTransparency=1,Image=entry.id:match("^%d+$")and("rbxthumb://type=AvatarHeadShot&id="..entry.id.."&w=150&h=150")or"",ZIndex=28},row)
            make("UICorner",{CornerRadius=UDim.new(1,0)},image)
            local name=make("TextLabel",{Text="@"..entry.name,Position=UDim2.fromOffset(44,0),Size=UDim2.new(1,-50,1,0),BackgroundTransparency=1,TextColor3=Color3.fromRGB(240,240,245),TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=28},row)
            name:SetAttribute("ArasakaNoTranslate",true);name.AutoLocalize=false
            row.Activated:Connect(function()
                local prefix=input.Text:match("^(.*)@[^@\r\n]*$")
                if not prefix then mentionPopup.Visible=false;return end
                local value=prefix.."@"..entry.name.." "
                suppressedMentionText=value;input.Text=value;mentionPopup.Visible=false
                input:CaptureFocus();input.CursorPosition=#input.Text+1
            end)
        end
        mentionList.CanvasPosition=Vector2.zero;mentionPopup.Visible=true
    end
    connect(input:GetPropertyChangedSignal("Text"),refreshMentions)
    connect(input.FocusLost,function()
        task.delay(.2,function()if alive and not input:IsFocused()then mentionPopup.Visible=false end end)
    end)

    local function addMessage(data, live)
        if not alive or type(data)~="table" or type(data.id)~="string" or seen[data.id] or type(data.text)~="string" then return end
        if not historyById[data.id] and not remember(data) then return end
        saveHistory()
        refreshMentions()
        local wasAtBottom = #messages == 0 or list.CanvasPosition.Y >= math.max(0,list.AbsoluteCanvasSize.Y-list.AbsoluteWindowSize.Y)-32
        seen[data.id]=true;table.insert(seenOrder,data.id)
        if #seenOrder>160 then seen[table.remove(seenOrder,1)]=nil end
        local invite=Invite.Decode(data.text)
        if live then
            local notification=data
            if invite then notification=table.clone(data);notification.text=tostring(data.displayName or data.name or "Jogador").." está convidando você para se juntar a ele!"end
            notifyMessage(notification)
        end
        sequence+=1
        local card=make("Frame",{Name="ChatMessage",LayoutOrder=sequence,Size=UDim2.new(1,-4,0,0),AutomaticSize=Enum.AutomaticSize.Y,
            BackgroundColor3=Color3.fromRGB(18,18,18),BorderSizePixel=0},list)
        make("UICorner",{CornerRadius=UDim.new(0,10)},card)
        make("UIPadding",{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)},card)
        local userId=tostring(data.userId or "")
        local avatar=make("ImageLabel",{Name="PlayerAvatar",Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(42,42),
            BackgroundColor3=Color3.fromRGB(32,32,32),BorderSizePixel=0,ScaleType=Enum.ScaleType.Crop,
            Image=userId:match("^%d+$") and ("rbxthumb://type=AvatarHeadShot&id="..userId.."&w=150&h=150") or ""},card)
        make("UICorner",{CornerRadius=UDim.new(1,0)},avatar)
        make("UIStroke",{Color=Color3.fromRGB(65,35,35),Thickness=1},avatar)
        local content=make("Frame",{Name="MessageContent",Position=UDim2.fromOffset(54,0),Size=UDim2.new(1,-54,0,42),
            AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1},card)
        make("UIListLayout",{Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder},content)
        local messageHeader=make("Frame",{Name="ChatMessageHeader",LayoutOrder=1,Size=UDim2.new(1,0,0,28),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1},content)
        local sender=make("TextLabel",{Name="ChatSender",RichText=true,Text=senderTitle(data),
            LayoutOrder=1,Size=UDim2.new(1,-42,0,28),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,BackgroundTransparency=1,
            TextColor3=Color3.fromRGB(230,85,85),TextXAlignment=Enum.TextXAlignment.Left},messageHeader)
        ArasakaDev.Decorate(sender,data.userId,tostring(data.displayName or data.name or "Jogador"),data.name,senderSuffix(data))
        local sentTime=make("TextLabel",{Name="ChatTimestamp",Text=brasiliaTime(data.at),LayoutOrder=4,Size=UDim2.new(1,0,0,16),BackgroundTransparency=1,TextColor3=Color3.fromRGB(140,145,151),TextXAlignment=Enum.TextXAlignment.Right},content)
        sentTime.TextSize=11;sentTime.Font=Enum.Font.Gotham
        local messageBody=make("TextLabel",{Name="ChatMessageBody",Text=invite and(tostring(data.displayName or data.name or "Jogador").." está convidando você para se juntar a ele!")or data.text,LayoutOrder=2,Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,TextWrapped=true,
            BackgroundTransparency=1,TextColor3=Color3.fromRGB(235,235,235),TextXAlignment=Enum.TextXAlignment.Left},content)
        if invite then
            card.Name="ChatServerInvite"
            card:SetAttribute("InvitePlaceId",invite.placeId);card:SetAttribute("InviteJobId",invite.jobId)
            local note=make("TextLabel",{Name="ChatTranslationNote",Text="",Visible=false,Size=UDim2.new(),BackgroundTransparency=1},content)
            local can,why=Invite.CanJoin(invite,game.PlaceId,game.JobId)
            local enter=make("TextButton",{Name="ChatInviteJoin",Text=can and"ENTRAR ↗"or(invite.placeId==game.PlaceId and"VOCÊ JÁ ESTÁ AQUI"or"OUTRO JOGO"),LayoutOrder=3,Size=UDim2.new(1,0,0,44),BackgroundColor3=can and Color3.fromRGB(180,30,45)or Color3.fromRGB(72,34,43),TextColor3=Color3.new(1,1,1),BorderSizePixel=0,AutoButtonColor=can},content)
            make("UICorner",{CornerRadius=UDim.new(0,8)},enter)
            enter.TextSize=14;enter.TextWrapped=true
            enter.Activated:Connect(function()if can then joinChatInvite(invite)else setStatus(why)end end)
        else Translation.Attach(messageHeader,messageBody,content,data)end
        card:SetAttribute("ChatMessageId",data.id)
        bindChatCardLayout(card)
        table.insert(messages,card)
        cardsById[data.id]=card
        for id, oldCard in pairs(cardsById) do
            if not historyById[id] then oldCard:Destroy();cardsById[id]=nil end
        end
        messages={}
        for order, entry in ipairs(history) do
            local existing=cardsById[entry.id]
            if existing then existing.LayoutOrder=order;table.insert(messages,existing) end
        end
        task.defer(function()
            if alive and list.Parent and wasAtBottom then list.CanvasPosition=Vector2.new(0,math.max(0,list.AbsoluteCanvasSize.Y-list.AbsoluteWindowSize.Y)) end
        end)
    end
    for _, entry in ipairs(history) do addMessage(entry) end
    local function closeSocket()
        for _,c in ipairs(socketConnections)do c:Disconnect()end
        socketConnections={}
        local old=socket;socket=nil;self.Socket=nil;connected=false
        if old then pcall(function()old:Close()end)end
    end
    local function reconnect(message)
        if not alive then return end
        diagnostic.retries+=1;diagnostic.last=message or "Conexão encerrada";diagnostic.phase="Aguardando nova tentativa"
        epoch+=1;closeSocket();connecting=false
        retryAt=os.clock()+backoff+math.random()
        backoff=math.min(30,backoff*2)
        setStatus(message or "Conexão perdida; tentando reconectar.")
    end
    local function attemptConnect()
        if not alive or connected or connecting then return end
        local open
        local function selectApi(api)
            if open or not api then return end
            pcall(function()if type(api.connect)=="function"then open=api.connect elseif type(api.Connect)=="function"then open=api.Connect end end)
        end
        pcall(function()selectApi(WebSocket)end)
        pcall(function()selectApi(websocket)end)
        pcall(function()selectApi(syn and syn.websocket)end)
        pcall(function()local env=getgenv();selectApi(env.WebSocket);selectApi(env.websocket)end)
        if not open then
            diagnostic.last="API WebSocket indisponível";diagnostic.phase="Executor sem WebSocket"
            retryAt=os.clock()+30;setStatus("Este executor não oferece WebSocket ao chat.");return
        end
        diagnostic.attempts+=1;diagnostic.phase="Abrindo conexão no executor"
        connecting=true;epoch+=1;local token=epoch;local opened=false
        setStatus("Abrindo conexão do chat…")
        -- Separate executor handshake from the server's JOIN acknowledgement.
        task.delay(45,function()
            if alive and token==epoch and not opened and not connected then
                local pending=openTask;openTask=nil
                reconnect("O executor não abriu a conexão em 45 s // tentando novamente…")
                if pending then pcall(task.cancel,pending)end
            end
        end)
        openTask=task.spawn(function()
            local ok,result=pcall(open,endpoint)
            if not alive or token~=epoch then if ok and result then pcall(function()result:Close()end)end;return end
            if not ok or not result then
                local detail=tostring(result or "sem resposta"):gsub("[\r\n]"," "):sub(1,160)
                warn("[ARASAKA CHAT] Falha ao abrir:",detail)
                reconnect("Falha ao abrir conexão: "..detail)
                return
            end
            opened=true;openTask=nil;diagnostic.phase="Aguardando confirmação do servidor"
            socket=result;self.Socket=result;lastWireAt=os.clock();lastPingAt=0
            local wired,err=pcall(function()
                connect(result.OnMessage,function(raw)
                    if not alive or token~=epoch then return end
                    if type(raw)~="string"then diagnostic.last="Executor entregou resposta em formato inesperado";return end
                    local decoded,data=pcall(Http.JSONDecode,Http,raw)
                    if not decoded or type(data)~="table"then diagnostic.last="Resposta do servidor não reconhecida";return end
                    lastWireAt=os.clock()
                    if data.type=="READY"then
                        connected,connecting,backoff=true,false,2;diagnostic.phase="Conectado";diagnostic.last="Entrada confirmada pelo servidor"
                        setStatus("ONLINE // "..tostring(data.clients or 1).." conectado(s) // Grátis + Premium")
                        if type(data.history)=="table"then for _,m in ipairs(data.history)do addMessage(m)end end
                    elseif data.type=="MESSAGE"then addMessage(data,true)
                    elseif data.type=="PRESENCE"and connected then setStatus("ONLINE // "..tostring(data.clients or 1).." conectado(s) // Grátis + Premium")
                    elseif data.type=="ERROR"then
                        diagnostic.last=tostring(data.code or "ERROR")..": "..tostring(data.message or "Entrada recusada")
                        setStatus(diagnostic.last)
                        if not connected then reconnect(diagnostic.last)end
                    end
                end,socketConnections)
                connect(result.OnClose,function(code,reason)
                    if alive and token==epoch then
                        local detail=reason or code
                        reconnect(detail and("Conexão encerrada: "..tostring(detail):sub(1,100))or"Conexão encerrada pelo servidor/executor")
                    end
                end,socketConnections)
                result:Send(Http:JSONEncode({type="JOIN",userId=tostring(player.UserId),name=player.Name,displayName=player.DisplayName,edition=edition}))
            end)
            if not wired then
                reconnect("Falha na API do chat: "..tostring(err):sub(1,160));return
            end
            task.delay(15,function()
                if alive and token==epoch and not connected then reconnect("Conexão aberta, mas o servidor não confirmou a entrada em 15 s // tentando novamente…")end
            end)
        end)
    end

    local retryButton=make("TextButton",{Name="ChatReconnect",Text="↻",Position=UDim2.new(1,-38,0,0),Size=UDim2.fromOffset(34,28),BackgroundColor3=Color3.fromRGB(76,27,40),TextColor3=Color3.new(1,1,1),BorderSizePixel=0},holder)
    make("UICorner",{CornerRadius=UDim.new(0,6)},retryButton)
    connect(retryButton.Activated,function()
        local pending=openTask;openTask=nil
        reconnect("Reconectando ao chat…");retryAt=0;backoff=2
        if pending then pcall(task.cancel,pending)end
        attemptConnect()
    end)
    do
        local button=make("TextButton",{Name="ChatDiagnostic",Text="?",Position=UDim2.new(1,-76,0,0),Size=UDim2.fromOffset(30,28),BackgroundColor3=Color3.fromRGB(40,30,35),TextColor3=Color3.new(1,1,1),BorderSizePixel=0},holder)
        make("UICorner",{CornerRadius=UDim.new(0,6)},button)
        local panel=make("TextButton",{Name="ChatDiagnosticPanel",Visible=false,Position=UDim2.fromOffset(0,30),Size=UDim2.new(1,0,0,154),Text="",BackgroundColor3=Color3.fromRGB(26,21,25),TextColor3=Color3.fromRGB(240,235,238),TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,BorderSizePixel=0,ZIndex=40},holder)
        panel.TextSize=13;panel:SetAttribute("ArasakaNoTranslate",true)
        make("UICorner",{CornerRadius=UDim.new(0,8)},panel)
        make("UIPadding",{PaddingTop=UDim.new(0,10),PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)},panel)
        local function refresh()
            if not panel.Visible then return end
            local phase=diagnostic.phase or "Aguardando conexão"
            local age=lastWireAt>0 and(tostring(math.floor(os.clock()-lastWireAt)).." s")or "Nenhuma resposta ainda"
            panel.Text="DIAGNÓSTICO DO CHAT\nEstado: "..phase.."\nTentativas: "..diagnostic.attempts.." · Reconexões: "..diagnostic.retries.."\nÚltima resposta: "..age.."\nÚltimo aviso: "..diagnostic.last.."\nToque aqui para fechar. Use ↻ para reconectar."
        end
        connect(button.Activated,function()panel.Visible=not panel.Visible;refresh()end)
        connect(panel.Activated,function()panel.Visible=false end)
        Core:StartWorker("Chat.Diagnostic",function(isAlive)
            while alive and isAlive()do if panel.Visible then refresh()end;task.wait(1)end
        end)
    end

    local function sendMessage()
        if not alive then return end
        if not connected or not socket then setStatus("Conectando // sua mensagem continua no campo; toque em ↻ para tentar novamente.");if not connecting then retryAt=0;attemptConnect()end;return end
        local text=input.Text:gsub("^%s+",""):gsub("%s+$","")
        if text==""then return end
        local length=utf8.len(text)
        if not length or length==0 then return end
        if length>800 then setStatus("Limite de 800 caracteres por mensagem.");return end
        if os.clock()-lastSend<0.5 then setStatus("Aguarde um instante para enviar novamente.");return end
        lastSend=os.clock()
        local ok=pcall(function()socket:Send(Http:JSONEncode({type="MESSAGE",text=text}))end)
        if ok then input.Text="";input.PlaceholderText="Escreva sua mensagem...";playClickSound() else reconnect("Envio falhou // reconectando...") end
    end
    connect(send.Activated,sendMessage)
    connect(input.FocusLost,function(enter)if enter then sendMessage()end end)
    Core:AddCleanup("Chat",function()
        if not alive then return end
        closeInviteModal()
        flushHistory()
        alive=false;epoch+=1;closeSocket()
        local pending=openTask;openTask=nil;if pending then pcall(task.cancel,pending)end
        Core:StopWorker("Chat.ConnectionGuard");Core:StopWorker("Chat.Diagnostic")
        for _,c in ipairs(allConnections)do c:Disconnect()end
        if holder.Parent then holder:Destroy()end
    end)
    Core:StartWorker("Chat.ConnectionGuard",function(isAlive)
        while alive and isAlive() do
            if connected and socket then
                if os.clock()-lastWireAt>45 then reconnect("Conexão sem resposta // reconectando…")
                elseif os.clock()-lastPingAt>=15 then
                    lastPingAt=os.clock()
                    local pingOk=pcall(function()socket:Send(Http:JSONEncode({type="PING"}))end)
                    if not pingOk then reconnect("Conexão interrompida // reconectando…")end
                end
            end
            if not connected and not connecting and os.clock()>=retryAt then attemptConnect()end
            task.wait(1)
        end
    end)
end

;(function()
 local Players=game:GetService("Players")
 local rs=game:GetService("ReplicatedStorage")
 local plr=Players.LocalPlayer
 local env=(getgenv and getgenv())or _G
 local session=env.ArasakaNativeLightPreferences
 if not session or session.UserId~=plr.UserId or session.JobId~=game.JobId then
  session={UserId=plr.UserId,JobId=game.JobId,Mine=false,Others=false,Popups=false}
  env.ArasakaNativeLightPreferences=session
 end
 local state={Alive=true,TrainingSound=true,PreferencesApplied=false}
 Core.LightMode=state
 local connections={}
 local sounds=setmetatable({},{__mode="k"})
 local function connect(signal,fn)
  local c=signal:Connect(fn);connections[#connections+1]=c;return c
 end
 local function isTrainingSound(obj)
  if not obj:IsA("Sound")then return false end
  local id=tostring(obj.SoundId):match("[?&]id=(%d+)")or tostring(obj.SoundId):match("(%d+)$")
  return obj.Name=="strengthGainSound"or id=="3925280738"
 end
 local function silence(obj)
  if not state.Alive or not state.TrainingSound or not obj.Parent or not isTrainingSound(obj)then return end
  local entry=sounds[obj]
  if not entry then entry={Volume=obj.Volume};sounds[obj]=entry end
  if obj.Volume>0 then entry.Volume=obj.Volume;obj.Volume=0 end
 end
 local function watch(obj)
  if not obj:IsA("Sound")or sounds[obj]then return end
  -- A cloned sound can be parented before its SoundId, name and volume are assigned.
  local entry={Volume=obj.Volume,Connections={}};sounds[obj]=entry
  local function listen(signal,fn)entry.Connections[#entry.Connections+1]=signal:Connect(fn)end
  listen(obj.Played,function()silence(obj)end)
  listen(obj:GetPropertyChangedSignal("SoundId"),function()silence(obj)end)
  listen(obj:GetPropertyChangedSignal("Name"),function()silence(obj)end)
  listen(obj.Destroying,function()
   for _,c in ipairs(entry.Connections)do c:Disconnect()end
   entry.Connections={};sounds[obj]=nil
  end)
  task.defer(function()silence(obj)end)
 end
 connect(game.DescendantAdded,watch)
 for _,obj in ipairs(game:GetDescendants())do if obj:IsA("Sound")then watch(obj)end end
 Core:AddCleanup("LightDefaults",function()
  state.Alive=false;Core:StopWorker("UI.LightDefaults")
  for _,c in ipairs(connections)do c:Disconnect()end
  for obj,entry in pairs(sounds)do
   for _,c in ipairs(entry.Connections or{})do c:Disconnect()end
   if obj.Parent and obj.Volume==0 and isTrainingSound(obj)then obj.Volume=entry.Volume end
  end
  if Core.LightMode==state then Core.LightMode=nil end
 end)
 Core:StartWorker("UI.LightDefaults",function(alive)
  local deadline=os.clock()+20
  while state.Alive and alive()and os.clock()<deadline do
   if session.Mine and session.Others and session.Popups then state.PreferencesApplied=true;return end
   local ok,ready=pcall(function()
    local client=rs:FindFirstChild("client")
    local controllers=client and client:FindFirstChild("controllers")
    local utils=client and client:FindFirstChild("utils")
    local packages=rs:FindFirstChild("packages")
    local prefModule=controllers and controllers:FindFirstChild("PlayerPreferenceController")
    local variantModule=utils and utils:FindFirstChild("UiVariant")
    local popupModule=utils and utils:FindFirstChild("PopupPreference")
    local dataModule=packages and packages:FindFirstChild("ReplicatorClient")
    local pg=plr:FindFirstChildOfClass("PlayerGui")
    local gui=pg and pg:FindFirstChild("gameGui")
    if not(prefModule and variantModule and popupModule and dataModule and gui)then return false end
    local prefs=require(prefModule)
    local variant=require(variantModule)
    local data=require(dataModule).get("Data")
    if not data then return false end
    local menu=gui:FindFirstChild(variant.UseNewMenus()and"settingsNewMenu"or"settingsMenu")
    local base
    if variant.UseNewMenus()then
     local content=menu and menu:FindFirstChild("Content")
     local layout=content and content:FindFirstChild("ListLayout")
     base=layout and layout:FindFirstChild("ScrollingFrame")
    else base=menu and menu:FindFirstChild("settingsFrame")end
    if not base then return false end
    local other=base:FindFirstChild(variant.UseNewMenus()and"OtherPets"or"showOtherPetsSetting")
    local popupBase=base:FindFirstChild(variant.UseNewMenus()and"PopUps"or"showPopupsSetting")
    local events=rs:FindFirstChild("rEvents")
    local show=events and events:FindFirstChild("showPetsEvent")
    if not(other and popupBase and show)then return false end
    -- The native remote synchronizes the server's pet state; do not spoof PetsVisible.
    if not session.Mine then show:FireServer("hidePets");session.Mine=true end
    if not session.Others then
     if prefs:AreOtherPetsShown()then prefs:TogglePetSetting(other)end
     session.Others=true
    end
    if not session.Popups then
     -- The persistent Data value is authoritative, even after an older local-only override.
     if data:TryIndex({"showPopups"})~=false then prefs:TogglePopupSetting()end
     session.Popups=true
    end
    prefs:UpdatePetSettings();prefs:UpdatePopupSettings();prefs:UpdatePetVisibility()
    state.PreferencesApplied=true
    return true
   end)
   if ok and ready then return end
   task.wait(.3)
  end
  if state.Alive and alive()then warn("[ARASAKA] Preferências iniciais: controles do jogo ainda indisponíveis; suas opções não serão forçadas.")end
 end)
end)()

local CustomPetIdentity={}
do
    local env=(getgenv and getgenv())or _G
    local state=env.ArasakaCustomPetIdentity
    if not state then
        state={session=tostring(os.time())..":"..tostring(math.random(1,1000000000)),serial=0,refs={},ids=setmetatable({},{__mode="k"})}
        env.ArasakaCustomPetIdentity=state
    end
    local function owned(pet,folder)
        return pet and pet:IsA("StringValue") and folder and pet:IsDescendantOf(folder)
    end
    local function stableId(pet)
        for _,key in ipairs({"PetId","PetID","UUID","UniqueId","UID"})do
            local value=pet:GetAttribute(key)
            if value~=nil then return key,tostring(value) end
        end
    end
    function CustomPetIdentity.record(pet)
        if not state.ids[pet]then state.serial+=1;state.ids[pet]=state.serial end
        local ref=state.session..":"..state.ids[pet];state.refs[ref]=pet
        local key,id=stableId(pet)
        return {name=pet.Name,rarity=pet.Parent.Name,ref=ref,number=state.ids[pet],key=key,id=id}
    end
    function CustomPetIdentity.resolve(value,folder,used)
        if type(value)~="table"then return nil end
        local pet=state.refs[value.ref]
        if owned(pet,folder)and not(used and used[pet])then return pet end
        if value.key and value.id and folder then
            local found
            for _,tier in ipairs(folder:GetChildren())do for _,candidate in ipairs(tier:GetChildren())do
                local id=candidate:GetAttribute(value.key)
                if owned(candidate,folder)and id~=nil and tostring(id)==value.id then
                    if found then return nil end
                    found=candidate
                end
            end end
            if found and not(used and used[found])then return found end
        end
        -- Never silently substitute a same-name copy if the exact instance disappeared.
        return nil
    end
    function CustomPetIdentity.label(value)
        if type(value)=="table"then return tostring(value.name).." #"..tostring(value.number or "?")end
        return value or "Nenhum"
    end
    function CustomPetIdentity.prepare(slots,folder,maxSlots)
        local used={}
        -- Reserve all exact selections before migrating old name-only configurations.
        for i=1,maxSlots do local pet=CustomPetIdentity.resolve(slots[i],folder);if pet then used[pet]=true end end
        for i=1,maxSlots do
            local value=slots[i]
            if type(value)=="string"and value~="Nenhum"and folder then
                local found
                for _,tier in ipairs(folder:GetChildren())do for _,pet in ipairs(tier:GetChildren())do
                    if not found and owned(pet,folder)and pet.Name==value and not used[pet]then found=pet end
                end end
                if found then slots[i]=CustomPetIdentity.record(found);used[found]=true end
            end
        end
    end
    function CustomPetIdentity.options(slots,index,folder,maxSlots)
        CustomPetIdentity.prepare(slots,folder,maxSlots)
        local used={}
        for i=1,maxSlots do if i~=index then local pet=CustomPetIdentity.resolve(slots[i],folder);if pet then used[pet]=true end end end
        local options={{Text="Nenhum",Value="Nenhum"}}
        if folder then for _,tier in ipairs(folder:GetChildren())do for _,pet in ipairs(tier:GetChildren())do
            if owned(pet,folder)and not used[pet]then
                local value=CustomPetIdentity.record(pet)
                table.insert(options,{Text=pet.Name,Value=value,Pet=pet})
            end
        end end end
        table.sort(options,function(a,b)
            if a.Value=="Nenhum"then return b.Value~="Nenhum"end
            if b.Value=="Nenhum"then return false end
            if a.Text==b.Text then return a.Value.number<b.Value.number end
            return a.Text:lower()<b.Text:lower()
        end)
        return options
    end
end

local function ArasakaPetPicture(name)
    local owner=game:GetService("Players").LocalPlayer
    local folder=owner:FindFirstChild("petsFolder")
    if type(name)=="table"then
        local pet=CustomPetIdentity.resolve(name,folder)
        return pet and pet.Value or ""
    end
    if folder then
        for _,tier in ipairs(folder:GetChildren())do
            for _,pet in ipairs(tier:GetChildren())do
                if pet.Name==name and pet:IsA("StringValue")then return pet.Value end
            end
        end
    end
    return ""
end
local function ArasakaAuraPicture(auraOrName)
    local auraName = typeof(auraOrName) == "Instance" and auraOrName.Name or tostring(auraOrName or "")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local shared = ReplicatedStorage:FindFirstChild("shared")
    local runtime = shared and shared:FindFirstChild("runtime")
    local previews = runtime and runtime:FindFirstChild("auraIndexPreviews")
    local preview = previews and previews:FindFirstChild(auraName)
    if preview then
        if preview:IsA("ParticleEmitter") then return preview.Texture end
        if preview:IsA("ImageLabel") or preview:IsA("ImageButton") then return preview.Image end
        for _, child in ipairs(preview:GetDescendants()) do
            if child:IsA("ParticleEmitter") then return child.Texture end
            if child:IsA("ImageLabel") or child:IsA("ImageButton") then return child.Image end
        end
    end
    if typeof(auraOrName) ~= "Instance" then return "" end
    local image = auraOrName:FindFirstChild("image")
    if image then
        if image:IsA("StringValue") then return image.Value end
        if image:IsA("ParticleEmitter") then return image.Texture end
        if image:IsA("ImageLabel") or image:IsA("ImageButton") then return image.Image end
    end
    for _, child in ipairs(auraOrName:GetDescendants()) do
        if child:IsA("ParticleEmitter") then return child.Texture end
    end
    return ""
end
local function AbrirMenuSelecao(titulo, listaOpcoes, callback, selectedValues, backCallback)
    local multiSelect = type(selectedValues) == "table"
    local defaultCardColor = Color3.fromRGB(13, 13, 13)
    local selectedCardColor = Color3.fromRGB(55, 10, 10)
    local petMode=titulo:lower():find("pet",1,true) or titulo:find("Time Treino",1,true) or titulo:find("Time Rebirth",1,true)
    local auraMode=titulo:lower():find("aura",1,true) ~= nil
    local visualMode=petMode or auraMode
    local oldDrop = targetGui:FindFirstChild("ArasakaDropdown_Gui")
    if oldDrop then oldDrop:Destroy() end
    local dropGui = Instance.new("ScreenGui")
    dropGui.AutoLocalize = false
    -- The hub owns this language; experience localization must not rewrite it.
    if visualMode then dropGui.AutoLocalize=false end
    dropGui.Name = "ArasakaDropdown_Gui"
    dropGui.Parent = targetGui
    dropGui.IgnoreGuiInset = true
    dropGui.ResetOnSpawn = false
    dropGui.DisplayOrder = 5000
    dropGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local bgOverlay = Instance.new("TextButton", dropGui)
    bgOverlay.Size = UDim2.new(1, 0, 1, 0)
    bgOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    bgOverlay.BackgroundTransparency = 0.30
    bgOverlay.BorderSizePixel = 0
    bgOverlay.Text = ""
    bgOverlay.AutoButtonColor = false
    local mainFrame = Instance.new("Frame", dropGui)
    mainFrame.Size = UDim2.new(0, 500, 0, 450)
    mainFrame.Position = UDim2.new(0.5, -250, 0.5, -225)
    mainFrame.BackgroundColor3 = Color3.fromRGB(6, 6, 6)
    mainFrame.BorderSizePixel = 0
    local camera=workspace.CurrentCamera
    local view=camera and camera.ViewportSize or Vector2.new(800,600)
    local scale=Instance.new("UIScale",mainFrame);scale.Scale=1
    mainFrame.Size=UDim2.fromOffset(math.max(220,math.min(500,view.X-24)),math.max(220,math.min(450,view.Y-24)))
    local petColumns=mainFrame.Size.X.Offset<400 and 2 or 3
    mainFrame.AnchorPoint=Vector2.new(.5,.5);mainFrame.Position=UDim2.fromScale(.5,.5)
    mainFrame.Active = true
    mainFrame.Draggable = not UserInputService.TouchEnabled
    Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 4)
    local stroke = Instance.new("UIStroke", mainFrame)
    stroke.Color = Color3.fromRGB(150, 25, 25)
    stroke.Thickness = 1
    local topLine = Instance.new("Frame", mainFrame)
    topLine.Visible = false
    topLine.Size = UDim2.new(1, 0, 0, 3)
    topLine.BackgroundColor3 = Color3.fromRGB(215, 50, 50)
    topLine.BorderSizePixel = 0
    local header = Instance.new("Frame", mainFrame)
    header.Size = UDim2.new(1, 0, 0, 58)
    header.Position = UDim2.new(0, 0, 0, 3)
    header.BackgroundColor3 = Color3.fromRGB(9, 9, 9)
    header.BorderSizePixel = 0
    header.BackgroundTransparency = 1
    local logo = Instance.new("ImageLabel", header)
    logo.Size = UDim2.new(0, 30, 0, 30)
    logo.Position = UDim2.new(0, 14, 0.5, -15)
    logo.BackgroundTransparency = 1
    logo.Image = "rbxassetid://132397224962668"
    logo.ScaleType = Enum.ScaleType.Fit
    local titleLbl = Instance.new("TextLabel", header)
    titleLbl.Size = UDim2.new(1, -90, 0, 22)
    titleLbl.Position = UDim2.new(0, 52, 0, 9)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Text = "ARASAKA // " .. string.upper(titulo)
    titleLbl.TextColor3 = Color3.fromRGB(235, 235, 235)
    titleLbl.Font = Enum.Font.GothamBlack
    titleLbl.TextSize = 13
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    local subLbl = Instance.new("TextLabel", header)
    subLbl.Size = UDim2.new(1, -90, 0, 14)
    subLbl.Position = UDim2.new(0, 52, 0, 31)
    subLbl.BackgroundTransparency = 1
    subLbl.Text = "CORPORATION // SELECT MODULE"
    subLbl.TextColor3 = Color3.fromRGB(155, 35, 35)
    subLbl.Font = Enum.Font.Code
    subLbl.TextSize = 8
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    local closeBtn = Instance.new("TextButton", header)
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -39, 0.5, -14)
    closeBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    closeBtn.BorderSizePixel = 0
    closeBtn.Text = "×"
    closeBtn.TextColor3 = Color3.fromRGB(215, 50, 50)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 16
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 3)
    local closeStroke = Instance.new("UIStroke", closeBtn)
    closeStroke.Color = Color3.fromRGB(45, 45, 45)
    local backBtn
    if backCallback then
        backBtn = Instance.new("TextButton", header)
        backBtn.Size = UDim2.new(0, 28, 0, 28)
        backBtn.Position = UDim2.new(1, -75, 0.5, -14)
        backBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
        backBtn.BorderSizePixel = 0
        backBtn.Text = "←"
        backBtn.TextColor3 = Color3.fromRGB(215, 50, 50)
        backBtn.Font = Enum.Font.GothamBold
        backBtn.TextSize = 16
        Instance.new("UICorner", backBtn).CornerRadius = UDim.new(0, 3)
        local backStroke = Instance.new("UIStroke", backBtn)
        backStroke.Color = Color3.fromRGB(45, 45, 45)
    end
    local separator = Instance.new("Frame", mainFrame)
    separator.Size = UDim2.new(1, -24, 0, 1)
    separator.Position = UDim2.new(0, 12, 0, 65)
    separator.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
    separator.BorderSizePixel = 0
    local petSearch=nil
    if visualMode then
        petSearch=Instance.new("TextBox",mainFrame)
        petSearch.Name="PetNameSearch";petSearch.Position=UDim2.fromOffset(12,74)
        petSearch.Size=UDim2.new(1,-24,0,32);petSearch.BackgroundColor3=Color3.fromRGB(23,23,28)
        petSearch.BorderSizePixel=0;petSearch.Font=Enum.Font.Gotham;petSearch.TextSize=14
        petSearch.PlaceholderText=auraMode and "Buscar aura pelo nome..." or "Buscar pet pelo nome..."
        petSearch.Text="";petSearch.ClearTextOnFocus=false
        petSearch.TextColor3=Color3.fromRGB(235,235,240)
        Instance.new("UICorner",petSearch).CornerRadius=UDim.new(0,7)
    end
    local scroll = Instance.new("ScrollingFrame", mainFrame)
    scroll.Size = UDim2.new(1, -24, 1, visualMode and -127 or -91)
    scroll.Position = UDim2.new(0, 12, 0, visualMode and 112 or 76)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = UserInputService.TouchEnabled and 7 or 3
    scroll.ScrollBarImageColor3 = Color3.fromRGB(110, 20, 20)
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.ScrollingEnabled = true
    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.ElasticBehavior = Enum.ElasticBehavior.Never
    scroll.Active = true
    local layout = Instance.new(visualMode and "UIGridLayout" or "UIListLayout", scroll)
    if visualMode then
        layout.CellSize=UDim2.new(1/petColumns,-8,0,132)
        layout.CellPadding=UDim2.fromOffset(8,8)
        layout.FillDirectionMaxCells=petColumns
    else layout.Padding=UDim.new(0,7) end
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    local padding = Instance.new("UIPadding", scroll)
    padding.PaddingBottom = UDim.new(0, 8)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
    end)
    local dropConnections = {}
    if petSearch then table.insert(dropConnections,petSearch:GetPropertyChangedSignal("Text"):Connect(function()
        local query=petSearch.Text:lower()
        for _,card in ipairs(scroll:GetChildren())do
            local name=card:GetAttribute("PetSearchName")
            if name then card.Visible=query==""or name:find(query,1,true)~=nil end
        end
        scroll.CanvasPosition=Vector2.zero
    end))end

    local function fecharDropdown()
        for _, conn in ipairs(dropConnections) do conn:Disconnect() end
        dropConnections = {}
        if dropGui then dropGui:Destroy() end
    end
    table.insert(dropConnections, closeBtn.Activated:Connect(fecharDropdown))
    if backBtn then
        table.insert(dropConnections, backBtn.Activated:Connect(function()
            fecharDropdown()
            backCallback()
        end))
    end
    table.insert(dropConnections, bgOverlay.Activated:Connect(fecharDropdown))
    for index, itemData in ipairs(listaOpcoes) do
        local nameText = typeof(itemData) == "table" and itemData.Text or tostring(itemData)
        local valueData = typeof(itemData) == "table" and itemData.Value or itemData
        local itemBtn = Instance.new("TextButton", scroll)
        itemBtn:SetAttribute("PetSearchName",nameText:lower())
        itemBtn.LayoutOrder = index
        itemBtn.Size = UDim2.new(1, -6, 0, 64)
        itemBtn.BackgroundColor3 = multiSelect and selectedValues[valueData] and selectedCardColor or defaultCardColor
        itemBtn.BorderSizePixel = 0
        itemBtn.Text = ""
        itemBtn.AutoButtonColor = false
        Instance.new("UICorner", itemBtn).CornerRadius = UDim.new(0, 8)
        local itemLine = Instance.new("Frame", itemBtn)
        itemLine.Visible = false
        itemLine.Size = UDim2.new(0, 2, 1, 0)
        itemLine.BackgroundColor3 = Color3.fromRGB(120, 22, 22)
        itemLine.BorderSizePixel = 0
        local indexLbl = Instance.new("TextLabel", itemBtn)
        indexLbl.Size = UDim2.new(0, 28, 1, 0)
        indexLbl.Position = UDim2.new(0, 7, 0, 0)
        indexLbl.BackgroundTransparency = 1
        indexLbl.Text = string.format("%02d", index)
        indexLbl.TextColor3 = Color3.fromRGB(75, 75, 75)
        indexLbl.Font = Enum.Font.Code
        indexLbl.TextSize = 12
        local itemLbl = Instance.new("TextLabel")
        if visualMode then
            itemLbl.AutoLocalize=false
            itemLbl:SetAttribute("ArasakaNoTranslate",true)
        end
        itemLbl.Parent=itemBtn
        itemLbl.Size = UDim2.new(1, -45, 1, 0)
        itemLbl.Position = UDim2.new(0, 36, 0, 0)
        itemLbl.BackgroundTransparency = 1
        if visualMode then
            itemLbl.AutoLocalize=false
            itemLbl:SetAttribute("ArasakaNoTranslate",true)
        end
        itemLbl.Text = nameText
        itemLbl.TextColor3 = Color3.fromRGB(210, 210, 210)
        itemLbl.Font = Enum.Font.GothamMedium
        itemLbl.TextSize = 12
        itemLbl.TextXAlignment = Enum.TextXAlignment.Left
        itemLbl.TextTruncate = Enum.TextTruncate.AtEnd
        local isPlayer=typeof(valueData)=="Instance" and valueData:IsA("Player")
        if visualMode or isPlayer then
            indexLbl.Visible=false
            local photo=Instance.new("ImageLabel",itemBtn)
            photo.Name=petMode and "PetPicture" or (auraMode and "AuraPicture" or "PlayerAvatar")
            photo.BackgroundTransparency=1;photo.BorderSizePixel=0
            photo.ScaleType=Enum.ScaleType.Fit
            if visualMode then
                local exact=type(itemData)=="table"and itemData.Pet
                local exactAura=type(itemData)=="table"and itemData.Aura
                local auraName=type(itemData)=="table"and itemData.AuraName
                photo.Image=auraMode and ArasakaAuraPicture(exactAura or auraName)
                    or (exact and exact.Value or ArasakaPetPicture(tostring(valueData)))
                photo.Size=UDim2.fromOffset(68,68);photo.Position=UDim2.new(.5,-34,0,8)
                itemLbl.Position=UDim2.fromOffset(7,82);itemLbl.Size=UDim2.new(1,-14,0,42)
                itemLbl.TextWrapped=true;itemLbl.TextSize=14
                itemLbl.TextXAlignment=Enum.TextXAlignment.Center
                if exact then
                    layout.CellSize=UDim2.new(1/petColumns,-8,0,184)
                    photo.Size=UDim2.fromOffset(60,58);photo.Position=UDim2.new(.5,-30,0,7)
                    itemLbl.Position=UDim2.fromOffset(6,70);itemLbl.Size=UDim2.new(1,-12,0,36);itemLbl.TextSize=13
                    itemLbl.TextXAlignment=Enum.TextXAlignment.Left
                    local function detail(text,x,y,w,color)
                        local label=Instance.new("TextLabel",itemBtn);label.BackgroundTransparency=1
                        label.Position=UDim2.new(x,6,0,y);label.Size=UDim2.new(w,-12,0,22)
                        label.Font=Enum.Font.Gotham;label.TextSize=12;label.Text=text
                        label.TextColor3=color or Color3.fromRGB(170,170,180)
                        label.TextXAlignment=Enum.TextXAlignment.Left;label.TextWrapped=true
                        return label
                    end
                    detail("#"..valueData.number,0,2,.5)
                    local level=exact:FindFirstChild("level")
                    local lv=detail("Nv. "..tostring(level and level.Value or 1),.5,2,.5)
                    lv.TextXAlignment=Enum.TextXAlignment.Right
                    local enchant=exact:GetAttribute("Enchant")
                    local tier=tonumber(exact:GetAttribute("EnchantTier"))or 1
                    local definitions={Might={"Força","Força",{10,25,50,100}},Fortitude={"Durabilidade","Durabilidade",{10,25,50,100}},Swiftness={"Agilidade","Agilidade",{10,25,50,100}},Ferocity={"Ferocidade","Dano",{10,25,50,100}},Juggernaut={"Colosso","Força + durabilidade",{6,15,30,60}},Frenzy={"Frenesi","Força + agilidade",{6,15,30,60}},Endurance={"Resistência","Durabilidade + agilidade",{6,15,30,60}}}
                    local def=definitions[enchant]
                    detail(def and(def[1].." · Nível "..tier)or"Sem passiva",0,110,1)
                    if def then
                        local effects=detail(def[2]..": +"..tostring(def[3][tier]or 0).."%",0,137,1,Color3.fromRGB(103,218,173))
                        effects.Size=UDim2.new(1,-12,0,40);effects.TextYAlignment=Enum.TextYAlignment.Top
                    end
                end

            else
                photo.Image="rbxthumb://type=AvatarHeadShot&id="..valueData.UserId.."&w=150&h=150"
                photo.Size=UDim2.fromOffset(44,44);photo.Position=UDim2.fromOffset(10,10)
                photo.ScaleType=Enum.ScaleType.Crop
                Instance.new("UICorner",photo).CornerRadius=UDim.new(1,0)
                itemLbl.Text=valueData.DisplayName
                itemLbl.Position=UDim2.fromOffset(66,8);itemLbl.Size=UDim2.new(1,-76,0,24);itemLbl.TextSize=15
                local username=Instance.new("TextLabel",itemBtn)
                username.BackgroundTransparency=1;username.Position=UDim2.fromOffset(66,34);username.Size=UDim2.new(1,-76,0,20)
                username.Text="@"..valueData.Name;username.TextColor3=Color3.fromRGB(145,145,155)
                username.Font=Enum.Font.Gotham;username.TextSize=12;username.TextXAlignment=Enum.TextXAlignment.Left
            end
        end
        if auraMode and type(itemData) == "table" and tonumber(itemData.Count) then
            local countBadge = Instance.new("TextLabel", itemBtn)
            countBadge.Name = "AuraCount"
            countBadge.AnchorPoint = Vector2.new(1, 0)
            countBadge.Position = UDim2.new(1, -6, 0, 6)
            countBadge.Size = UDim2.fromOffset(38, 22)
            countBadge.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
            countBadge.BorderSizePixel = 0
            countBadge.ZIndex = itemBtn.ZIndex + 1
            countBadge.Text = tostring(itemData.Count)
            countBadge.TextColor3 = Color3.new(1, 1, 1)
            countBadge.Font = Enum.Font.GothamBold
            countBadge.TextSize = 12
            Instance.new("UICorner", countBadge).CornerRadius = UDim.new(0, 6)
        end

        table.insert(dropConnections, itemBtn.MouseEnter:Connect(function()
            itemBtn.BackgroundColor3 = multiSelect and selectedValues[valueData]
                and Color3.fromRGB(75, 12, 12)
                or Color3.fromRGB(34, 9, 9)
            itemLine.BackgroundColor3 = Color3.fromRGB(215, 50, 50)
            itemLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        end))
        table.insert(dropConnections, itemBtn.MouseLeave:Connect(function()
            itemBtn.BackgroundColor3 = multiSelect and selectedValues[valueData] and selectedCardColor or defaultCardColor
            itemLine.BackgroundColor3 = Color3.fromRGB(120, 22, 22)
            itemLbl.TextColor3 = Color3.fromRGB(210, 210, 210)
        end))
        table.insert(dropConnections, itemBtn.Activated:Connect(function()
            callback(valueData, nameText)
            if multiSelect then
                local selected = selectedValues[valueData] == true
                itemBtn.BackgroundColor3 = selected and selectedCardColor or defaultCardColor
                itemLbl.TextColor3 = Color3.fromRGB(210, 210, 210)
            else
                fecharDropdown()
            end
        end))
    end
end
