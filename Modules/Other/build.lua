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
        if countLbl then countLbl.Text = "📦 " .. n end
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

    -- ───────── الواجهة (نفس ستايل نافذة Aim Bot) ─────────
    local WHITE_, DARK_, ACCENT = C(255,255,255), C(14,14,22), C(130,110,255)
    local ON, OFF, BAD = C(70,220,130), C(90,90,105), C(215,70,80)
    local panel, chip, dragInput, dragTarget, dragFrom, posFrom, moved
    local panelPos, chipPos
    local function make(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function round(o, r) make("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) return o end
    local function label(parent, text, x, y, w, h, size)
        return make("TextLabel", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1,
            Text = text, TextColor3 = WHITE_, Font = Enum.Font.GothamMedium, TextSize = size or 11,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, parent)
    end
    local function button(parent, text, x, y, w, h, col, alpha)
        return round(make("TextButton", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), AutoButtonColor = false,
            BorderSizePixel = 0, BackgroundColor3 = col or WHITE_, BackgroundTransparency = alpha or (col and 0.3 or 0.92),
            Text = text, TextColor3 = WHITE_, Font = Enum.Font.GothamBold, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd }, parent))
    end
    -- فقط الإصبع اللي ضغط يحرك النافذة؛ والسحب ما يعتبر ضغطة
    local function draggable(handle, target)
        handle.InputBegan:Connect(function(i)
            if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            if dragInput and dragInput.UserInputState ~= Enum.UserInputState.End then return end
            dragInput, dragTarget, dragFrom, moved = i, target, i.Position, false
            posFrom = Vector2.new(target.Position.X.Offset, target.Position.Y.Offset)
        end)
    end
    local function press(b, fn)
        draggable(b, panel)
        b.Activated:Connect(function() if not moved then fn() end end)
        return b
    end
    local function clampTo(o, p)
        local v, s = gui.AbsoluteSize, o.AbsoluteSize
        return Vector2.new(math.clamp(p.X, 4, math.max(4, v.X - s.X - 4)), math.clamp(p.Y, 4, math.max(4, v.Y - s.Y - 4)))
    end

    local function destroyAll()
        for _, c in ipairs(conns) do c:Disconnect() end
        table.clear(conns)
        killGhost()
        if gui then gui:Destroy() gui = nil end
        panel, chip, dragInput, countLbl = nil, nil, nil, nil
        cfg.demolish, cfg.lock, cfg.lockCF = false, false, nil
    end

    local function buildWindow()
        destroyAll()
        local pg = lp:WaitForChild("PlayerGui")
        local old = pg:FindFirstChild("CrypticBuild")
        if old then old:Destroy() end
        gui = make("ScreenGui", { Name = "CrypticBuild", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 19 }, pg)

        local PW, PH, IN = 224, 248, 212
        panel = round(make("Frame", { Size = UDim2.fromOffset(PW, PH), BackgroundColor3 = DARK_, BackgroundTransparency = 0.25,
            BorderSizePixel = 0, Active = true }, gui), 12)
        make("UIStroke", { Color = ACCENT, Transparency = 0.5 }, panel)
        local scale = make("UIScale", {}, panel)
        local function placeWindow()
            if not gui or gui.AbsoluteSize.X < 50 then return end
            panelPos = clampTo(panel, panelPos or Vector2.new(gui.AbsoluteSize.X - 270, 40))
            panel.Position = UDim2.fromOffset(panelPos.X, panelPos.Y)
        end
        local function fit()
            if not gui then return end
            local v = gui.AbsoluteSize
            if v.Y > 50 then scale.Scale = math.min((v.X - 8) / PW, (v.Y - 8) / PH, v.Y > 650 and 1.3 or 1) end
            task.defer(placeWindow)
        end
        draggable(panel, panel)

        local head = button(panel, "", 5, 4, PW - 40, 26, nil, 1)
        label(head, "🏗️ " .. H("build_mode") .. "  ≡", 6, 0, 130, 26, 13)
        countLbl = label(head, "", 136, 0, 46, 26, 9)
        draggable(head, panel)
        local close = button(panel, "X", PW - 33, 5, 28, 24)
        chip = button(gui, "🏗️", 0, 0, 36, 36, DARK_, 0.25)
        chip.TextSize, chip.Visible = 18, false
        make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = ACCENT, Transparency = 0.3 }, chip)
        draggable(chip, chip)
        close.Activated:Connect(function()
            chipPos = chipPos or panelPos + Vector2.new(PW - 36, 0)
            panel.Visible, chip.Visible = false, true
            chip.Position = UDim2.fromOffset(chipPos.X, chipPos.Y)
        end)
        chip.Activated:Connect(function()
            if moved then return end
            panel.Visible, chip.Visible = true, false
            placeWindow()
        end)

        local hint = label(panel, "", 8, 222, IN - 4, 23, 9)
        hint.TextColor3, hint.TextWrapped = C(255,205,100), true

        local pages = {}
        local function page(name)
            local f = make("Frame", { Position = UDim2.fromOffset(6, 32), Size = UDim2.fromOffset(IN, 188), BackgroundTransparency = 1, Visible = false }, panel)
            pages[name] = f
            return f
        end
        local function open(name) for n, f in pairs(pages) do f.Visible = n == name end end
        local main, sizes, palette, houses = page("main"), page("sizes"), page("colors"), page("houses")

        -- صف مثل Aim Bot: أيقونة + عنوان + كبسولة القيمة
        local function row(y, ico, title, fn)
            local b = button(main, "", 0, y, IN, 26)
            label(b, ico, 7, 0, 18, 26, 13)
            label(b, title, 29, 0, 95, 26)
            local pill = label(b, "", IN - 80, 3, 77, 20, 10)
            pill.TextXAlignment, pill.BackgroundTransparency, pill.BackgroundColor3 = Enum.TextXAlignment.Center, 0.45, OFF
            round(pill)
            press(b, fn)
            return pill
        end
        local function back(parent) press(button(parent, "◀", 0, 0, IN, 22, ACCENT, 0.7), function() open("main") end) end

        local shapes = { { "Part", "block" }, { "WedgePart", "wedge" }, { "CornerWedgePart", "corner" },
            { "Cylinder", "cylinder" }, { "Sphere", "sphere" }, { "TrussPart", "truss" } }
        local mats = { { M.SmoothPlastic, "plastic" }, { M.Brick, "brick" }, { M.Wood, "wood" }, { M.Metal, "metal" }, { M.Neon, "neon" },
            { M.Glass, "glass" }, { M.Marble, "marble" }, { M.Granite, "granite" }, { M.Ice, "ice" }, { M.Grass, "grass" },
            { M.Sand, "sand" }, { M.DiamondPlate, "diamond" } }
        local function indexOf(list, v) for i, e in ipairs(list) do if e[1] == v then return i end end return 1 end

        local placeBtn = press(button(main, "🔨  " .. H("place"), 0, 0, IN, 30, C(45,170,100), 0.1), place)
        placeBtn.TextSize = 14
        local shapePill, colorPill, matPill
        local function paintRows()
            shapePill.Text = cfg.kind and W(cfg.kind.key) or H("shape." .. shapes[indexOf(shapes, cfg.shape)][2])
            colorPill.BackgroundColor3, colorPill.BackgroundTransparency = cfg.color, 0
            matPill.Text = H("mat." .. mats[indexOf(mats, cfg.mat)][2])
        end
        -- أي تعديل على المكعب يرجعنا من المبنى الجاهز للمكعب
        local function useBlock() cfg.kind, cfg.demolish = nil, false newGhost() paintRows() refreshBar() end
        shapePill = row(34, "🧊", H("shape"), function()
            if not cfg.kind then cfg.shape = shapes[(indexOf(shapes, cfg.shape) % #shapes) + 1][1] end
            useBlock()
        end)
        colorPill = row(62, "🎨", H("color"), function() open("colors") end)
        matPill = row(90, "🧱", H("material"), function() cfg.mat = mats[(indexOf(mats, cfg.mat) % #mats) + 1][1] useBlock() end)

        press(button(main, "🔄 " .. H("rotate"), 0, 118, 69, 26), function()
            cfg.rot = (cfg.rot + 90) % 360
            if cfg.lock and cfg.lockCF then cfg.lockCF = cfg.lockCF * CFrame.Angles(0, math.rad(90), 0) end
        end)
        press(button(main, "↩️ " .. H("undo"), 71, 118, 69, 26), undo)
        local demoBtn = press(button(main, "⛏️ " .. H("demolish"), 142, 118, 70, 26), function()
            cfg.demolish = not cfg.demolish
            newGhost() refreshBar()
        end)
        press(button(main, "📏 " .. H("size"), 0, 148, 105, 24, ACCENT, 0.7), function() open("sizes") end)
        press(button(main, "🏠 " .. W("buildings"), 107, 148, 105, 24, ACCENT, 0.7), function() open("houses") end)

        -- صفحة المقاس والتحريك
        back(sizes)
        local function stepper(y, title, key, lo, hi)
            local f = round(make("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(IN, 26), BackgroundColor3 = WHITE_,
                BackgroundTransparency = 0.92, BorderSizePixel = 0 }, sizes))
            label(f, title, 8, 0, 110, 26)
            local val = label(f, tostring(cfg[key]), IN - 54, 0, 28, 26)
            val.TextXAlignment = Enum.TextXAlignment.Center
            for _, d in ipairs({ { "−", IN - 80, -1 }, { "+", IN - 25, 1 } }) do
                local b = press(button(f, d[1], d[2], 3, 23, 20, ACCENT, 0.4), function()
                    cfg[key] = math.clamp(cfg[key] + d[3], lo, hi) val.Text = tostring(cfg[key]) useBlock()
                end)
                b.TextSize = 16
            end
        end
        stepper(26, "↔️ " .. H("width"), "x", 1, 50)
        stepper(54, "↕️ " .. H("height"), "y", 1, 50)
        stepper(82, "↗️ " .. H("depth"), "z", 1, 50)
        stepper(110, "#️⃣ " .. W("grid"), "grid", 1, 8)
        for i, a in ipairs({ { "◀", -1,0,0 }, { "▲", 0,0,-1 }, { "▼", 0,0,1 }, { "▶", 1,0,0 }, { "⬆️", 0,1,0 }, { "⬇️", 0,-1,0 } }) do
            press(button(sizes, a[1], (i-1)*30.5, 138, 28, 23), function() nudge(a[2], a[3], a[4]) end)
        end
        local lockBtn = press(button(sizes, "📌", 184, 138, 28, 23), function()
            cfg.lockCF = currentCF()
            cfg.lock = not cfg.lock and cfg.lockCF ~= nil
            refreshBar()
        end)
        local armed = false
        local clearBtn
        clearBtn = press(button(sizes, "🗑️ " .. H("clear_all"), 0, 164, IN, 23, BAD, 0.5), function()
            if not armed then
                armed = true clearBtn.Text = "⚠️ " .. W("confirm")
                task.delay(3, function() armed = false if clearBtn.Parent then clearBtn.Text = "🗑️ " .. H("clear_all") end end)
                return
            end
            armed = false clearBtn.Text = "🗑️ " .. H("clear_all")
            folder():ClearAllChildren() table.clear(history) updateCount()
        end)

        -- صفحة الألوان
        back(palette)
        local colors = { C(242,243,243), C(163,162,165), C(27,42,53), C(196,40,28), C(234,118,0), C(245,205,48), C(39,110,60),
            C(13,105,172), C(107,50,124), C(255,152,220), C(105,64,40), C(0,200,220), C(175,221,255), C(0,220,120), C(255,0,0), C(0,0,0) }
        for i, col in ipairs(colors) do
            press(button(palette, "", ((i-1)%4)*54, 28 + math.floor((i-1)/4)*40, 50, 36, col, 0), function()
                cfg.color = col useBlock() open("main")
            end)
        end

        -- صفحة المباني: صورة 3D لكل مبنى
        back(houses)
        local list = make("ScrollingFrame", { Position = UDim2.fromOffset(0, 26), Size = UDim2.fromOffset(IN, 162), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 3, Active = true, CanvasSize = UDim2.fromOffset(0, math.ceil(#BUILDS / 2) * 82),
            ScrollingDirection = Enum.ScrollingDirection.Y }, houses)
        for i, def in ipairs(BUILDS) do
            local card = button(list, "", ((i-1)%2)*105, math.floor((i-1)/2)*82, 101, 78)
            local view = make("ViewportFrame", { Position = UDim2.fromOffset(3, 2), Size = UDim2.fromOffset(95, 58), BackgroundTransparency = 1,
                Ambient = C(160,160,170), LightColor = C(255,250,235), LightDirection = Vector3.new(-1,-2,1), Active = false }, card)
            local m = Instance.new("Model")
            def.make(m) m.Parent = view
            local cf, size = m:GetBoundingBox()
            local cam = make("Camera", { FieldOfView = 30 }, view)
            cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0.7, 0.55, -1).Unit * size.Magnitude * 1.55, cf.Position)
            view.CurrentCamera = cam
            label(card, W(def.key), 3, 60, 95, 16, 10).TextXAlignment = Enum.TextXAlignment.Center
            -- بدون سحب النافذة هنا عشان القائمة تتمرر
            card.Activated:Connect(function()
                cfg.kind, cfg.lock, cfg.demolish = def, false, false
                newGhost() paintRows() refreshBar() open("main")
            end)
        end

        refreshBar = function()
            demoBtn.BackgroundColor3, demoBtn.BackgroundTransparency = cfg.demolish and BAD or WHITE_, cfg.demolish and 0.2 or 0.92
            lockBtn.BackgroundColor3, lockBtn.BackgroundTransparency = cfg.lock and ON or WHITE_, cfg.lock and 0.4 or 0.92
            lockBtn.Text = cfg.lock and "🔒" or "📌"
            hint.Text = cfg.demolish and W("dtip") or (cfg.lock and ("🔒 " .. W("lock")) or W("tip"))
        end

        open("main")
        paintRows() refreshBar() updateCount() newGhost()

        track(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
        track(UIS.InputChanged:Connect(function(i)
            local d = dragInput
            if not d or not dragTarget then return end
            local mouse = d.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement
            if i ~= d and not mouse then return end
            local delta = i.Position - dragFrom
            if delta.Magnitude > 8 then moved = true end
            if not moved then return end
            local p = clampTo(dragTarget, posFrom + Vector2.new(delta.X, delta.Y))
            if dragTarget == chip then chipPos = p else panelPos = p end
            dragTarget.Position = UDim2.fromOffset(p.X, p.Y)
        end))
        track(UIS.InputEnded:Connect(function(i) if i == dragInput then dragInput = nil end end))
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
        task.delay(0.1, fit)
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
