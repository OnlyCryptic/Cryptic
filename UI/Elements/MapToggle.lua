-- [[ Cryptic Hub - Element: MapToggle ]]
-- توغل يظهر فقط داخل ماب معين، عليه ستكر أحمر "for اسم الماب" وصورة.
--
-- Tab:AddElement(url_of_this_file, "Name", callback, {
--     GameIds  = { 994732206 },  -- Universe ID (كل أماكن/بحار الماب)
--     PlaceIds = { 123456 },     -- أو Place ID محدد
--     MapName  = "Blox Fruits",  -- اختياري، وإلا ياخذ اسم الماب تلقائي
--     Image    = nil,            -- اختياري: رقم أصل / رابط https لصورة png. الافتراضي أيقونة الماب
-- })

local MAX_NAME = 11 -- أقصى عدد أحرف لاسم الماب في الستكر

local function contains(list, value)
    for _, v in ipairs(list or {}) do
        if v == value then return true end
    end
    return false
end

local function shortName(name)
    name = tostring(name or ""):gsub("%b[]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    local ok, len = pcall(utf8.len, name)
    if not ok or not len then return name:sub(1, MAX_NAME) end
    if len <= MAX_NAME then return name end
    return (name:sub(1, utf8.offset(name, MAX_NAME + 1) - 1):gsub("%s+$", "")) .. "..."
end

local function resolveImage(source)
    if source == nil or source == "" then
        return "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150"
    end
    source = tostring(source)
    if source:match("^%d+$") then return "rbxassetid://" .. source end
    if source:match("^rbx") then return source end

    local ok, asset = pcall(function()
        if not isfolder("Cryptic") then makefolder("Cryptic") end
        if not isfolder("Cryptic/Images") then makefolder("Cryptic/Images") end
        local file = "Cryptic/Images/map_" .. (source:gsub("%W", "")):sub(-40) .. ".png"
        if not isfile(file) then writefile(file, game:HttpGet(source)) end
        return (getcustomasset or getsynasset)(file)
    end)
    return ok and asset or ("rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150")
end

return function(TabOps, label, callback, options)
    options = options or {}

    -- خارج الماب: ما ننشئ أي شي
    if not (contains(options.GameIds, game.GameId) or contains(options.PlaceIds, game.PlaceId)) then
        return false
    end

    local TweenService = game:GetService("TweenService")
    local function Tw(obj, props, t)
        TweenService:Create(obj, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end

    local ACCENT = Color3.fromRGB(0, 255, 150)
    local ACCENT2 = Color3.fromRGB(0, 150, 255)
    local OFF_CLR = Color3.fromRGB(45, 45, 55)

    TabOps.Order = TabOps.Order + 1

    -- حاوية شفافة: المساحة العلوية للستكر عشان ما ينقص
    local Holder = Instance.new("Frame", TabOps.Page)
    Holder.LayoutOrder = TabOps.Order
    Holder.Size = UDim2.new(0.98, 0, 0, 56)
    Holder.BackgroundTransparency = 1

    local R = Instance.new("Frame", Holder)
    R.Size = UDim2.new(1, 0, 0, 46)
    R.Position = UDim2.new(0, 0, 0, 10)
    R.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    R.BackgroundTransparency = 0.1
    Instance.new("UICorner", R).CornerRadius = UDim.new(0, 10)

    local Stroke = Instance.new("UIStroke", R)
    Stroke.Thickness = 1.2
    Stroke.Transparency = 0.55
    local Grad = Instance.new("UIGradient", Stroke)
    Grad.Color = ColorSequence.new(ACCENT, ACCENT2)
    Grad.Rotation = 45

    local Icon = Instance.new("ImageLabel", R)
    Icon.Size = UDim2.new(0, 30, 0, 30)
    Icon.Position = UDim2.new(0, 8, 0.5, -15)
    Icon.BackgroundTransparency = 1
    Icon.Image = ""
    Instance.new("UICorner", Icon).CornerRadius = UDim.new(0, 7)
    task.spawn(function() Icon.Image = resolveImage(options.Image) end)

    local Divider = Instance.new("Frame", R)
    Divider.Size = UDim2.new(0, 1, 1, -16)
    Divider.Position = UDim2.new(0, 46, 0, 8)
    Divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Divider.BackgroundTransparency = 0.85
    Divider.BorderSizePixel = 0

    local Lbl = Instance.new("TextLabel", R)
    Lbl.Text = label
    Lbl.Size = UDim2.new(1, -115, 1, 0)
    Lbl.Position = UDim2.new(0, 55, 0, 0)
    Lbl.TextColor3 = Color3.fromRGB(210, 210, 225)
    Lbl.BackgroundTransparency = 1
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.TextTruncate = Enum.TextTruncate.AtEnd
    Lbl.Font = Enum.Font.GothamSemibold
    Lbl.TextSize = 11

    local Track = Instance.new("Frame", R)
    Track.Size = UDim2.new(0, 44, 0, 22)
    Track.Position = UDim2.new(1, -54, 0.5, -11)
    Track.BackgroundColor3 = OFF_CLR
    Track.BorderSizePixel = 0
    Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)

    local Knob = Instance.new("Frame", Track)
    Knob.Size = UDim2.new(0, 16, 0, 16)
    Knob.Position = UDim2.new(0, 3, 0.5, -8)
    Knob.BackgroundColor3 = Color3.fromRGB(200, 200, 215)
    Knob.BorderSizePixel = 0
    Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

    local B = Instance.new("TextButton", R)
    B.Size = UDim2.new(1, 0, 1, 0)
    B.BackgroundTransparency = 1
    B.Text = ""
    B.AutoButtonColor = false

    -- الستكر الأحمر المايل
    local Badge = Instance.new("TextLabel", Holder)
    Badge.AnchorPoint = Vector2.new(1, 0)
    Badge.Position = UDim2.new(1, -6, 0, 2)
    Badge.Size = UDim2.new(0, 0, 0, 16)
    Badge.AutomaticSize = Enum.AutomaticSize.X
    Badge.Rotation = 4
    Badge.ZIndex = 5
    Badge.BackgroundColor3 = Color3.fromRGB(230, 57, 70)
    Badge.TextColor3 = Color3.fromRGB(255, 255, 255)
    Badge.Font = Enum.Font.GothamBold
    Badge.TextSize = 9
    Badge.Text = "for " .. shortName(options.MapName or "this map")
    Instance.new("UICorner", Badge).CornerRadius = UDim.new(1, 0)
    local Pad = Instance.new("UIPadding", Badge)
    Pad.PaddingLeft, Pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)

    if not options.MapName then
        task.spawn(function()
            local ok, info = pcall(function()
                return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
            end)
            if ok and info and info.Name then Badge.Text = "for " .. shortName(info.Name) end
        end)
    end

    local isActive = false
    local configKey = TabOps.TabName .. "_" .. label
    if TabOps.UI.ConfigData[configKey] ~= nil then isActive = TabOps.UI.ConfigData[configKey] end

    local function setState(state, isClick)
        isActive = state
        Tw(Track, { BackgroundColor3 = state and ACCENT or OFF_CLR })
        Tw(Knob, {
            Position = UDim2.new(0, state and 25 or 3, 0.5, -8),
            BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 215),
        })
        Tw(Stroke, { Transparency = state and 0.1 or 0.55 })
        TabOps.UI.ConfigData[configKey] = isActive
        pcall(callback, isActive)
        if isClick and TabOps.LogAction then
            TabOps.LogAction("⚙️ تفعيل/إيقاف ميزة", label, isActive and "مفعل ✅" or "معطل ❌", isActive and 5763719 or 15548997)
        end
    end

    B.MouseEnter:Connect(function() Tw(R, { BackgroundTransparency = 0 }, 0.12) end)
    B.MouseLeave:Connect(function() Tw(R, { BackgroundTransparency = 0.1 }, 0.12) end)

    if isActive then
        Track.BackgroundColor3 = ACCENT
        Knob.Position = UDim2.new(0, 25, 0.5, -8)
        Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Stroke.Transparency = 0.1
        task.spawn(function() task.wait(1.5); pcall(callback, isActive) end)
    end

    B.MouseButton1Click:Connect(function() setState(not isActive, true) end)
    return { SetState = function(self, state) setState(state, false) end }
end
