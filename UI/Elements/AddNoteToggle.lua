-- [[ Cryptic Hub - Element: Toggle + Note ]]
-- توقل عادي (نفس Toggle) + سطر ملاحظة صغير داخل نفس الصف (ما ياخد مساحة زيادة).
-- الاستخدام:
--   Tab:AddNoteToggle(label, "collision", callback)          -- ملاحظة جاهزة (21 لغة)
--   Tab:AddNoteToggle(label, {en = "...", ar = "..."}, cb)   -- ملاحظة مخصصة بعدة لغات
--   Tab:AddNoteToggle(label, "نص جاهز", cb)                  -- نص عادي كما هو
--   Tab:AddNoteToggle(label, callback)                       -- بدون ملاحظة
--   Tab:AddNoteToggle(label, note, callback, true)           -- مع إطفاء تلقائي عند الموت

return function(TabOps, label, note, callback, autoOffOnDeath)
    -- السماح بالاستدعاء بدون ملاحظة: (TabOps, label, callback, autoOff)
    if type(note) == "function" then
        autoOffOnDeath = callback
        callback = note
        note = nil
    end

    local TweenService = game:GetService("TweenService")
    local Players = game:GetService("Players")
    local function Tw(obj, props, t)
        TweenService:Create(obj, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end

    -- ──────────────────────────────────────────────
    -- الملاحظات الجاهزة (21 لغة)
    -- ──────────────────────────────────────────────
    local NOTES = {
        collision = {
            en  = "May not work without collision",
            ar  = "قد لا يعمل بدون تلامس بين اللاعبين",
            ru  = "Может не работать без столкновений",
            pt  = "Pode não funcionar sem colisão",
            es  = "Puede no funcionar sin colisión",
            fr  = "Peut ne pas marcher sans collisions",
            id  = "Mungkin tidak jalan tanpa tabrakan",
            tr  = "Çarpışma yoksa çalışmayabilir",
            hi  = "टकराव बंद हो तो काम नहीं कर सकता",
            de  = "Geht evtl. nicht ohne Kollision",
            uk  = "Може не працювати без зіткнень",
            it  = "Potrebbe non funzionare senza collisioni",
            vi  = "Có thể không chạy nếu tắt va chạm",
            th  = "อาจใช้ไม่ได้หากไม่มีการชนกัน",
            zh  = "无碰撞时可能无法使用",
            ko  = "충돌이 없으면 작동하지 않을 수 있음",
            fil = "Maaaring hindi gumana kung walang collision",
            ja  = "衝突がないと動作しない場合あり",
            pl  = "Może nie działać bez kolizji",
            tw  = "無碰撞時可能無法使用",
            nl  = "Werkt mogelijk niet zonder botsing",
        },
    }

    -- ──────────────────────────────────────────────
    -- اكتشاف لغة الهب
    -- ──────────────────────────────────────────────
    local function isLangCode(v)
        return type(v) == "string" and NOTES.collision[v] ~= nil
    end

    local function detectLang()
        local i18n = getgenv().CrypticI18n
        if type(i18n) == "table" then
            for _, k in ipairs({ "Current", "CurrentLang", "Lang", "Language", "lang", "current", "code" }) do
                local v = i18n[k]
                if isLangCode(v) then return v end
                if type(v) == "table" and isLangCode(v.code) then return v.code end
            end
            for _, k in ipairs({ "GetLang", "GetLanguage", "GetCurrent", "GetCurrentLang" }) do
                local fn = i18n[k]
                if type(fn) == "function" then
                    local ok, v = pcall(fn)
                    if not (ok and isLangCode(v)) then ok, v = pcall(fn, i18n) end
                    if ok and isLangCode(v) then return v end
                end
            end
        end

        local env = getgenv()
        for _, k in ipairs({ "CrypticLang", "CrypticLanguage", "CrypticLangCode" }) do
            if isLangCode(env[k]) then return env[k] end
        end

        -- آخر خيار: لغة روبلوكس
        local ok, locale = pcall(function()
            return game:GetService("LocalizationService").RobloxLocaleId
        end)
        if ok and type(locale) == "string" then
            locale = locale:lower()
            if locale:find("^zh%-tw") or locale:find("^zh%-hk") then return "tw" end
            local code = locale:match("^(%a+)")
            if isLangCode(code) then return code end
        end

        return "en"
    end

    local function resolveNote(n)
        if n == nil then return nil end
        local lang = detectLang()
        if type(n) == "table" then
            return n[lang] or n.en
        end
        if type(n) == "string" then
            local preset = NOTES[n]
            if preset then return preset[lang] or preset.en end
            return n
        end
        return nil
    end

    local noteText = resolveNote(note)

    -- ──────────────────────────────────────────────
    -- بناء الصف (نفس Toggle بالضبط، الارتفاع 46)
    -- ──────────────────────────────────────────────
    TabOps.Order = TabOps.Order + 1

    local ACCENT  = Color3.fromRGB(0, 255, 150)
    local ACCENT2 = Color3.fromRGB(0, 150, 255)
    local OFF_CLR = Color3.fromRGB(45, 45, 55)

    local R = Instance.new("Frame", TabOps.Page)
    R.LayoutOrder = TabOps.Order
    R.Size = UDim2.new(0.98, 0, 0, 46)
    R.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    R.BackgroundTransparency = 0.1
    Instance.new("UICorner", R).CornerRadius = UDim.new(0, 10)

    local Stroke = Instance.new("UIStroke", R)
    Stroke.Thickness = 1.2
    Stroke.Transparency = 0.55
    local Grad = Instance.new("UIGradient", Stroke)
    Grad.Color = ColorSequence.new{ ColorSequenceKeypoint.new(0, ACCENT), ColorSequenceKeypoint.new(1, ACCENT2) }
    Grad.Rotation = 45

    local Lbl = Instance.new("TextLabel", R)
    Lbl.Text = label
    Lbl.TextColor3 = Color3.fromRGB(210, 210, 225)
    Lbl.BackgroundTransparency = 1
    Lbl.TextXAlignment = Enum.TextXAlignment.Left
    Lbl.Font = Enum.Font.GothamSemibold
    Lbl.TextSize = 11
    Lbl.TextWrapped = false

    local NoteLbl = Instance.new("TextLabel", R)
    NoteLbl.BackgroundTransparency = 1
    NoteLbl.TextColor3 = Color3.fromRGB(135, 135, 155)
    NoteLbl.TextXAlignment = Enum.TextXAlignment.Left
    NoteLbl.Font = Enum.Font.Gotham
    NoteLbl.TextSize = 9
    NoteLbl.TextWrapped = false
    NoteLbl.TextTruncate = Enum.TextTruncate.AtEnd

    -- التوزيع: بدون ملاحظة = نفس Toggle تمامًا، مع ملاحظة = سطرين داخل نفس الارتفاع
    local function layoutText()
        if noteText and noteText ~= "" then
            Lbl.Size = UDim2.new(1, -65, 0, 16)
            Lbl.Position = UDim2.new(0, 10, 0, 8)
            NoteLbl.Text = noteText
            NoteLbl.Size = UDim2.new(1, -65, 0, 12)
            NoteLbl.Position = UDim2.new(0, 10, 0, 25)
            NoteLbl.Visible = true
        else
            Lbl.Size = UDim2.new(1, -65, 1, 0)
            Lbl.Position = UDim2.new(0, 10, 0, 0)
            NoteLbl.Visible = false
        end
    end
    layoutText()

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

    local isActive = false
    local configKey = TabOps.TabName .. "_" .. label

    if TabOps.UI.ConfigData[configKey] ~= nil then isActive = TabOps.UI.ConfigData[configKey] end

    local function setState(state, isClick)
        isActive = state
        if isActive then
            Tw(Track, {BackgroundColor3 = ACCENT}, 0.18)
            Tw(Knob,  {Position = UDim2.new(0, 25, 0.5, -8), BackgroundColor3 = Color3.fromRGB(255,255,255)}, 0.18)
            Tw(Stroke, {Transparency = 0.1}, 0.18)
        else
            Tw(Track, {BackgroundColor3 = OFF_CLR}, 0.18)
            Tw(Knob,  {Position = UDim2.new(0, 3, 0.5, -8),  BackgroundColor3 = Color3.fromRGB(200,200,215)}, 0.18)
            Tw(Stroke, {Transparency = 0.55}, 0.18)
        end
        TabOps.UI.ConfigData[configKey] = isActive
        pcall(callback, isActive)
        if isClick and TabOps.LogAction then
            TabOps.LogAction("⚙️ تفعيل/إيقاف ميزة", label, isActive and "مفعل ✅" or "معطل ❌", isActive and 5763719 or 15548997)
        end
    end

    -- Hover
    B.MouseEnter:Connect(function() Tw(R, {BackgroundTransparency = 0}, 0.12) end)
    B.MouseLeave:Connect(function() Tw(R, {BackgroundTransparency = 0.1}, 0.12) end)

    if isActive then
        Track.BackgroundColor3 = ACCENT
        Knob.Position = UDim2.new(0, 25, 0.5, -8)
        Knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
        Stroke.Transparency = 0.1
        task.spawn(function() task.wait(1.5); pcall(callback, isActive) end)
    end

    B.MouseButton1Click:Connect(function() setState(not isActive, true) end)

    -- ──────────────────────────────────────────────
    -- إطفاء تلقائي عند الموت (اختياري)
    -- ──────────────────────────────────────────────
    if autoOffOnDeath then
        local player = Players.LocalPlayer
        local function setupDeathEvent(char)
            local hum = char:WaitForChild("Humanoid", 5)
            if hum then
                hum.Died:Connect(function()
                    if isActive then setState(false, false) end
                end)
            end
        end
        if player.Character then task.spawn(function() setupDeathEvent(player.Character) end) end
        player.CharacterAdded:Connect(function(char) setupDeathEvent(char) end)
    end

    return {
        SetState = function(self, state) setState(state, false) end,
        SetNote  = function(self, newNote)
            noteText = resolveNote(newNote)
            layoutText()
        end,
        -- للتوافق مع الملفات القديمة اللي تنادي SetLocked (ما يقفل شي)
        SetLocked = function(self) end,
    }
end
