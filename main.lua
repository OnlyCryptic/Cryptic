-- [[ Cryptic Hub - Building System V4: one toggle that opens a floating window ]]

return function(Tab, UI)
    local Players    = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UIS        = game:GetService("UserInputService")
    local lp = Players.LocalPlayer
    local getgenv = getgenv or function() return _G end
    local i18n = getgenv().CrypticI18n

    -- ───────── الترجمات الجديدة (الباقي من مفاتيح الهب other.build.*) ─────────
    local KEYS = { "blocks","buildings","lock","confirm","house","villa","castle","tower","pagoda","bridge","cabin","fountain","tip","dtip","count","grid" }
    local L = {
        en="Blocks|Buildings|Lock|Sure?|House|Modern villa|Castle|Watchtower|Pagoda|Bridge|Log cabin|Fountain|Aim with the camera, then press Place|Tap your part to remove it|Placed|Grid step",
        ar="مكعبات|مباني|تثبيت|متأكد؟|بيت|فيلا حديثة|قلعة|برج مراقبة|معبد ياباني|جسر|كوخ خشبي|نافورة|وجّه الكاميرا ثم اضغط وضع|المس القطعة لهدمها|الموضوعة|خطوة الشبكة",
        ru="Блоки|Здания|Фиксация|Точно?|Дом|Вилла|Замок|Вышка|Пагода|Мост|Хижина|Фонтан|Наведите камеру и нажмите «Поставить»|Коснитесь своей детали|Размещено|Шаг сетки",
        pt="Blocos|Construções|Travar|Certeza?|Casa|Vila moderna|Castelo|Torre|Pagode|Ponte|Cabana|Fonte|Aponte a câmera e coloque|Toque na sua peça para remover|Colocados|Passo da grade",
        es="Bloques|Edificios|Fijar|¿Seguro?|Casa|Villa moderna|Castillo|Atalaya|Pagoda|Puente|Cabaña|Fuente|Apunta con la cámara y coloca|Toca tu pieza para quitarla|Colocados|Paso de rejilla",
        fr="Blocs|Bâtiments|Bloquer|Sûr ?|Maison|Villa moderne|Château|Tour de guet|Pagode|Pont|Cabane|Fontaine|Visez avec la caméra puis placez|Touchez votre pièce pour l'enlever|Placés|Pas de grille",
        id="Balok|Bangunan|Kunci|Yakin?|Rumah|Vila modern|Kastil|Menara|Pagoda|Jembatan|Pondok|Air mancur|Arahkan kamera lalu pasang|Ketuk bagianmu untuk menghapus|Terpasang|Langkah grid",
        tr="Bloklar|Yapılar|Sabitle|Emin misin?|Ev|Modern villa|Kale|Gözetleme kulesi|Pagoda|Köprü|Kulübe|Çeşme|Kamerayla nişan al, sonra yerleştir|Kaldırmak için parçana dokun|Yerleştirilen|Izgara adımı",
        hi="ब्लॉक|इमारतें|लॉक|पक्का?|घर|आधुनिक विला|किला|निगरानी टावर|पगोडा|पुल|लकड़ी की झोपड़ी|फव्वारा|कैमरा घुमाएँ, फिर रखें|हटाने के लिए अपना हिस्सा छुएँ|रखे गए|ग्रिड स्टेप",
        de="Blöcke|Gebäude|Fixieren|Sicher?|Haus|Moderne Villa|Burg|Wachturm|Pagode|Brücke|Blockhütte|Brunnen|Mit der Kamera zielen, dann setzen|Eigenes Teil antippen zum Entfernen|Platziert|Rasterschritt",
        uk="Блоки|Будівлі|Зафіксувати|Точно?|Будинок|Вілла|Замок|Вежа|Пагода|Міст|Хатина|Фонтан|Наведіть камеру й поставте|Торкніться своєї деталі|Розміщено|Крок сітки",
        it="Blocchi|Edifici|Blocca|Sicuro?|Casa|Villa moderna|Castello|Torre|Pagoda|Ponte|Baita|Fontana|Punta la camera e piazza|Tocca un tuo pezzo per rimuoverlo|Piazzati|Passo griglia",
        vi="Khối|Công trình|Khóa|Chắc chứ?|Nhà|Biệt thự|Lâu đài|Tháp canh|Chùa|Cầu|Nhà gỗ|Đài phun nước|Hướng camera rồi đặt|Chạm vào khối của bạn để xóa|Đã đặt|Bước lưới",
        th="บล็อก|อาคาร|ล็อก|แน่ใจ?|บ้าน|วิลล่า|ปราสาท|หอสังเกตการณ์|เจดีย์|สะพาน|กระท่อมไม้|น้ำพุ|หันกล้องแล้วกดวาง|แตะชิ้นของคุณเพื่อลบ|วางแล้ว|ระยะกริด",
        zh="方块|建筑|锁定|确定？|房屋|现代别墅|城堡|瞭望塔|宝塔|桥|木屋|喷泉|用镜头瞄准后放置|点击自己的方块拆除|已放置|网格步长",
        ko="블록|건물|고정|확실해요?|집|현대식 빌라|성|망루|탑|다리|통나무집|분수|카메라로 조준 후 설치|내 블록을 눌러 제거|설치됨|격자 간격",
        fil="Mga bloke|Mga gusali|I-lock|Sigurado?|Bahay|Modernong villa|Kastilyo|Tore|Pagoda|Tulay|Kubo|Fountain|Itutok ang camera saka ilagay|I-tap ang iyong piyesa para alisin|Nailagay|Hakbang ng grid",
        ja="ブロック|建物|固定|本当に？|家|モダンな別荘|城|見張り塔|五重塔|橋|ログハウス|噴水|カメラで狙って設置|自分のパーツをタップして削除|設置数|グリッド幅",
        pl="Bloki|Budowle|Zablokuj|Na pewno?|Dom|Nowoczesna willa|Zamek|Wieża|Pagoda|Most|Chata|Fontanna|Wyceluj kamerą i postaw|Dotknij swojej części, by usunąć|Postawione|Skok siatki",
        tw="方塊|建築|鎖定|確定？|房屋|現代別墅|城堡|瞭望塔|寶塔|橋|木屋|噴泉|用鏡頭瞄準後放置|點擊自己的方塊拆除|已放置|網格步長",
        nl="Blokken|Gebouwen|Vastzetten|Zeker?|Huis|Moderne villa|Kasteel|Uitkijktoren|Pagode|Brug|Blokhut|Fontein|Richt met de camera en plaats|Tik op je onderdeel om te slopen|Geplaatst|Rasterstap",
    }
    local EN = {}
    do local n = 0 for s in (L.en .. "|"):gmatch("([^|]*)|") do n = n + 1 EN[KEYS[n]] = s end end
    if i18n and i18n.Register then
        for lang, line in pairs(L) do
            local e, n = {}, 0
            for s in (line .. "|"):gmatch("([^|]*)|") do n = n + 1 e["build4." .. KEYS[n]] = s end
            pcall(i18n.Register, lang, e)
        end
    end
    local function T(k) return (i18n and i18n.T and i18n.T(k)) or k end
    local function W(k) local v = T("build4." .. k) return v ~= "build4." .. k and v or EN[k] end
    local function H(k) return T("other.build." .. k) end

    -- ───────── الحالة ─────────
    if getgenv().CrypticBuildCleanup then pcall(getgenv().CrypticBuildCleanup) end
    local folderName = "CrypticBuild_" .. lp.UserId
    local cfg = { shape = "Part", color = Color3.fromRGB(163,162,165), mat = Enum.Material.SmoothPlastic,
        x = 4, y = 4, z = 4, grid = 2, rot = 0, kind = nil, lock = false, lockCF = nil, demolish = false }
    local history, conns = {}, {}
    local gui, ghost, countLbl, refreshBar
    local function track(c) conns[#conns + 1] = c return c end
    local function folder()
        local f = workspace:FindFirstChild(folderName)
        if not f then f = Instance.new("Folder") f.Name = folderName f.Parent = workspace end
        return f
    end

    -- ───────── مصنع القطع ─────────
    local function mk(parent, class, size, cf, color, mat, alpha)
        local p = Instance.new(class)
        p.Anchored = true p.Size = size p.CFrame = cf
        p.Color = color p.Material = mat or Enum.Material.SmoothPlastic
        p.Transparency = alpha or 0
        p.TopSurface = Enum.SurfaceType.Smooth p.BottomSurface = Enum.SurfaceType.Smooth
        p.Parent = parent
        return p
    end

    -- ───────── المباني الجاهزة (y = أسفل القطعة، الواجهة على -Z) ─────────
    local C = Color3.fromRGB
    local M = Enum.Material
    local WHITE, DARK, STONE, WOOD, BROWN, RED = C(240,240,236), C(45,48,56), C(150,150,155), C(170,120,75), C(105,65,40), C(170,45,45)
    local GLASS, GREEN, WATER, GOLD, SAND = C(150,210,255), C(70,140,70), C(60,170,230), C(240,195,70), C(215,200,165)

    local function kit(model)
        local function b(x, y, z, sx, sy, sz, col, mat, a, class, yaw)
            return mk(model, class or "Part", Vector3.new(sx, sy, sz), CFrame.new(x, y + sy/2, z) * CFrame.Angles(0, math.rad(yaw or 0), 0), col, mat, a)
        end
        -- غرفة مجوفة بباب أمامي ونوافذ
        local function room(y, w, d, h, col, mat, door)
            local hw, hd = w/2 - 0.5, d/2 - 0.5
            if door then
                local side = (w - 5) / 2
                b(-(2.5 + side/2), y, -hd, side, h, 1, col, mat) b(2.5 + side/2, y, -hd, side, h, 1, col, mat)
                b(0, y + 7, -hd, 5, h - 7, 1, col, mat)
            else
                b(0, y, -hd, w, h, 1, col, mat)
            end
            b(0, y, hd, w, h, 1, col, mat)
            b(-hw, y, 0, 1, h, d - 2, col, mat) b(hw, y, 0, 1, h, d - 2, col, mat)
            for _, s in ipairs({ -1, 1 }) do
                b(s * (hw + 0.1), y + 3, 0, 1, 4, 5, GLASS, M.Glass, 0.4)
                b(s * w * 0.3, y + 3, hd + 0.1, 4, 4, 1, GLASS, M.Glass, 0.4)
            end
        end
        -- سقف مائل من وتدين
        local function gable(y, w, d, h, col, mat)
            b(0, y, -d/4, w, h, d/2, col, mat, 0, "WedgePart")
            b(0, y, d/4, w, h, d/2, col, mat, 0, "WedgePart", 180)
        end
        local function tree(x, z)
            b(x, 0, z, 1.5, 6, 1.5, BROWN, M.Wood)
            for i = 0, 2 do b(x, 5 + i * 1.8, z, 7 - i * 2, 2, 7 - i * 2, GREEN, M.Grass) end
        end
        return b, room, gable, tree
    end

    local BUILDS = {
        { key = "house", make = function(m)
            local b, room, gable, tree = kit(m)
            b(0,0,0, 24,1,20, SAND, M.Cobblestone)
            room(1, 20, 16, 11, WHITE, M.SmoothPlastic, true)
            gable(12, 23, 19, 7, RED, M.Brick)
            b(6,14,3, 2.5,7,2.5, STONE, M.Brick)
            b(0,1,-9, 8,0.4,2, WOOD, M.WoodPlanks)
            tree(-15, -4) tree(15, 5)
        end },
        { key = "villa", make = function(m)
            local b, room, _, tree = kit(m)
            b(0,0,0, 40,1,28, C(205,205,200), M.Concrete)
            room(1, 24, 18, 10, WHITE, M.SmoothPlastic, true)
            b(0,11,0, 27,1,21, DARK, M.Concrete)
            b(-4,12,0, 14,8,14, WHITE)
            b(-4,13,-7.1, 11,6,0.4, GLASS, M.Glass, 0.4)
            b(-4,20,0, 17,1,17, DARK, M.Concrete)
            for i = 0, 4 do b(4 + i * 2.1, 12, -10, 0.4, 3, 0.4, DARK, M.Metal) end
            b(8,15,-10, 9,0.4,0.4, DARK, M.Metal)
            b(16,1,0, 6,0.6,16, WATER, M.Glass, 0.3)
            tree(-17, -9) tree(-17, 9)
        end },
        { key = "castle", make = function(m)
            local b = kit(m)
            b(0,0,0, 44,1,44, STONE, M.Cobblestone)
            for _, s in ipairs({ -1, 1 }) do
                b(s*18,1,0, 2,14,32, STONE, M.Brick)
                b(s*12,1,-18, 12,14,2, STONE, M.Brick)
                for i = -12, 12, 6 do b(s*18,15,i, 2,2,3, STONE, M.Brick) end
                for _, t in ipairs({ -1, 1 }) do
                    b(s*18,1,t*18, 8,22,8, STONE, M.Brick)
                    b(s*18,23,t*18, 10,1,10, DARK, M.Slate)
                    for i = 0, 3 do b(s*18,24+i*2,t*18, 8-i*2,2,8-i*2, RED, M.Slate) end
                end
            end
            b(0,1,18, 28,14,2, STONE, M.Brick)
            b(0,11,-18, 12,4,2, STONE, M.Brick)
            for i = -12, 12, 6 do b(i,15,-18, 3,2,2, STONE, M.Brick) b(i,15,18, 3,2,2, STONE, M.Brick) end
            b(-7,1,-19.2, 2,11,0.6, BROWN, M.Wood) b(7,1,-19.2, 2,11,0.6, BROWN, M.Wood)
        end },
        { key = "tower", make = function(m)
            local b = kit(m)
            b(0,0,0, 14,1,14, STONE, M.Cobblestone)
            for _, x in ipairs({ -5, 5 }) do for _, z in ipairs({ -5, 5 }) do
                b(x,1,z, 1.4,26,1.4, BROWN, M.Wood)
                b(x,29,z, 0.8,7,0.8, BROWN, M.Wood)
            end end
            mk(m, "TrussPart", Vector3.new(2,28,2), CFrame.new(0, 15, -7.2), WOOD, M.Wood)
            b(0,27,0, 14,1,14, WOOD, M.WoodPlanks)
            b(0,28,6.6, 14,3,0.6, WOOD, M.Wood) b(-6.6,28,0, 0.6,3,13, WOOD, M.Wood) b(6.6,28,0, 0.6,3,13, WOOD, M.Wood)
            for i = 0, 3 do b(0,36+i*1.5,0, 16-i*4,1.5,16-i*4, RED, M.Slate) end
        end },
        { key = "pagoda", make = function(m)
            local b = kit(m)
            b(0,0,0, 26,2,26, STONE, M.Cobblestone)
            local y = 2
            for i = 0, 2 do
                local w = 18 - i * 4
                b(0,y,0, w-4,8,w-4, WHITE)
                for _, x in ipairs({ -1, 1 }) do for _, z in ipairs({ -1, 1 }) do
                    b(x*(w/2-1.5),y,z*(w/2-1.5), 1.2,8,1.2, RED, M.Wood)
                end end
                b(0,y+1,-(w/2-2)-0.1, 3,5,0.3, BROWN, M.Wood)
                b(0,y+8,0, w+5,1,w+5, DARK, M.Slate)
                b(0,y+9,0, w+1,1,w+1, RED, M.Slate)
                y = y + 10
            end
            b(0,y,0, 1,7,1, GOLD, M.Metal) b(0,y+7,0, 2,2,2, GOLD, M.Neon)
        end },
        { key = "bridge", make = function(m)
            local b = kit(m)
            for i = -6, 6 do
                local y = 6 - (i * i) / 7
                b(0, y, i * 4, 12, 1, 4.2, WOOD, M.WoodPlanks)
                for _, s in ipairs({ -1, 1 }) do
                    b(s*5.6, y+1, i*4, 0.6,3,0.6, BROWN, M.Wood)
                    b(s*5.6, y+4, i*4, 0.8,0.5,4.4, RED, M.Wood)
                end
            end
        end },
        { key = "cabin", make = function(m)
            local b, room, gable, tree = kit(m)
            b(0,0,0, 20,1,18, BROWN, M.WoodPlanks)
            room(1, 16, 12, 10, WOOD, M.Wood, true)
            for _, x in ipairs({ -7.8, 7.8 }) do for _, z in ipairs({ -5.8, 5.8 }) do b(x,1,z, 1.4,10,1.4, BROWN, M.Wood) end end
            gable(11, 19, 16, 6, BROWN, M.WoodPlanks)
            b(5,12,3, 2,7,2, STONE, M.Cobblestone)
            tree(-13, 0) tree(13, -3)
        end },
        { key = "fountain", make = function(m)
            local b = kit(m)
            local function disc(y, d, h, col, mat, a)
                local p = b(0,y,0, d,h,d, col, mat, a)
                Instance.new("CylinderMesh", p)
            end
            disc(0, 22, 1, STONE, M.Marble)
            for i = 0, 15 do
                local a = math.rad(i * 22.5)
                b(math.sin(a)*10, 1, math.cos(a)*10, 4.2,2,1.2, WHITE, M.Marble, 0, "Part", i*22.5)
            end
            disc(1, 19, 1.2, WATER, M.Glass, 0.35)
            disc(1, 3, 7, WHITE, M.Marble) disc(8, 9, 1, WHITE, M.Marble) disc(9, 8, 0.5, WATER, M.Glass, 0.35)
            disc(9, 1.6, 4, WHITE, M.Marble) disc(13, 4, 0.8, WHITE, M.Marble) disc(13.8, 1.2, 3, WATER, M.Neon, 0.4)
        end },
    }

    -- ───────── المعاينة والوضع ─────────
    local function makeModel()
        local m = Instance.new("Model")
        if cfg.kind then
            cfg.kind.make(m)
            m.WorldPivot = CFrame.new()
        else
            local class = (cfg.shape == "WedgePart" or cfg.shape == "CornerWedgePart" or cfg.shape == "TrussPart") and cfg.shape or "Part"
            local size = cfg.shape == "TrussPart" and Vector3.new(2, math.max(2, cfg.y), 2) or Vector3.new(cfg.x, cfg.y, cfg.z)
            local p = mk(m, class, size, CFrame.new(), cfg.color, cfg.mat)
            if cfg.shape == "Cylinder" then Instance.new("CylinderMesh", p)
            elseif cfg.shape == "Sphere" then Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere end
            m.PrimaryPart = p
        end
        return m
    end
    local function killGhost() if ghost then ghost:Destroy() ghost = nil end end
    local function newGhost()
        killGhost()
        if not gui or cfg.demolish then return end
        ghost = makeModel()
        for _, p in ipairs(ghost:GetDescendants()) do
            if p:IsA("BasePart") then
                p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
                p.Transparency = math.max(p.Transparency, 0.5)
            end
        end
        ghost.Parent = workspace
    end

    local function snap(v, g) return math.floor(v / g + 0.5) * g end
    local function aimCF()
        local cam = workspace.CurrentCamera
        local char = lp.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (cam and root) then return nil end
        local look = cam.CFrame.LookVector
        local flat = Vector3.new(look.X, 0, look.Z)
        flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.zAxis
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = { char, ghost }
        local reach = (cam.CFrame.Position - root.Position).Magnitude + (cfg.kind and 70 or 35)
        local hit = workspace:Raycast(cam.CFrame.Position, look * reach, rp)

        if cfg.kind then
            local at = hit and hit.Position or (root.Position + flat * 35)
            if not hit or hit.Normal.Y < 0.7 then
                local down = workspace:Raycast(at + Vector3.new(0, 20, 0) - flat * 2, Vector3.new(0, -300, 0), rp)
                at = down and down.Position or Vector3.new(at.X, root.Position.Y - 3, at.Z)
            end
            local yaw = snap(math.deg(math.atan2(flat.X, flat.Z)), 90) + cfg.rot
            return CFrame.new(snap(at.X, 1), at.Y, snap(at.Z, 1)) * CFrame.Angles(0, math.rad(yaw), 0)
        end

        local turned = cfg.rot % 180 ~= 0
        local sx, sy, sz = turned and cfg.z or cfg.x, cfg.y, turned and cfg.x or cfg.z
        if cfg.shape == "TrussPart" then sx, sz, sy = 2, 2, math.max(2, sy) end
        local pos
        if hit then
            local n = hit.Normal
            pos = hit.Position + n * (math.abs(n.X)*sx/2 + math.abs(n.Y)*sy/2 + math.abs(n.Z)*sz/2)
            -- نثبّت على الشبكة فقط المحاور الموازية للسطح عشان تلتصق القطع بدون فراغ
            pos = Vector3.new(
                math.abs(n.X) > 0.9 and pos.X or snap(pos.X, cfg.grid),
                math.abs(n.Y) > 0.9 and pos.Y or snap(pos.Y - sy/2, cfg.grid) + sy/2,
                math.abs(n.Z) > 0.9 and pos.Z or snap(pos.Z, cfg.grid))
        else
            pos = root.Position + look * 18
            pos = Vector3.new(snap(pos.X, cfg.grid), snap(pos.Y, cfg.grid), snap(pos.Z, cfg.grid))
        end
        return CFrame.new(pos) * CFrame.Angles(0, math.rad(cfg.rot), 0)
    end
    local function currentCF()
        if cfg.lock and cfg.lockCF then return cfg.lockCF end
        return aimCF()
    end

    local function updateCount()
        local n = 0
        for _, m in ipairs(folder():GetChildren()) do if m:FindFirstChildWhichIsA("BasePart") then n = n + 1 end end
        if countLbl then countLbl.Text = W("count") .. ": " .. n end
    end
    local function place()
        if cfg.demolish then cfg.demolish = false newGhost() refreshBar() return end
        local cf = currentCF()
        if not cf then return end
        local m = makeModel()
        m:PivotTo(cf)
        m.Parent = folder()
        history[#history + 1] = m
        updateCount()
    end
    local function undo()
        while #history > 0 do
            local m = table.remove(history)
            if m.Parent and m:FindFirstChildWhichIsA("BasePart") then m:Destroy() break end
        end
        updateCount()
    end
    local function nudge(dx, dy, dz)
        local cam = workspace.CurrentCamera
        cfg.lockCF = currentCF()
        if not cfg.lockCF then return end
        cfg.lock = true
        local yaw = math.rad(snap(math.deg(math.atan2(-cam.CFrame.LookVector.X, -cam.CFrame.LookVector.Z)), 90))
        local move = CFrame.Angles(0, yaw, 0):VectorToWorldSpace(Vector3.new(dx, dy, dz)) * cfg.grid
        cfg.lockCF = cfg.lockCF + move
        refreshBar()
    end

    -- ───────── الواجهة ─────────
    local BG, BG2, BG3, TXT, ACC, BAD = C(17,19,26), C(28,31,42), C(42,46,62), C(235,238,245), C(0,215,145), C(230,75,85)
    local function make(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function round(o, r) make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) return o end
    local function button(parent, text, x, y, w, h, cb, col)
        local b = round(make("TextButton", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h),
            BackgroundColor3 = col or BG3, BorderSizePixel = 0, Text = text, TextColor3 = TXT,
            Font = Enum.Font.GothamBold, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd }, parent))
        b.Activated:Connect(function() cb(b) end)
        return b
    end
    local function label(parent, text, x, y, w, h, size)
        return make("TextLabel", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1,
            Text = text, TextColor3 = TXT, Font = Enum.Font.GothamMedium, TextSize = size or 10,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, parent)
    end

    local function destroyAll()
        for _, c in ipairs(conns) do c:Disconnect() end
        table.clear(conns)
        killGhost()
        if gui then gui:Destroy() gui = nil end
        cfg.demolish, cfg.lock, cfg.lockCF, countLbl = false, false, nil, nil
    end

    local function buildWindow()
        destroyAll()
        gui = make("ScreenGui", { Name = "CrypticBuild", ResetOnSpawn = false, DisplayOrder = 30, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
        if not pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end) then gui.Parent = lp.PlayerGui end

        local W_, H_ = 290, 330
        local win = round(make("Frame", { Position = UDim2.fromOffset(12, 50), Size = UDim2.fromOffset(W_, H_),
            BackgroundColor3 = BG, BorderSizePixel = 0, Active = true }, gui), 12)
        make("UIStroke", { Color = ACC, Thickness = 1.4, Transparency = 0.35 }, win)
        local vp = workspace.CurrentCamera.ViewportSize
        make("UIScale", { Scale = math.clamp((vp.Y - 70) / H_, 0.6, 1) }, win)

        local head = make("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, Active = true }, win)
        label(head, "🏗️  " .. H("build_mode"), 10, 0, 140, 32, 12).Font = Enum.Font.GothamBlack
        countLbl = label(head, "", 154, 0, 96, 32, 10)
        local body = make("Frame", { Position = UDim2.fromOffset(0, 32), Size = UDim2.fromOffset(W_, H_ - 32), BackgroundTransparency = 1 }, win)
        button(head, "—", 256, 4, 28, 24, function()
            body.Visible = not body.Visible
            win.Size = UDim2.fromOffset(W_, body.Visible and H_ or 32)
        end)

        local drag, from, start
        head.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
                drag, from, start = i, i.Position, win.Position
            end
        end)
        track(UIS.InputChanged:Connect(function(i)
            if drag and (i == drag or (drag.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement)) then
                local d = i.Position - from
                win.Position = UDim2.fromOffset(start.X.Offset + d.X, start.Y.Offset + d.Y)
            end
        end))
        track(UIS.InputEnded:Connect(function(i)
            if drag and (i == drag or i.UserInputType == Enum.UserInputType.MouseButton1) then drag = nil end
        end))

        local function page(visible)
            local s = make("ScrollingFrame", { Position = UDim2.fromOffset(8, 30), Size = UDim2.fromOffset(274, 154), BackgroundTransparency = 1,
                BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, Visible = visible }, body)
            return s
        end
        local blocks, builds = page(true), page(false)
        local tabA, tabB
        local cards = {}
        local function showTab(isBuild)
            blocks.Visible, builds.Visible = not isBuild, isBuild
            tabA.BackgroundColor3 = isBuild and BG2 or ACC
            tabB.BackgroundColor3 = isBuild and ACC or BG2
            if not isBuild then cfg.kind = nil
            elseif not cfg.kind then cfg.kind = BUILDS[1] cards[1]:FindFirstChildOfClass("UIStroke").Enabled = true end
            cfg.lock = false cfg.demolish = false
            newGhost() refreshBar()
        end
        tabA = button(body, "🧱 " .. W("blocks"), 8, 0, 135, 25, function() showTab(false) end)
        tabB = button(body, "🏠 " .. W("buildings"), 147, 0, 135, 25, function() showTab(true) end)

        -- صفحة المكعبات
        local shapes = { { "Part", "block", "🟦" }, { "WedgePart", "wedge", "📐" }, { "CornerWedgePart", "corner", "🔺" },
            { "Cylinder", "cylinder", "🛢️" }, { "Sphere", "sphere", "⚪" }, { "TrussPart", "truss", "🪜" } }
        local shapeBtns = {}
        for i, s in ipairs(shapes) do
            shapeBtns[i] = button(blocks, s[3] .. " " .. H("shape." .. s[2]), ((i-1)%3)*90, math.floor((i-1)/3)*29, 87, 26, function(b)
                cfg.shape = s[1]
                for _, o in ipairs(shapeBtns) do o.TextColor3 = TXT end
                b.TextColor3 = ACC newGhost()
            end, BG2)
            if cfg.shape == s[1] then shapeBtns[i].TextColor3 = ACC end
        end
        local colors = { C(242,243,243), C(163,162,165), C(27,42,53), C(196,40,28), C(234,118,0), C(245,205,48), C(39,110,60),
            C(13,105,172), C(107,50,124), C(255,152,220), C(105,64,40), C(0,200,220), C(175,221,255), C(0,220,120) }
        local marks = {}
        for i, col in ipairs(colors) do
            local b = button(blocks, "", ((i-1)%7)*38.5, 62 + math.floor((i-1)/7)*27, 34, 23, function(b)
                cfg.color = col
                for _, m in ipairs(marks) do m.Enabled = false end
                b:FindFirstChildOfClass("UIStroke").Enabled = true newGhost()
            end, col)
            marks[i] = make("UIStroke", { Color = ACC, Thickness = 2.5, Enabled = cfg.color == col, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
        end
        local mats = { { M.SmoothPlastic, "plastic" }, { M.Brick, "brick" }, { M.Wood, "wood" }, { M.Metal, "metal" }, { M.Neon, "neon" },
            { M.Glass, "glass" }, { M.Marble, "marble" }, { M.Granite, "granite" }, { M.Ice, "ice" }, { M.Grass, "grass" },
            { M.Sand, "sand" }, { M.DiamondPlate, "diamond" } }
        local function matName()
            for i, v in ipairs(mats) do if v[1] == cfg.mat then return "🎨 " .. H("material") .. ":  ‹ " .. H("mat." .. v[2]) .. " ›", i end end
        end
        button(blocks, (matName()), 0, 118, 267, 26, function(b)
            local _, i = matName()
            cfg.mat = mats[(i % #mats) + 1][1]
            b.Text = (matName()) newGhost()
        end, BG2)
        local function stepper(y, title, key, step, lo, hi)
            local row = round(make("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(267, 27), BackgroundColor3 = BG2, BorderSizePixel = 0 }, blocks))
            label(row, title, 8, 0, 130, 27)
            local val
            local function set(d) cfg[key] = math.clamp(cfg[key] + d, lo, hi) val.Text = tostring(cfg[key]) newGhost() end
            button(row, "−", 150, 3, 34, 21, function() set(-step) end)
            val = label(row, tostring(cfg[key]), 184, 0, 44, 27, 12)
            val.TextXAlignment = Enum.TextXAlignment.Center
            button(row, "+", 228, 3, 34, 21, function() set(step) end)
        end
        stepper(148, "↔️ " .. H("width"), "x", 1, 1, 50)
        stepper(178, "↕️ " .. H("height"), "y", 1, 1, 50)
        stepper(208, "↗️ " .. H("depth"), "z", 1, 1, 50)
        stepper(238, "#️⃣ " .. W("grid"), "grid", 1, 1, 8)
        blocks.CanvasSize = UDim2.fromOffset(0, 268)

        -- صفحة المباني: صورة 3D مصغرة لكل مبنى
        for i, def in ipairs(BUILDS) do
            local card = button(builds, "", ((i-1)%2)*135, math.floor((i-1)/2)*96, 131, 92, function(b)
                cfg.kind, cfg.lock, cfg.demolish = def, false, false
                for _, o in ipairs(cards) do o:FindFirstChildOfClass("UIStroke").Enabled = false end
                b:FindFirstChildOfClass("UIStroke").Enabled = true
                newGhost() refreshBar()
            end, BG2)
            make("UIStroke", { Color = ACC, Thickness = 2, Enabled = cfg.kind == def, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, card)
            cards[i] = card
            local view = make("ViewportFrame", { Position = UDim2.fromOffset(4, 3), Size = UDim2.fromOffset(123, 68), BackgroundTransparency = 1,
                Ambient = C(160,160,170), LightColor = C(255,250,235), LightDirection = Vector3.new(-1,-2,1), Active = false }, card)
            local m = Instance.new("Model")
            def.make(m) m.Parent = view
            local cf, size = m:GetBoundingBox()
            local cam = make("Camera", { FieldOfView = 30 }, view)
            local dist = size.Magnitude * 1.55
            cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0.7, 0.55, -1).Unit * dist, cf.Position)
            view.CurrentCamera = cam
            label(card, W(def.key), 4, 72, 123, 17).TextXAlignment = Enum.TextXAlignment.Center
        end
        builds.CanvasSize = UDim2.fromOffset(0, math.ceil(#BUILDS / 2) * 96)

        -- أزرار التحكم الثابتة
        local arrows = { { "◀", -1,0,0 }, { "▲", 0,0,-1 }, { "▼", 0,0,1 }, { "▶", 1,0,0 }, { "⤒", 0,1,0 }, { "⤓", 0,-1,0 } }
        for i, a in ipairs(arrows) do
            button(body, a[1], 8 + (i-1)*39, 188, 36, 23, function() nudge(a[2], a[3], a[4]) end, BG2)
        end
        local lockBtn = button(body, "📌", 242, 188, 40, 23, function()
            cfg.lockCF = currentCF()
            cfg.lock = not cfg.lock and cfg.lockCF ~= nil
            refreshBar()
        end, BG2)
        local placeBtn = button(body, "🔨  " .. H("place"), 8, 215, 182, 34, place, ACC)
        placeBtn.TextSize = 13
        button(body, "🔄 " .. H("rotate"), 194, 215, 88, 34, function()
            cfg.rot = (cfg.rot + 90) % 360
            if cfg.lock and cfg.lockCF then cfg.lockCF = cfg.lockCF * CFrame.Angles(0, math.rad(90), 0) end
        end)
        local demoBtn
        button(body, "↩️ " .. H("undo"), 8, 253, 88, 26, undo)
        demoBtn = button(body, "⛏️ " .. H("demolish"), 100, 253, 90, 26, function()
            cfg.demolish = not cfg.demolish
            newGhost() refreshBar()
        end)
        local armed = false
        button(body, "🗑️ " .. H("clear_all"), 194, 253, 88, 26, function(b)
            if not armed then
                armed = true b.Text = "⚠️ " .. W("confirm")
                task.delay(3, function() armed = false if b.Parent then b.Text = "🗑️ " .. H("clear_all") end end)
                return
            end
            armed = false b.Text = "🗑️ " .. H("clear_all")
            folder():ClearAllChildren() table.clear(history) updateCount()
        end)
        local hint = label(body, "", 8, 280, 274, 16, 9)
        hint.TextXAlignment = Enum.TextXAlignment.Center

        refreshBar = function()
            demoBtn.BackgroundColor3 = cfg.demolish and BAD or BG3
            lockBtn.BackgroundColor3 = cfg.lock and ACC or BG2
            lockBtn.Text = cfg.lock and "🔒" or "📌"
            hint.Text = cfg.demolish and W("dtip") or (cfg.lock and ("🔒 " .. W("lock")) or W("tip"))
        end
        showTab(cfg.kind ~= nil)
        updateCount()

        track(RunService.RenderStepped:Connect(function()
            if ghost then
                local cf = currentCF()
                if cf then ghost:PivotTo(cf) end
            end
        end))

        -- الهدم: لمسة قصيرة فقط (سحب الكاميرا ما يهدم)
        local taps = {}
        local function isTap(i) return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 end
        track(UIS.InputBegan:Connect(function(i, gp)
            if not gp and cfg.demolish and isTap(i) then taps[i] = { i.Position, os.clock() } end
        end))
        track(UIS.InputEnded:Connect(function(i)
            local t = taps[i]
            taps[i] = nil
            if not (t and cfg.demolish) or (i.Position - t[1]).Magnitude > 10 or os.clock() - t[2] > 0.4 then return end
            local ray = workspace.CurrentCamera:ScreenPointToRay(i.Position.X, i.Position.Y)
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Include
            rp.FilterDescendantsInstances = { folder() }
            local hit = workspace:Raycast(ray.Origin, ray.Direction * 500, rp)
            if hit then hit.Instance:Destroy() updateCount() end
        end))
    end

    getgenv().CrypticBuildCleanup = destroyAll

    -- إغلاق الهب يمسح كل شي (مثل النسخة القديمة)
    local hub = game:GetService("CoreGui"):FindFirstChild("CrypticHub_V8_Premium")
    if hub then
        hub.AncestryChanged:Connect(function(_, parent)
            if not parent then destroyAll() folder():Destroy() end
        end)
    end

    -- ═══════════ التوغل الوحيد في الهب ═══════════
    Tab:AddToggle(H("build_mode"), function(on)
        if on then
            local ok, err = pcall(buildWindow)
            if not ok then warn("[CrypticBuild] " .. tostring(err)) destroyAll() end
        else
            destroyAll()
        end
    end)
end
