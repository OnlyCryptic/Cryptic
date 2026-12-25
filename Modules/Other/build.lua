-- [[ Cryptic Hub - Building System V4 ]]
return function(Tab, UI)
    local Players, UIS, Run = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("RunService")
    local Http = game:GetService("HttpService")
    local lp = Players.LocalPlayer
    local i18n = getgenv().CrypticI18n

    -- Translations
    local KEYS = {"title","build","ready","saved","place","undo","delete","rotate","cancel","clear","confirm",
        "house","tower","castle","bridge","garden","count","nosave","delhint"}
    local LANG = {
        en = {"Building","Build","Ready","Saved","Place","Undo","Delete","Rotate","Cancel","Clear all","Tap again to confirm","Villa","Tower","Castle","Bridge","Garden","Parts: ","Saving unavailable","Tap your part to delete it"},
        ar = {"البناء","بناء","جاهزة","المحفوظ","ضع","تراجع","حذف","تدوير","إلغاء","مسح الكل","اضغط مرة ثانية للتأكيد","فيلا","برج","قلعة","جسر","حديقة","القطع: ","الحفظ غير متاح","اضغط على قطعتك لحذفها"},
        ru = {"Строительство","Стройка","Готовые","Сохранено","Поставить","Отменить","Удалить","Повернуть","Отмена","Очистить всё","Нажмите ещё раз","Вилла","Башня","Замок","Мост","Сад","Деталей: ","Сохранение недоступно","Нажмите на деталь, чтобы удалить"},
        pt = {"Construção","Construir","Prontos","Salvos","Colocar","Desfazer","Apagar","Girar","Cancelar","Limpar tudo","Toque de novo","Vila","Torre","Castelo","Ponte","Jardim","Peças: ","Não é possível salvar","Toque na sua peça para apagar"},
        es = {"Construcción","Construir","Listos","Guardado","Colocar","Deshacer","Borrar","Girar","Cancelar","Borrar todo","Toca otra vez","Villa","Torre","Castillo","Puente","Jardín","Piezas: ","No se puede guardar","Toca tu pieza para borrarla"},
    }
    if i18n and i18n.Register then
        for lang, values in pairs(LANG) do
            local e = {}
            for i, k in ipairs(KEYS) do e["build4." .. k] = values[i] end
            pcall(i18n.Register, lang, e)
        end
    end
    local function T(key, fallback)
        local v = i18n and i18n.T and i18n.T(key)
        return (v and v ~= key) and v or fallback or key
    end
    local function L(k) return T("build4." .. k, LANG.en[table.find(KEYS, k)]) end

    local ACCENT, BG, BG2 = Color3.fromRGB(0, 220, 140), Color3.fromRGB(16, 17, 22), Color3.fromRGB(30, 32, 40)
    local V, C, M = Vector3.new, Color3.fromRGB, Enum.Material

    -- State
    local folder = Instance.new("Folder"); folder.Name = "CrypticBuild_" .. lp.UserId
    local groups = {} -- each placement is one group, so undo removes a whole building
    local enabled, gui, preview, conn, inputConn, preset = false, nil, nil, nil, nil, nil
    local deleteMode, rot = false, 0
    local cfg = {shape = "block", color = C(163,162,165), mat = M.SmoothPlastic, x = 4, y = 4, z = 4}
    local countLbl

    -- Save: Cryptic/Builds/<PlaceId>.json
    local FILE = "Cryptic/Builds/" .. game.PlaceId .. ".json"
    local canSave = (writefile and readfile and isfile and makefolder and isfolder) and true or false

    local function count()
        local n = 0
        for _, g in ipairs(groups) do n = n + #g end
        if countLbl then countLbl.Text = L("count") .. n .. (canSave and "" or "  ⚠️ " .. L("nosave")) end
    end
    local function save()
        count()
        if not canSave then return end
        local data = {}
        for _, g in ipairs(groups) do
            local out = {}
            for _, p in ipairs(g) do
                table.insert(out, {s = p:GetAttribute("shape"), cf = {p.CFrame:GetComponents()},
                    size = {p.Size.X, p.Size.Y, p.Size.Z}, c = p.Color:ToHex(), m = p.Material.Name, t = p.Transparency})
            end
            table.insert(data, out)
        end
        local ok = pcall(function()
            if not isfolder("Cryptic") then makefolder("Cryptic") end
            if not isfolder("Cryptic/Builds") then makefolder("Cryptic/Builds") end
            writefile(FILE, Http:JSONEncode(data))
        end)
        if not ok then canSave = false; count() end
    end

    -- Parts
    local function make(shape, size, cf, color, mat, trans)
        local class = ({wedge = "WedgePart", corner = "CornerWedgePart", truss = "TrussPart"})[shape] or "Part"
        local p = Instance.new(class)
        if shape == "cylinder" then p.Shape = Enum.PartType.Cylinder elseif shape == "sphere" then p.Shape = Enum.PartType.Ball end
        p.Size, p.CFrame, p.Color, p.Material = size, cf, color, mat
        p.Anchored, p.Transparency = true, trans or 0
        p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
        p:SetAttribute("shape", shape)
        return p
    end

    local function load()
        if not canSave then return end
        local ok, err = pcall(function()
            if not isfile(FILE) then return end
            for _, g in ipairs(Http:JSONDecode(readfile(FILE))) do
                local out = {}
                for _, d in ipairs(g) do
                    local p = make(d.s, V(unpack(d.size)), CFrame.new(unpack(d.cf)), Color3.fromHex(d.c), M[d.m], d.t)
                    p.Parent = folder; table.insert(out, p)
                end
                table.insert(groups, out)
            end
        end)
        if not ok then canSave = false end -- never overwrite a file we could not read
    end

    -- Ready buildings: {shape, size, offset, color, material, yaw, transparency}
    local function design(name)
        local t = {}
        local function add(s, size, pos, col, mat, yaw, tr, roll)
            table.insert(t, {s, size, CFrame.new(pos) * CFrame.Angles(0, math.rad(yaw or 0), math.rad(roll or 0)), col, mat, tr})
        end
        local white, stone, wood, dark, roof = C(240,238,232), C(140,140,145), C(150,105,65), C(45,48,55), C(150,55,45)
        local glass, leaf = C(150,210,255), C(65,140,60)
        if name == "house" then
            add("block", V(26,1,20), V(0,0.5,0), stone, M.Concrete)
            add("block", V(24,10,1), V(0,6,8), white, M.SmoothPlastic)
            for _, x in ipairs({-12, 12}) do
                add("block", V(1,10,17), V(x,6,0), white, M.SmoothPlastic)
                add("block", V(1.2,4,6), V(x,6,0), glass, M.Glass, 0, 0.4)
            end
            for _, x in ipairs({-7.5, 7.5}) do
                add("block", V(9,10,1), V(x,6,-8), white, M.SmoothPlastic)
                add("block", V(5,4,1.2), V(x,6,-8), glass, M.Glass, 0, 0.4)
            end
            add("block", V(6,2,1), V(0,10,-8), white, M.SmoothPlastic)
            add("wedge", V(27,7,10), V(0,14.5,-5), roof, M.Slate)
            add("wedge", V(27,7,10), V(0,14.5,5), roof, M.Slate, 180)
        elseif name == "tower" then
            for f = 0, 3 do
                local y = f * 10
                add("block", V(16,1,16), V(0,y+0.5,0), dark, M.Concrete)
                add("block", V(14,9,14), V(0,y+5.5,0), glass, M.Glass, 0, 0.45)
                for _, x in ipairs({-7,7}) do for _, z in ipairs({-7,7}) do add("block", V(1,9,1), V(x,y+5.5,z), white, M.Metal) end end
            end
            add("block", V(17,1,17), V(0,40.5,0), dark, M.Concrete)
            add("block", V(1,10,1), V(0,46,0), white, M.Metal)
            add("sphere", V(2,2,2), V(0,52,0), C(255,60,60), M.Neon)
        elseif name == "castle" then
            for _, x in ipairs({-18,18}) do for _, z in ipairs({-18,18}) do
                add("cylinder", V(20,8,8), V(x,10,z), stone, M.Cobblestone, 0, 0, 90)
                add("cylinder", V(3,10,10), V(x,21.5,z), dark, M.Slate, 0, 0, 90)
            end end
            add("block", V(30,12,2), V(0,6,18), stone, M.Brick)
            for _, x in ipairs({-18,18}) do add("block", V(2,12,30), V(x,6,0), stone, M.Brick) end
            for _, x in ipairs({-10,10}) do add("block", V(10,12,2), V(x,6,-18), stone, M.Brick) end
            add("block", V(10,3,2), V(0,10.5,-18), stone, M.Brick)
            for x = -12, 12, 6 do for _, z in ipairs({-18,18}) do add("block", V(3,2,2), V(x,13,z), stone, M.Brick) end end
        elseif name == "bridge" then
            add("block", V(10,1,36), V(0,6,0), wood, M.WoodPlanks)
            for _, s in ipairs({-1,1}) do
                add("wedge", V(10,6.5,12), V(0,3.25,s*24), wood, M.WoodPlanks, s == 1 and 180 or 0)
                add("block", V(0.6,0.6,36), V(s*4.7,9.5,0), dark, M.Wood)
                for z = -16, 16, 8 do add("block", V(0.6,3,0.6), V(s*4.7,8,z), dark, M.Wood) end
                add("block", V(8,6,2), V(0,3,s*12), stone, M.Brick)
            end
        else -- garden
            add("block", V(30,0.4,30), V(0,0.2,0), C(90,160,70), M.Grass)
            add("cylinder", V(1,12,12), V(0,0.9,0), stone, M.Marble, 0, 0, 90)
            add("cylinder", V(0.4,10,10), V(0,1.5,0), glass, M.Glass, 0, 0.3, 90)
            add("sphere", V(2,2,2), V(0,3,0), C(80,190,255), M.Neon)
            for _, x in ipairs({-11,11}) do for _, z in ipairs({-11,11}) do
                add("block", V(1.5,6,1.5), V(x,3,z), wood, M.Wood)
                add("sphere", V(7,7,7), V(x,8,z), leaf, M.Grass)
            end end
        end
        return t
    end

    -- Placement
    local function ignoreList() return {lp.Character, preview} end
    local function target()
        local cam = workspace.CurrentCamera
        local rp = RaycastParams.new()
        rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, ignoreList()
        local hit = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 120, rp)
        local pos = hit and hit.Position or cam.CFrame.Position + cam.CFrame.LookVector * 40
        local n = hit and hit.Normal or V(0,1,0)
        local yaw = CFrame.Angles(0, math.rad(rot), 0)
        if not preset then
            local r = yaw:VectorToObjectSpace(n)
            pos = pos + n * ((math.abs(r.X)*cfg.x + math.abs(r.Y)*cfg.y + math.abs(r.Z)*cfg.z) / 2)
        end
        local function snap(v, axis) return math.abs(axis) > 0.5 and v or math.floor(v + 0.5) end
        return CFrame.new(snap(pos.X, n.X), snap(pos.Y, n.Y), snap(pos.Z, n.Z)) * yaw
    end
    local function specs()
        return preset and design(preset) or {{cfg.shape, V(cfg.x, cfg.y, cfg.z), CFrame.new(), cfg.color, cfg.mat, 0}}
    end
    local function refresh()
        if preview then preview:Destroy(); preview = nil end
        if not enabled or deleteMode then return end
        preview = Instance.new("Model")
        for _, d in ipairs(specs()) do
            local p = make(d[1], d[2], d[3], d[4], d[5], 0.6)
            p:SetAttribute("offset", d[3])
            p.CanCollide, p.CanQuery, p.CastShadow = false, false, false
            p.Parent = preview
        end
        preview.Parent = workspace
    end
    local function place()
        if not preview then return end
        local base, group = target(), {}
        for _, d in ipairs(specs()) do
            local p = make(d[1], d[2], base * d[3], d[4], d[5], d[6])
            p.Parent = folder; table.insert(group, p)
        end
        table.insert(groups, group); save()
    end
    local function undo()
        for _, p in ipairs(table.remove(groups) or {}) do p:Destroy() end
        save()
    end
    local function deleteAt(screenPos)
        local ray = workspace.CurrentCamera:ScreenPointToRay(screenPos.X, screenPos.Y)
        local rp = RaycastParams.new()
        rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, {lp.Character}
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 500, rp)
        if not hit then return end
        for gi, g in ipairs(groups) do
            local i = table.find(g, hit.Instance)
            if i then
                table.remove(g, i):Destroy()
                if #g == 0 then table.remove(groups, gi) end
                save(); return
            end
        end
    end

    -- UI
    local function new(class, parent, props)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function round(o, r) new("UICorner", o, {CornerRadius = UDim.new(0, r or 8)}) end
    local function button(parent, text, cb, color)
        local b = new("TextButton", parent, {Text = text, BackgroundColor3 = color or BG2, TextColor3 = Color3.new(1,1,1),
            Font = Enum.Font.GothamBold, TextSize = 12, TextWrapped = true, BorderSizePixel = 0})
        round(b)
        b.Activated:Connect(function() cb(b) end)
        return b
    end

    local function makeGui()
        gui = new("ScreenGui", nil, {Name = "CrypticBuildUI", ResetOnSpawn = false, DisplayOrder = 999})
        pcall(function() gui.Parent = game:GetService("CoreGui") end)
        if not gui.Parent then gui.Parent = lp:WaitForChild("PlayerGui") end

        local win = new("Frame", gui, {Size = UDim2.fromOffset(270, 310), Position = UDim2.new(0, 12, 0.5, -155),
            BackgroundColor3 = BG, BorderSizePixel = 0, Active = true})
        round(win, 14)
        new("UIStroke", win, {Color = ACCENT, Transparency = 0.5})

        local head = new("TextButton", win, {Size = UDim2.new(1, -40, 0, 36), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1,
            Text = "🏗️  " .. L("title"), TextColor3 = ACCENT, Font = Enum.Font.GothamBlack, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left})
        local body = new("Frame", win, {Size = UDim2.new(1, -16, 1, -44), Position = UDim2.fromOffset(8, 38), BackgroundTransparency = 1})
        button(win, "—", function()
            body.Visible = not body.Visible
            win.Size = UDim2.fromOffset(270, body.Visible and 310 or 36)
        end).Size = UDim2.fromOffset(28, 24)
        local mini = win:GetChildren()[#win:GetChildren()]
        mini.Position = UDim2.new(1, -36, 0, 6)

        local drag, from, start
        head.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                drag, from, start = i, i.Position, win.Position
                i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then drag = nil end end)
            end
        end)
        inputConn = UIS.InputChanged:Connect(function(i)
            if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseMovement) then
                local d = i.Position - from
                win.Position = start + UDim2.fromOffset(d.X, d.Y)
            end
        end)

        local pages, tabs = {}, {}
        local function show(n)
            for i, p in ipairs(pages) do p.Visible = i == n; tabs[i].BackgroundColor3 = i == n and C(0,110,70) or BG2 end
        end
        for i, info in ipairs({{"🧱", "build"}, {"🏰", "ready"}, {"💾", "saved"}}) do
            tabs[i] = button(body, info[1] .. " " .. L(info[2]), function() preset = nil; deleteMode = false; show(i); refresh() end)
            tabs[i].Size, tabs[i].Position = UDim2.new(1/3, -3, 0, 28), UDim2.new((i-1)/3, 2, 0, 0)
            pages[i] = new("ScrollingFrame", body, {Size = UDim2.new(1, 0, 1, -74), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1,
                BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y})
            new("UIListLayout", pages[i], {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder})
        end

        local order = 0
        local function grid(page, cols, height)
            order = order + 1
            local f = new("Frame", pages[page], {Size = UDim2.new(1, -5, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order})
            new("UIGridLayout", f, {CellSize = UDim2.new(1/cols, -4, 0, height), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder})
            return f
        end
        local function choices(cols, list, label, pick)
            local f, all = grid(1, cols, 28), {}
            for _, item in ipairs(list) do
                local b = button(f, label(item), function(self)
                    for _, o in ipairs(all) do o.TextColor3 = Color3.new(1,1,1) end
                    self.TextColor3 = ACCENT; pick(item); refresh()
                end)
                table.insert(all, b)
            end
        end

        choices(3, {"block","wedge","corner","cylinder","sphere","truss"},
            function(s) return T("other.build.shape." .. s, s) end, function(s) cfg.shape = s end)
        local colors = grid(1, 6, 26)
        for _, col in ipairs({C(242,243,243), C(163,162,165), C(27,42,53), C(196,40,28), C(234,118,0), C(245,205,48),
            C(39,70,45), C(13,105,172), C(107,50,124), C(255,152,220), C(105,64,40), C(0,200,220)}) do
            button(colors, "", function() cfg.color = col; refresh() end, col)
        end
        local mats = {plastic = M.SmoothPlastic, brick = M.Brick, wood = M.Wood, metal = M.Metal, neon = M.Neon, glass = M.Glass,
            marble = M.Marble, granite = M.Granite, ice = M.Ice, grass = M.Grass, sand = M.Sand, diamond = M.DiamondPlate}
        choices(3, {"plastic","brick","wood","metal","neon","glass","marble","granite","ice","grass","sand","diamond"},
            function(k) return T("other.build.mat." .. k, k) end, function(k) cfg.mat = mats[k] end)
        for _, a in ipairs({{"x", "width"}, {"y", "height"}, {"z", "depth"}}) do
            local f, val = grid(1, 3, 28), nil
            local function change(d)
                cfg[a[1]] = math.clamp(cfg[a[1]] + d, 1, 50)
                val.Text = T("other.build." .. a[2], a[2]) .. ": " .. cfg[a[1]]; refresh()
            end
            button(f, "➖", function() change(-1) end)
            val = button(f, T("other.build." .. a[2], a[2]) .. ": " .. cfg[a[1]], function() end, BG)
            button(f, "➕", function() change(1) end)
        end

        local ready = grid(2, 2, 62)
        for _, d in ipairs({{"🏡","house"}, {"🏙️","tower"}, {"🏰","castle"}, {"🌉","bridge"}, {"⛲","garden"}}) do
            button(ready, d[1] .. "\n" .. L(d[2]), function() preset = d[2]; deleteMode = false; refresh() end)
        end
        button(ready, "❌\n" .. L("cancel"), function() preset = nil; refresh() end)

        countLbl = button(grid(3, 1, 30), "", function() end, BG)
        button(grid(3, 1, 34), "🗑️ " .. L("delete"), function(b)
            deleteMode = not deleteMode
            b.Text = deleteMode and "👆 " .. L("delhint") or "🗑️ " .. L("delete")
            refresh()
        end)
        local armed = 0
        button(grid(3, 1, 34), "💥 " .. L("clear"), function(b)
            if os.clock() - armed > 3 then armed = os.clock(); b.Text = "⚠️ " .. L("confirm"); return end
            armed = 0; b.Text = "💥 " .. L("clear")
            folder:ClearAllChildren(); groups = {}; save()
        end, C(95,30,30))

        for i, a in ipairs({
            {"🔨 " .. L("place"), place, C(0,130,80)},
            {"🔄 " .. L("rotate"), function() rot = (rot + 45) % 360 end},
            {"↩️ " .. L("undo"), undo},
        }) do
            local b = button(body, a[1], a[2], a[3])
            b.Size, b.Position = UDim2.new(1/3, -3, 0, 34), UDim2.new((i-1)/3, 2, 1, -34)
        end
        show(1); count()
    end

    -- Toggle
    local loaded = false
    local function setEnabled(on)
        if on == enabled then return end
        enabled = on
        if on then
            if not loaded then loaded = true; load() end
            folder.Parent = workspace
            makeGui(); refresh()
            conn = Run.RenderStepped:Connect(function()
                if not preview then return end
                local base = target()
                for _, p in ipairs(preview:GetChildren()) do p.CFrame = base * p:GetAttribute("offset") end
            end)
            local tap = UIS.TouchTapInWorld:Connect(function(pos, used) if deleteMode and not used then deleteAt(pos) end end)
            local click = UIS.InputBegan:Connect(function(i, used)
                if deleteMode and not used and i.UserInputType == Enum.UserInputType.MouseButton1 then deleteAt(UIS:GetMouseLocation() - game:GetService("GuiService"):GetGuiInset()) end
            end)
            gui.Destroying:Connect(function() tap:Disconnect(); click:Disconnect() end)
        else
            conn:Disconnect(); inputConn:Disconnect()
            preset, deleteMode, countLbl = nil, false, nil
            refresh()
            gui:Destroy()
            folder.Parent = nil -- hidden, still saved
        end
    end
    Tab:AddToggle("🏗️ " .. L("title"), setEnabled)

    local hub = game:GetService("CoreGui"):FindFirstChild("CrypticHub_V8_Premium")
    if hub then
        hub.AncestryChanged:Connect(function(_, parent) if not parent then setEnabled(false) end end)
    end
end
