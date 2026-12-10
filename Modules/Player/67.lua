-- [[ Cryptic Hub - UI Editor (تحريك عناصر واجهة اللعبة بالسحب) ]]
return function(Tab, UI)
    local env = (getgenv and getgenv()) or {}

    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    local GuiService = game:GetService("GuiService")
    local StarterGui = game:GetService("StarterGui")
    local Workspace = game:GetService("Workspace")
    local LocalPlayer = Players.LocalPlayer

    -- ============ الترجمات المدمجة (21 لغة) ============
    local L = {
        en  = {title = "UI Editor", none = "Tap any element",
               hint = "Tap an element to select it and drag to move. Tap it again to pick the one underneath. ↺ reset, ⟲ reset all, ✔ done"},
        ar  = {title = "تعديل الواجهة", none = "اضغط على أي عنصر",
               hint = "اضغط على أي عنصر لتحديده واسحبه لتحريكه. اضغط عليه مرة ثانية لاختيار اللي تحته. ↺ إرجاع، ⟲ إرجاع الكل، ✔ تم"},
        ru  = {title = "Редактор интерфейса", none = "Нажмите на элемент",
               hint = "Нажмите на элемент и перетащите. Нажмите ещё раз, чтобы выбрать нижний. ↺ сброс, ⟲ сбросить всё, ✔ готово"},
        pt  = {title = "Editor de Interface", none = "Toque em um elemento",
               hint = "Toque em um elemento e arraste. Toque de novo para escolher o de baixo. ↺ redefinir, ⟲ redefinir tudo, ✔ concluir"},
        es  = {title = "Editor de Interfaz", none = "Toca un elemento",
               hint = "Toca un elemento y arrastra. Toca de nuevo para elegir el de abajo. ↺ restablecer, ⟲ restablecer todo, ✔ listo"},
        fr  = {title = "Éditeur d'interface", none = "Touchez un élément",
               hint = "Touchez un élément et glissez. Touchez encore pour choisir celui en dessous. ↺ réinitialiser, ⟲ tout réinitialiser, ✔ terminé"},
        id  = {title = "Editor UI", none = "Ketuk elemen apa saja",
               hint = "Ketuk elemen lalu seret. Ketuk lagi untuk memilih yang di bawahnya. ↺ reset, ⟲ reset semua, ✔ selesai"},
        fil = {title = "UI Editor", none = "Mag-tap ng element",
               hint = "I-tap ang element at i-drag. I-tap ulit para piliin ang nasa ilalim. ↺ i-reset, ⟲ i-reset lahat, ✔ tapos na"},
        tr  = {title = "Arayüz Düzenleyici", none = "Bir öğeye dokun",
               hint = "Bir öğeye dokun ve sürükle. Altındakini seçmek için tekrar dokun. ↺ sıfırla, ⟲ hepsini sıfırla, ✔ bitti"},
        hi  = {title = "UI एडिटर", none = "कोई एलिमेंट टैप करें",
               hint = "किसी एलिमेंट को टैप करके खींचें। नीचे वाला चुनने के लिए फिर टैप करें। ↺ रीसेट, ⟲ सब रीसेट, ✔ हो गया"},
        de  = {title = "UI-Editor", none = "Element antippen",
               hint = "Element antippen und ziehen. Erneut antippen, um das darunter zu wählen. ↺ zurücksetzen, ⟲ alles zurücksetzen, ✔ fertig"},
        nl  = {title = "UI-editor", none = "Tik op een element",
               hint = "Tik op een element en sleep. Tik opnieuw om het onderliggende te kiezen. ↺ reset, ⟲ alles resetten, ✔ klaar"},
        pl  = {title = "Edytor interfejsu", none = "Dotknij element",
               hint = "Dotknij element i przeciągnij. Dotknij ponownie, by wybrać ten pod spodem. ↺ reset, ⟲ resetuj wszystko, ✔ gotowe"},
        uk  = {title = "Редактор інтерфейсу", none = "Торкніться елемента",
               hint = "Торкніться елемента й перетягніть. Торкніться ще раз, щоб вибрати нижній. ↺ скинути, ⟲ скинути все, ✔ готово"},
        it  = {title = "Editor interfaccia", none = "Tocca un elemento",
               hint = "Tocca un elemento e trascina. Tocca di nuovo per scegliere quello sotto. ↺ ripristina, ⟲ ripristina tutto, ✔ fatto"},
        vi  = {title = "Chỉnh giao diện", none = "Chạm vào một phần tử",
               hint = "Chạm vào phần tử rồi kéo. Chạm lần nữa để chọn phần tử bên dưới. ↺ đặt lại, ⟲ đặt lại tất cả, ✔ xong"},
        th  = {title = "ตัวแก้ไข UI", none = "แตะองค์ประกอบใดก็ได้",
               hint = "แตะองค์ประกอบแล้วลาก แตะอีกครั้งเพื่อเลือกอันที่อยู่ข้างใต้ ↺ รีเซ็ต ⟲ รีเซ็ตทั้งหมด ✔ เสร็จ"},
        zh  = {title = "界面编辑", none = "点击任意元素",
               hint = "点击元素后拖动。再次点击可选择下层元素。↺ 重置，⟲ 全部重置，✔ 完成"},
        tw  = {title = "介面編輯", none = "點擊任意元素",
               hint = "點擊元素後拖動。再次點擊可選擇下層元素。↺ 重設，⟲ 全部重設，✔ 完成"},
        ko  = {title = "UI 편집기", none = "요소를 탭하세요",
               hint = "요소를 탭한 뒤 드래그하세요. 다시 탭하면 아래 요소를 선택합니다. ↺ 초기화, ⟲ 전체 초기화, ✔ 완료"},
        ja  = {title = "UI編集", none = "要素をタップ",
               hint = "要素をタップしてドラッグ。もう一度タップすると下の要素を選択。↺ リセット、⟲ 全リセット、✔ 完了"},
    }

    local function TT(k)
        local key = "misc.uieditor." .. k
        local i = env.CrypticI18n
        if i and i.T then
            local ok, v = pcall(i.T, key)
            if ok and type(v) == "string" and v ~= "" and v ~= key then return v end
        end
        local c = "en"
        if i and i.Get then pcall(function() c = tostring(i.Get()) end) end
        c = c:lower()
        local t = L[c] or L[c:sub(1, 2)] or L.en
        return t[k] or L.en[k]
    end

    -- ============ الإعدادات ============
    local GUI_NAME = "CrypticHub_UIEditor"
    local OUTLINE_NAME = "CrypticHub_UIEditorOutline"
    local OWNER_ATTR = "CrypticHubUIE_Instance"

    local myId = (tonumber(env.CrypticUIE_Gen) or 0) + 1
    env.CrypticUIE_Gen = myId
    local function isCurrent() return env.CrypticUIE_Gen == myId end

    local ACCENT = Color3.fromRGB(0, 255, 150)
    local PANEL  = Color3.fromRGB(16, 18, 26)
    local BTN    = Color3.fromRGB(34, 38, 52)
    local TEXT   = Color3.fromRGB(235, 238, 245)
    local DIM    = Color3.fromRGB(160, 165, 180)

    local PANEL_W, PANEL_H = 236, 68
    local DRAG_THRESHOLD = 6

    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

    -- التعديلات المحفوظة (تبقى بعد إطفاء التوغل وبعد الموت): [مسار العنصر] = Vector2 (بكسل)
    env.CrypticUIE_Deltas = env.CrypticUIE_Deltas or {}
    local Deltas = env.CrypticUIE_Deltas

    ----------------------------------------------------------------
    -- الحالة
    ----------------------------------------------------------------
    local session = 0
    local conns = {}            -- اتصالات دائمة (إعادة تطبيق التعديلات)
    local editConns = {}        -- اتصالات وضع التعديل
    local live = {}             -- [obj] = { base, last, delta, key, conn, conn2 }
    local editing = false
    local overlay, outlineGui, outlineBox, selLbl = nil, nil, nil, nil
    local selected = nil
    local cycleList, cycleIdx = {}, 0
    local drag = nil
    local toggleObj = nil

    ----------------------------------------------------------------
    -- مسارات العناصر (عشان التعديل يرجع بعد الموت لما اللعبة تعيد بناء الواجهة)
    ----------------------------------------------------------------
    local function pathKey(obj)
        local names = {}
        local cur = obj
        while cur and cur ~= PlayerGui do
            table.insert(names, 1, cur.Name)
            cur = cur.Parent
        end
        if cur ~= PlayerGui then return nil end
        return table.concat(names, "/")
    end

    local function resolveKey(key)
        local cur = PlayerGui
        for name in string.gmatch(key, "[^/]+") do
            cur = cur and cur:FindFirstChild(name)
        end
        if cur and cur ~= PlayerGui and cur:IsA("GuiObject") then return cur end
        return nil
    end

    ----------------------------------------------------------------
    -- تطبيق التعديلات (مع حماية: إذا اللعبة غيّرت مكان العنصر نبني فوق مكانها الجديد)
    ----------------------------------------------------------------
    local function setPos(obj, rec)
        local b = rec.base
        local p = UDim2.new(b.X.Scale, b.X.Offset + rec.delta.X, b.Y.Scale, b.Y.Offset + rec.delta.Y)
        rec.last = p
        obj.Position = p
    end

    local function untrack(obj, restore)
        local rec = live[obj]
        if not rec then return end
        live[obj] = nil
        if rec.conn then rec.conn:Disconnect() end
        if rec.conn2 then rec.conn2:Disconnect() end
        if restore and obj.Parent then
            pcall(function() obj.Position = rec.base end)
        end
    end

    local function track(obj, delta)
        local rec = live[obj]
        if not rec then
            rec = { base = obj.Position, delta = delta, key = pathKey(obj) }
            live[obj] = rec
            rec.conn = obj:GetPropertyChangedSignal("Position"):Connect(function()
                if live[obj] ~= rec then return end
                if obj.Position ~= rec.last then
                    rec.base = obj.Position
                    pcall(setPos, obj, rec)
                end
            end)
            rec.conn2 = obj.AncestryChanged:Connect(function()
                if not obj:IsDescendantOf(PlayerGui) then
                    untrack(obj, false)
                end
            end)
        else
            rec.delta = delta
        end
        pcall(setPos, obj, rec)
        if rec.key then Deltas[rec.key] = delta end
    end

    local function resetObj(obj)
        local rec = live[obj]
        if rec and rec.key then Deltas[rec.key] = nil end
        untrack(obj, true)
    end

    local function resetAll()
        local list = {}
        for obj in pairs(live) do list[#list + 1] = obj end
        for _, obj in ipairs(list) do resetObj(obj) end
        for k in pairs(Deltas) do Deltas[k] = nil end
    end

    local function applyPersisted(prefix)
        for key, delta in pairs(Deltas) do
            if not prefix or string.sub(key, 1, #prefix) == prefix then
                local obj = resolveKey(key)
                if obj and not live[obj] then
                    pcall(track, obj, delta)
                end
            end
        end
    end

    ----------------------------------------------------------------
    -- مكان الواجهة
    ----------------------------------------------------------------
    local parentGetters = {
        function() return gethui and gethui() end,
        function() return game:GetService("CoreGui") end,
        function() return PlayerGui end,
    }

    local function tryParent(obj, getter)
        local ok, parent = pcall(getter)
        if not ok or typeof(parent) ~= "Instance" then return false end
        local ok2 = pcall(function() obj.Parent = parent end)
        return ok2 and obj.Parent == parent
    end

    local function placeGui(sg)
        for _, getter in ipairs(parentGetters) do
            if tryParent(sg, getter) then return true end
        end
        return false
    end

    local function sweepStale()
        local liveId = env.CrypticUIE_Gen
        for _, getter in ipairs(parentGetters) do
            pcall(function()
                local parent = getter()
                if typeof(parent) ~= "Instance" then return end
                for _, child in ipairs(parent:GetChildren()) do
                    if (child.Name == GUI_NAME or child.Name == OUTLINE_NAME) and child:IsA("ScreenGui") then
                        local owner = child:GetAttribute(OWNER_ATTR)
                        if owner ~= nil and owner ~= liveId then child:Destroy() end
                    end
                end
            end)
        end
    end

    local function isPointer(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
    end

    local function viewport()
        local cam = Workspace.CurrentCamera
        return cam and cam.ViewportSize or Vector2.new(800, 600)
    end

    ----------------------------------------------------------------
    -- اختيار العناصر
    ----------------------------------------------------------------
    local function isOursOrCore(o)
        local sg = o:FindFirstAncestorOfClass("ScreenGui")
        if not sg or sg.Parent ~= PlayerGui or not sg.Enabled then return true end
        if string.sub(sg.Name, 1, 7) == "Cryptic" then return true end
        return false
    end

    -- كل العناصر تحت الإصبع (من الأعلى للأسفل)
    local function pick(pos)
        local list = {}
        local vp = viewport()
        local function collect(objs)
            for _, o in ipairs(objs) do
                if o:IsA("GuiObject") and not isOursOrCore(o) then
                    local s = o.AbsoluteSize
                    if not (s.X >= vp.X * 0.9 and s.Y >= vp.Y * 0.9) then -- نتجاهل الخلفيات الكاملة
                        list[#list + 1] = o
                    end
                end
            end
        end
        local ok, objs = pcall(function() return PlayerGui:GetGuiObjectsAtPosition(pos.X, pos.Y) end)
        if ok then collect(objs) end
        if #list == 0 then
            local inset = GuiService:GetGuiInset()
            ok, objs = pcall(function() return PlayerGui:GetGuiObjectsAtPosition(pos.X, pos.Y + inset.Y) end)
            if ok then collect(objs) end
        end
        return list
    end

    -- العناصر داخل ليآوت ما تتحرك بالموضع: نحرك الحاوية بدالها
    local function hasLayout(g)
        for _, c in ipairs(g:GetChildren()) do
            if c:IsA("UIGridStyleLayout") then return true end
        end
        return false
    end

    local function resolveMovable(obj)
        local cur = obj
        for _ = 1, 12 do
            local p = cur.Parent
            if p and p:IsA("GuiObject") and hasLayout(p) then cur = p else break end
        end
        return cur
    end

    local function getScale(obj)
        local s = 1
        local a = obj.Parent
        while a and a ~= PlayerGui do
            local u = a:FindFirstChildOfClass("UIScale")
            if u and u.Scale > 0 then s = s * u.Scale end
            a = a.Parent
        end
        return s
    end

    ----------------------------------------------------------------
    -- وضع التعديل
    ----------------------------------------------------------------
    local function refreshLabel()
        if not selLbl then return end
        if selected then
            selLbl.Text = selected.ClassName .. " · " .. selected.Name
            selLbl.TextColor3 = ACCENT
        else
            selLbl.Text = TT("none")
            selLbl.TextColor3 = DIM
        end
    end

    local function selectObj(obj)
        selected = obj and resolveMovable(obj) or nil
        refreshLabel()
    end

    local function updateOutline()
        if not (outlineBox and outlineGui) then return end
        if selected and selected:IsDescendantOf(PlayerGui) then
            local sg = selected:FindFirstAncestorOfClass("ScreenGui")
            if sg and outlineGui.IgnoreGuiInset ~= sg.IgnoreGuiInset then
                outlineGui.IgnoreGuiInset = sg.IgnoreGuiInset
            end
            local p, s = selected.AbsolutePosition, selected.AbsoluteSize
            outlineBox.Position = UDim2.fromOffset(p.X, p.Y)
            outlineBox.Size = UDim2.fromOffset(math.max(s.X, 8), math.max(s.Y, 8))
            outlineBox.Visible = true
        else
            outlineBox.Visible = false
            if selected then
                selected = nil
                refreshLabel()
            end
        end
    end

    local function indexInList(list, target)
        for i, o in ipairs(list) do
            if o == target or resolveMovable(o) == target then return i end
        end
        return nil
    end

    local exitEdit

    local function syncToggleOff()
        if type(toggleObj) ~= "table" then return end
        for _, name in ipairs({ "SetState", "Set", "SetValue", "SetToggle" }) do
            local fn = toggleObj[name]
            if type(fn) == "function" then
                if pcall(fn, false) then return end
                if pcall(fn, toggleObj, false) then return end
            end
        end
    end

    local function enterEdit()
        if editing or not isCurrent() then return end
        editing = true
        local mySession = session

        overlay = Instance.new("ScreenGui")
        overlay.Name = GUI_NAME
        overlay.ResetOnSpawn = false
        overlay.IgnoreGuiInset = false
        overlay.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        overlay:SetAttribute(OWNER_ATTR, myId)

        outlineGui = Instance.new("ScreenGui")
        outlineGui.Name = OUTLINE_NAME
        outlineGui.ResetOnSpawn = false
        outlineGui.IgnoreGuiInset = false
        outlineGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        outlineGui:SetAttribute(OWNER_ATTR, myId)

        if not placeGui(overlay) or not placeGui(outlineGui) then
            pcall(function() overlay:Destroy() end)
            pcall(function() outlineGui:Destroy() end)
            overlay, outlineGui = nil, nil
            editing = false
            return
        end

        -- فوق واجهة اللعبة، وتحت واجهة الهب
        if overlay.Parent == PlayerGui then
            overlay.DisplayOrder = 2000000
            outlineGui.DisplayOrder = 1999999
        else
            overlay.DisplayOrder = -50
            outlineGui.DisplayOrder = -55
        end

        -- إطار التحديد
        outlineBox = Instance.new("Frame")
        outlineBox.BackgroundColor3 = ACCENT
        outlineBox.BackgroundTransparency = 0.85
        outlineBox.BorderSizePixel = 0
        outlineBox.Visible = false
        outlineBox.Parent = outlineGui
        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 2
        stroke.Color = ACCENT
        stroke.Transparency = 0.1
        stroke.Parent = outlineBox

        -- الماسك: يمسك الضغطات عشان أزرار اللعبة ما تشتغل أثناء التعديل
        local catcher = Instance.new("TextButton")
        catcher.Size = UDim2.fromScale(1, 1)
        catcher.BackgroundTransparency = 1
        catcher.Text = ""
        catcher.AutoButtonColor = false
        catcher.Active = true
        catcher.ZIndex = 1
        catcher.Parent = overlay

        -- اللوحة الصغيرة
        local panel = Instance.new("Frame")
        panel.Size = UDim2.fromOffset(PANEL_W, PANEL_H)
        panel.BackgroundColor3 = PANEL
        panel.BackgroundTransparency = 0.35
        panel.BorderSizePixel = 0
        panel.Active = true
        panel.ZIndex = 10
        panel.Parent = overlay
        Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
        local pStroke = Instance.new("UIStroke", panel)
        pStroke.Thickness = 1
        pStroke.Color = Color3.fromRGB(70, 76, 96)
        pStroke.Transparency = 0.5

        local titleBar = Instance.new("Frame")
        titleBar.Size = UDim2.new(1, 0, 0, 18)
        titleBar.BackgroundTransparency = 1
        titleBar.Active = true
        titleBar.ZIndex = 11
        titleBar.Parent = panel

        local titleLbl = Instance.new("TextLabel")
        titleLbl.Size = UDim2.new(1, -16, 1, 0)
        titleLbl.Position = UDim2.fromOffset(8, 0)
        titleLbl.BackgroundTransparency = 1
        titleLbl.Text = TT("title")
        titleLbl.TextColor3 = DIM
        titleLbl.Font = Enum.Font.GothamMedium
        titleLbl.TextScaled = true
        titleLbl.ZIndex = 11
        titleLbl.Parent = titleBar
        local tl = Instance.new("UITextSizeConstraint", titleLbl)
        tl.MaxTextSize = 10
        tl.MinTextSize = 6

        selLbl = Instance.new("TextLabel")
        selLbl.Size = UDim2.new(1, -16, 0, 16)
        selLbl.Position = UDim2.fromOffset(8, 18)
        selLbl.BackgroundTransparency = 1
        selLbl.Font = Enum.Font.GothamBold
        selLbl.TextSize = 11
        selLbl.TextXAlignment = Enum.TextXAlignment.Left
        selLbl.TextTruncate = Enum.TextTruncate.AtEnd
        selLbl.ZIndex = 11
        selLbl.Parent = panel
        refreshLabel()

        local function makeBtn(text, x, color)
            local b = Instance.new("TextButton")
            b.Size = UDim2.fromOffset(64, 26)
            b.Position = UDim2.fromOffset(x, 37)
            b.BackgroundColor3 = BTN
            b.BackgroundTransparency = 0.3
            b.BorderSizePixel = 0
            b.AutoButtonColor = false
            b.Text = text
            b.TextSize = 16
            b.Font = Enum.Font.GothamBold
            b.TextColor3 = color or TEXT
            b.ZIndex = 11
            b.Parent = panel
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
            return b
        end

        local resetBtn = makeBtn("↺", 14)
        local resetAllBtn = makeBtn("⟲", 86)
        local doneBtn = makeBtn("✔", 158, ACCENT)

        resetBtn.MouseButton1Click:Connect(function()
            if session ~= mySession then return end
            if selected then resetObj(selected) end
        end)
        resetAllBtn.MouseButton1Click:Connect(function()
            if session ~= mySession then return end
            resetAll()
        end)
        doneBtn.MouseButton1Click:Connect(function()
            if session ~= mySession then return end
            exitEdit(true)
        end)

        local function clampPanel(x, y)
            local b = overlay.AbsoluteSize
            if b.X < 50 then b = viewport() end
            return math.clamp(x, 0, math.max(b.X - PANEL_W, 0)), math.clamp(y, 0, math.max(b.Y - PANEL_H, 0))
        end

        do
            local b = overlay.AbsoluteSize
            if b.X < 50 then b = viewport() end
            local x, y = clampPanel(b.X / 2 - PANEL_W / 2, 8)
            panel.Position = UDim2.fromOffset(x, y)
        end

        -- سحب اللوحة من شريط العنوان
        local pdrag = nil
        titleBar.InputBegan:Connect(function(input)
            if session ~= mySession or not isPointer(input) or pdrag then return end
            pdrag = {
                input = input,
                start = Vector2.new(input.Position.X, input.Position.Y),
                pos = Vector2.new(panel.Position.X.Offset, panel.Position.Y.Offset),
            }
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End and pdrag and pdrag.input == input then
                    pdrag = nil
                end
            end)
        end)

        ------------------------------------------------------------
        -- ضغط / سحب العناصر
        ------------------------------------------------------------
        local function finishDrag(input)
            if not drag or drag.input ~= input then return end
            local d = drag
            drag = nil
            if not d.moved and d.cycle and #cycleList > 1 then
                -- ضغطة بدون سحب على عنصر محدد: ننتقل للعنصر اللي تحته
                local current = selected
                for step = 1, #cycleList do
                    local i = ((cycleIdx - 1 + step) % #cycleList) + 1
                    local cand = resolveMovable(cycleList[i])
                    if cand ~= current then
                        cycleIdx = i
                        selectObj(cycleList[i])
                        break
                    end
                end
            end
        end

        catcher.InputBegan:Connect(function(input)
            if session ~= mySession or not editing or not isPointer(input) or drag then return end
            local p = Vector2.new(input.Position.X, input.Position.Y)
            local list = pick(p)

            local idx = selected and indexInList(list, selected) or nil
            local downOnSelected = idx ~= nil
            cycleList = list
            if downOnSelected then
                cycleIdx = idx
            else
                cycleIdx = 1
                selectObj(list[1])
            end

            if selected then
                local rec = live[selected]
                drag = {
                    input = input,
                    start = p,
                    obj = selected,
                    startDelta = rec and rec.delta or Vector2.zero,
                    scale = getScale(selected),
                    moved = false,
                    cycle = downOnSelected,
                }
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        finishDrag(input)
                    end
                end)
            end
        end)

        table.insert(editConns, UIS.InputChanged:Connect(function(input)
            if session ~= mySession then return end

            if pdrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input == pdrag.input) then
                local d = Vector2.new(input.Position.X, input.Position.Y) - pdrag.start
                local x, y = clampPanel(pdrag.pos.X + d.X, pdrag.pos.Y + d.Y)
                panel.Position = UDim2.fromOffset(x, y)
                return
            end

            if drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input == drag.input) then
                local d = Vector2.new(input.Position.X, input.Position.Y) - drag.start
                if not drag.moved and d.Magnitude > DRAG_THRESHOLD then drag.moved = true end
                if drag.moved and drag.obj and drag.obj:IsDescendantOf(PlayerGui) then
                    local obj = drag.obj
                    local rec = live[obj]
                    local prev = rec and rec.delta or Vector2.zero
                    track(obj, drag.startDelta + d / drag.scale)
                    -- ما نخلي العنصر يطلع كله برا الشاشة
                    local c = obj.AbsolutePosition + obj.AbsoluteSize / 2
                    local vp = viewport()
                    if c.X < -40 or c.Y < -40 or c.X > vp.X + 40 or c.Y > vp.Y + 40 then
                        track(obj, prev)
                    end
                end
            end
        end))

        table.insert(editConns, UIS.InputEnded:Connect(function(input)
            if drag and drag.input == input then finishDrag(input) end
        end))

        table.insert(editConns, RunService.RenderStepped:Connect(function()
            if session ~= mySession then return end
            updateOutline()
        end))

        if not env.CrypticUIE_HintShown then
            env.CrypticUIE_HintShown = true
            pcall(function()
                StarterGui:SetCore("SendNotification", {
                    Title = TT("title"),
                    Text = TT("hint"),
                    Duration = 7,
                })
            end)
        end
    end

    exitEdit = function(syncToggle)
        if not editing then return end
        editing = false
        drag = nil
        selected = nil
        cycleList, cycleIdx = {}, 0

        for _, c in ipairs(editConns) do pcall(function() c:Disconnect() end) end
        editConns = {}

        if overlay then pcall(function() overlay:Destroy() end) overlay = nil end
        if outlineGui then pcall(function() outlineGui:Destroy() end) outlineGui = nil end
        outlineBox, selLbl = nil, nil

        if syncToggle then syncToggleOff() end
    end

    ----------------------------------------------------------------
    -- تنظيف كامل (عند إعادة تحميل السكربت): يرجّع كل شي لمكانه الأصلي
    ----------------------------------------------------------------
    local function forceCleanup()
        session += 1
        exitEdit(false)
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        conns = {}
        local list = {}
        for obj in pairs(live) do list[#list + 1] = obj end
        for _, obj in ipairs(list) do untrack(obj, true) end -- التعديلات تبقى محفوظة بالـ Deltas
        sweepStale()
    end

    if type(env.CrypticUIE_Cleanup) == "function" then pcall(env.CrypticUIE_Cleanup) end
    env.CrypticUIE_Cleanup = forceCleanup
    sweepStale()

    ----------------------------------------------------------------
    -- إعادة تطبيق التعديلات المحفوظة (وقت التحميل، وعند إعادة بناء الواجهة بعد الموت)
    ----------------------------------------------------------------
    local mySession = session
    applyPersisted()

    table.insert(conns, PlayerGui.ChildAdded:Connect(function(child)
        if session ~= mySession or not child:IsA("ScreenGui") then return end
        local prefix = child.Name .. "/"
        task.spawn(function()
            for _ = 1, 16 do
                task.wait(0.25)
                if session ~= mySession then return end
                applyPersisted(prefix)
            end
        end)
    end))

    ----------------------------------------------------------------
    -- التوغل
    ----------------------------------------------------------------
    toggleObj = Tab:AddToggle(TT("title"), function(active)
        if not isCurrent() then return end -- زر تابع لنسخة قديمة
        if active then enterEdit() else exitEdit(false) end
    end)
end
