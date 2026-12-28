-- [[ Cryptic Hub - 1v1 Duel | Modules/Core/duel.lua | يتحمل تلقائياً ]]
local env = (getgenv and getgenv()) or {}

----------------------------------------------------------------
-- الإعدادات
----------------------------------------------------------------
local FIREBASE_URL = "https://hiidkkd-default-rtdb.firebaseio.com" -- رابط القاعدة (بدون / بالآخر)
local OWNER_ID = 3875086037
local WIN_KILLS = 5

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Http = game:GetService("HttpService")
local Debris = game:GetService("Debris")
local Tween = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer
local IS_OWNER = LP.UserId == OWNER_ID
local JOB = game.JobId ~= "" and game.JobId or "studio"

if type(env.CrypticDuel_Stop) == "function" then pcall(env.CrypticDuel_Stop) end

local request = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
if not request or FIREBASE_URL:find("YOUR%-PROJECT") then
    if IS_OWNER then warn("Cryptic Duel: set FIREBASE_URL / executor has no request()") end
    return true
end

----------------------------------------------------------------
-- اللغات (21)
----------------------------------------------------------------
local KEYS = {"title","invite","accept","decline","challenge","none","wait","declined","noresp","cancel","leave","win","lose","reload","zoom","fight","left"}
local RAW = {
    en="1v1 Duel|%s wants to challenge you 1v1|Accept|Decline|Challenge|No script users here yet|Waiting for reply...|Challenge declined|No reply|Cancel|Leave|YOU WIN!|YOU LOST|Reload|Zoom|FIGHT!|Opponent left",
    ar="تحدي 1v1|يرغب %s في تحديك 1v1|قبول|رفض|تحدي|ما في مستخدمين للسكربت هنا حالياً|بانتظار الرد...|رفض التحدي|ما رد|إلغاء|انسحاب|فزت!|خسرت|تلقيم|تقريب|قاتل!|خصمك طلع",
    ru="Дуэль 1v1|%s вызывает вас на 1v1|Принять|Отклонить|Вызвать|Пока нет пользователей скрипта|Ждём ответа...|Вызов отклонён|Нет ответа|Отмена|Выйти|ПОБЕДА!|ПОРАЖЕНИЕ|Перезарядка|Прицел|В БОЙ!|Соперник вышел",
    pt="Duelo 1v1|%s quer te desafiar 1v1|Aceitar|Recusar|Desafiar|Nenhum usuário do script aqui|Aguardando resposta...|Desafio recusado|Sem resposta|Cancelar|Sair|VOCÊ VENCEU!|VOCÊ PERDEU|Recarregar|Zoom|LUTEM!|O oponente saiu",
    es="Duelo 1v1|%s quiere retarte 1v1|Aceptar|Rechazar|Retar|Aún no hay usuarios del script|Esperando respuesta...|Reto rechazado|Sin respuesta|Cancelar|Salir|¡GANASTE!|PERDISTE|Recargar|Zoom|¡PELEA!|El rival se fue",
    fr="Duel 1v1|%s veut vous défier en 1v1|Accepter|Refuser|Défier|Aucun utilisateur du script ici|En attente...|Défi refusé|Pas de réponse|Annuler|Quitter|VICTOIRE !|DÉFAITE|Recharger|Zoom|COMBAT !|L'adversaire est parti",
    id="Duel 1v1|%s ingin menantangmu 1v1|Terima|Tolak|Tantang|Belum ada pengguna script|Menunggu jawaban...|Tantangan ditolak|Tidak dijawab|Batal|Keluar|KAMU MENANG!|KAMU KALAH|Isi ulang|Zoom|MULAI!|Lawan keluar",
    fil="1v1 Duel|Hinahamon ka ni %s sa 1v1|Tanggapin|Tanggihan|Hamunin|Wala pang gumagamit ng script|Naghihintay ng sagot...|Tinanggihan|Walang sagot|Kanselahin|Umalis|PANALO KA!|TALO KA|Magkarga|Zoom|LABAN!|Umalis ang kalaban",
    tr="1v1 Düello|%s sana 1v1 meydan okuyor|Kabul et|Reddet|Meydan oku|Burada script kullanıcısı yok|Yanıt bekleniyor...|Reddedildi|Yanıt yok|İptal|Ayrıl|KAZANDIN!|KAYBETTİN|Doldur|Yakınlaştır|SAVAŞ!|Rakip ayrıldı",
    hi="1v1 द्वंद्व|%s आपको 1v1 की चुनौती देना चाहता है|स्वीकार|अस्वीकार|चुनौती|यहाँ कोई स्क्रिप्ट यूज़र नहीं|जवाब का इंतज़ार...|चुनौती अस्वीकार|कोई जवाब नहीं|रद्द|छोड़ें|आप जीते!|आप हारे|रीलोड|ज़ूम|लड़ो!|विरोधी चला गया",
    de="1v1 Duell|%s fordert dich zum 1v1 heraus|Annehmen|Ablehnen|Herausfordern|Noch keine Skript-Nutzer hier|Warte auf Antwort...|Abgelehnt|Keine Antwort|Abbrechen|Verlassen|GEWONNEN!|VERLOREN|Nachladen|Zoom|KÄMPFT!|Gegner ist weg",
    nl="1v1 Duel|%s daagt je uit voor 1v1|Accepteren|Weigeren|Uitdagen|Nog geen scriptgebruikers hier|Wachten op antwoord...|Geweigerd|Geen antwoord|Annuleren|Verlaten|GEWONNEN!|VERLOREN|Herladen|Zoom|VECHT!|Tegenstander is weg",
    pl="Pojedynek 1v1|%s wyzywa cię na 1v1|Przyjmij|Odrzuć|Wyzwij|Brak użytkowników skryptu|Czekanie na odpowiedź...|Odrzucono|Brak odpowiedzi|Anuluj|Wyjdź|WYGRANA!|PRZEGRANA|Przeładuj|Zoom|WALKA!|Przeciwnik wyszedł",
    uk="Дуель 1v1|%s викликає вас на 1v1|Прийняти|Відхилити|Викликати|Тут ще немає користувачів скрипта|Чекаємо відповіді...|Відхилено|Немає відповіді|Скасувати|Вийти|ПЕРЕМОГА!|ПОРАЗКА|Перезарядка|Приціл|БІЙ!|Суперник вийшов",
    it="Duello 1v1|%s vuole sfidarti 1v1|Accetta|Rifiuta|Sfida|Nessun utente dello script qui|In attesa di risposta...|Sfida rifiutata|Nessuna risposta|Annulla|Esci|HAI VINTO!|HAI PERSO|Ricarica|Zoom|COMBATTI!|L'avversario è uscito",
    vi="Đấu 1v1|%s muốn thách đấu bạn 1v1|Đồng ý|Từ chối|Thách đấu|Chưa có người dùng script|Đang chờ trả lời...|Bị từ chối|Không trả lời|Hủy|Rời|BẠN THẮNG!|BẠN THUA|Nạp đạn|Thu phóng|CHIẾN!|Đối thủ đã rời",
    th="ดวล 1v1|%s ต้องการท้าคุณ 1v1|ยอมรับ|ปฏิเสธ|ท้าดวล|ยังไม่มีผู้ใช้สคริปต์ที่นี่|รอคำตอบ...|ถูกปฏิเสธ|ไม่มีคำตอบ|ยกเลิก|ออก|คุณชนะ!|คุณแพ้|บรรจุ|ซูม|สู้!|คู่ต่อสู้ออกแล้ว",
    zh="1v1 对决|%s 想和你 1v1 单挑|接受|拒绝|挑战|这里暂无脚本用户|等待回应...|挑战被拒绝|无回应|取消|退出|你赢了！|你输了|换弹|瞄准|开战！|对手已离开",
    tw="1v1 對決|%s 想和你 1v1 單挑|接受|拒絕|挑戰|這裡暫無腳本使用者|等待回應...|挑戰被拒絕|無回應|取消|離開|你贏了！|你輸了|換彈|瞄準|開戰！|對手已離開",
    ko="1v1 대결|%s님이 1v1 대결을 신청했습니다|수락|거절|도전|여기에 스크립트 사용자가 없습니다|응답 대기 중...|거절됨|응답 없음|취소|나가기|승리!|패배|재장전|확대|대결!|상대가 나갔습니다",
    ja="1v1 決闘|%sがあなたに1v1を挑んでいます|受ける|断る|挑戦|スクリプト利用者はまだいません|返事を待っています...|断られました|返事なし|キャンセル|退出|勝利！|敗北|リロード|ズーム|ファイト！|相手が退出しました",
}
local L = {}
for code, line in pairs(RAW) do
    local t, i = {}, 0
    for s in line:gmatch("[^|]+") do i += 1 t[KEYS[i]] = s end
    L[code] = t
end
local function lang()
    local c = "en"
    local i = env.CrypticI18n
    if i and i.Get then pcall(function() c = tostring(i.Get()):lower() end) end
    return c
end
local function TT(k)
    local c = lang()
    return (L[c] or L[c:sub(1, 2)] or L.en)[k] or L.en[k]
end

----------------------------------------------------------------
-- أدوات
----------------------------------------------------------------
local V3, CF, ANG, RGB = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB
local GLOW, PANEL, WHITE, RED = RGB(0, 255, 150), RGB(16, 18, 26), RGB(235, 238, 245), RGB(190, 45, 55)
local alive = true
local rootConns = {}
local function now() return Workspace:GetServerTimeNow() end

local function db(method, path, body)
    local ok, res = pcall(request, {Url = FIREBASE_URL .. "/cduel/" .. path .. ".json", Method = method,
        Headers = {["Content-Type"] = "application/json"}, Body = body and Http:JSONEncode(body) or nil})
    if not ok then return false, nil, tostring(res) end
    if type(res) ~= "table" then return false, nil, "no response" end
    local code = tonumber(res.StatusCode or res.Status or res.status_code) or (res.Success and 200) or 0
    if code < 200 or code >= 300 then return false, nil, code end
    local good, data = pcall(Http.JSONDecode, Http, res.Body)
    return true, good and data or nil
end

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function round(o, r) new("UICorner", {CornerRadius = UDim.new(0, r or 10)}, o) end
local function label(parent, text, size, pos, ts)
    return new("TextLabel", {BackgroundTransparency = 1, Text = text, Size = size, Position = pos,
        TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = ts or 13, TextWrapped = true}, parent)
end
local function button(parent, text, size, pos, color, fn)
    local b = new("TextButton", {Text = text, Size = size, Position = pos, BackgroundColor3 = color or PANEL,
        TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 13, TextWrapped = true}, parent)
    round(b, 8)
    if fn then b.Activated:Connect(fn) end
    return b
end
local function screen(name, order)
    local sg = new("ScreenGui", {Name = name, ResetOnSpawn = false, DisplayOrder = order,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, nil)
    local ok = pcall(function() sg.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not ok or not sg.Parent then sg.Parent = LP:WaitForChild("PlayerGui") end
    return sg
end
local GOLD, CARD, SUB = RGB(247, 205, 96), RGB(52, 39, 62), RGB(180, 170, 195)
local function skin(f, r) -- خلفية متدرجة وإطار
    f.BackgroundColor3 = Color3.new(1, 1, 1)
    round(f, r or 16)
    new("UIGradient", {Color = ColorSequence.new(RGB(18, 14, 30), RGB(54, 32, 58)), Rotation = 60}, f)
    new("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.78}, f)
end

local function thumb(id) return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" end

local ICON_BASE = "https://raw.githubusercontent.com/OnlyCryptic/tools/main/icons/duel_"
local IconCache = {}
local function addIcon(parent, name, scale, color, onReady)
    local img = new("ImageLabel", {Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(scale, scale), BackgroundTransparency = 1, ImageColor3 = color or WHITE,
        ScaleType = Enum.ScaleType.Fit, ZIndex = parent.ZIndex + 1}, parent)
    local getasset = getcustomasset or getsynasset
    if not (getasset and writefile and isfile) then return img end
    task.spawn(function()
        local ok, asset = pcall(function()
            if IconCache[name] then return IconCache[name] end
            if makefolder and isfolder then
                if not isfolder("Cryptic") then makefolder("Cryptic") end
                if not isfolder("Cryptic/duel") then makefolder("Cryptic/duel") end
            end
            local file = "Cryptic/duel/" .. name .. ".png"
            if not isfile(file) then
                local data = game:HttpGet(ICON_BASE .. name .. ".png")
                assert(data:sub(2, 4) == "PNG", "not an image")
                writefile(file, data)
            end
            return getasset(file)
        end)
        if ok and asset then
            IconCache[name] = asset
            img.Image = asset
            if onReady then pcall(onReady) end
        end
    end)
    return img
end

local SND = { -- تقدر تبدلها بـ rbxassetid://
    shot = "rbxasset://sounds/swordslash.wav", click = "rbxasset://sounds/clickfast.wav",
    reload = "rbxasset://sounds/switch.wav", hit = "rbxasset://sounds/electronicpingshort.wav",
    hurt = "rbxasset://sounds/uuhhh.mp3",
}
local function play(id, vol, speed, parent)
    local s = new("Sound", {SoundId = id, Volume = vol, PlaybackSpeed = speed,
        RollOffMaxDistance = 250, RollOffMinDistance = 20}, parent or Workspace.CurrentCamera)
    s:Play()
    Debris:AddItem(s, 3)
end

----------------------------------------------------------------
-- اتصال فوري (WebSocket) مع بديل REST
----------------------------------------------------------------
local function openLink(id, oppId, mine, onData)
    local myPath = "l/" .. id .. "/" .. LP.UserId
    local opPath = "l/" .. id .. "/" .. oppId
    local link = {live = false, dirty = true, closed = false}
    local ws, rid, lastSend, lastPing, sending, frames, buffer = nil, 0, 0, os.clock(), false, 0, ""
    local cache = nil
    local host = FIREBASE_URL:match("^https://([^/]+)")
    local ns = host:match("^([^%.]+)")
    local connect = (WebSocket and WebSocket.connect) or (syn and syn.websocket and syn.websocket.connect)
        or (websocket and websocket.connect)

    local function command(action, body)
        rid += 1
        return pcall(function() ws:Send(Http:JSONEncode({t = "d", d = {r = rid, a = action, b = body}})) end)
    end

    local function handle(raw)
        local ok, msg = pcall(Http.JSONDecode, Http, raw)
        if not ok or type(msg) ~= "table" or type(msg.d) ~= "table" then return end
        local d = msg.d
        if msg.t == "c" then
            if d.t == "h" then
                link.live = true
                command("q", {p = "/cduel/" .. opPath, h = ""})
                link.dirty = true
            elseif d.t == "r" then
                host = d.d
                link.redirect = true
            end
        elseif (d.a == "d" or d.a == "m") and type(d.b) == "table" then
            local path = tostring(d.b.p):gsub("^/", "")
            local base = "cduel/" .. opPath
            local value = d.b.d
            if path == base then
                if d.a == "m" and cache and type(value) == "table" then
                    for k, v in pairs(value) do cache[k] = v end
                else
                    cache = type(value) == "table" and value or nil
                end
            elseif path:sub(1, #base + 1) == base .. "/" and cache then
                cache[path:sub(#base + 2)] = value
            end
            if cache and cache.deaths then onData(cache) end
        end
    end

    local function open()
        local ok, sock = pcall(connect, "wss://" .. host .. "/.ws?v=5&ns=" .. ns)
        if not ok or not sock then return end
        if link.closed then pcall(function() sock:Close() end) return end
        ws = sock
        sock.OnMessage:Connect(function(raw)
            if ws ~= sock then return end
            if frames == 0 and tonumber(raw) then frames, buffer = tonumber(raw), "" return end
            if frames > 0 then
                buffer ..= raw
                frames -= 1
                if frames > 0 then return end
                raw = buffer
            end
            handle(raw)
            if link.redirect then
                link.redirect = false
                ws = nil
                pcall(function() sock:Close() end)
                task.spawn(open)
            end
        end)
        sock.OnClose:Connect(function()
            if ws == sock then ws, link.live = nil, false end
        end)
    end
    if connect then task.spawn(open) end

    local function send()
        link.dirty, lastSend = false, os.clock()
        mine.t = now()
        if link.live then
            if command("p", {p = "/cduel/" .. myPath, d = mine}) then return end
            link.live = false
        end
        if sending then link.dirty = true return end
        sending = true
        task.spawn(function()
            db("PUT", myPath, mine)
            sending = false
        end)
    end

    local beat = RunService.Heartbeat:Connect(function()
        local t = os.clock()
        if (link.dirty and t - lastSend > 0.06) or t - lastSend > 1 then send() end
        if link.live and t - lastPing > 40 then
            lastPing = t
            pcall(function() ws:Send("0") end)
        end
    end)

    task.spawn(function() -- بديل REST لو المشغل ما يدعم WebSocket
        task.wait(connect and 2.5 or 0)
        while not link.closed do
            if not link.live then
                local ok, data = db("GET", opPath)
                if link.closed then break end
                if ok and type(data) == "table" and data.deaths then onData(data) end
                task.wait(0.05)
            else
                task.wait(0.5)
            end
        end
    end)

    function link.close()
        if link.closed then return end
        link.closed = true
        beat:Disconnect()
        if link.live then send() else
            mine.t = now()
            task.spawn(db, "PUT", myPath, mine) -- آخر تحديث للخصم
        end
        task.delay(1, function() if ws then pcall(function() ws:Close() end) end end)
    end
    return link
end

----------------------------------------------------------------
-- الأسلحة
----------------------------------------------------------------
local WEAPONS = {
    pistol  = {name = "Pistol",  dmg = 14, delay = 0.35, mag = 12, pellets = 1, spread = 0.012, len = 1.3, pitch = 1.7,  color = RGB(150, 155, 170)},
    rifle   = {name = "Rifle",   dmg = 11, delay = 0.12, mag = 30, pellets = 1, spread = 0.022, len = 2.6, pitch = 1.35, color = RGB(230, 150, 40), auto = true},
    shotgun = {name = "Shotgun", dmg = 9,  delay = 0.9,  mag = 6,  pellets = 8, spread = 0.07,  len = 2.8, pitch = 0.65, color = RGB(150, 85, 50)},
    sniper  = {name = "Sniper",  dmg = 62, delay = 1.3,  mag = 5,  pellets = 1, spread = 0.002, len = 3.8, pitch = 0.5,  color = RGB(0, 190, 255)},
}

local function part(parent, size, cf, color, mat)
    local p = Instance.new("Part")
    p.Anchored, p.Size, p.CFrame, p.Color = true, size, cf, color
    p.Material = mat or Enum.Material.SmoothPlastic
    p.Parent = parent
    return p
end

local function buildGun(parent, id)
    local w = WEAPONS[id]
    local m = new("Model", {Name = id}, parent)
    local DARK, BLACK, WOOD = RGB(52, 55, 62), RGB(22, 23, 27), RGB(128, 82, 46)
    local function p(size, cf, color, mat) return part(m, size, cf, color, mat or Enum.Material.Metal) end
    local n = w.len
    local main = p(V3(0.36, 0.5, n), CF(), DARK)
    p(V3(0.38, 0.16, n * 0.8), CF(0, 0.3, -n * 0.05), BLACK)                       -- غطاء علوي
    p(V3(0.18, 0.18, n * 0.6), CF(0, 0.12, -n * 0.78), BLACK)                      -- سبطانة
    p(V3(0.28, 0.28, 0.3), CF(0, 0.12, -n * 1.08), DARK)                           -- فوهة
    p(V3(0.3, 0.8, 0.34), CF(0, -0.55, n * 0.25) * ANG(-0.28, 0, 0), BLACK)        -- مقبض
    p(V3(0.08, 0.14, 0.12), CF(0, 0.45, -n * 0.4), BLACK)                          -- منظار أمامي
    p(V3(0.39, 0.1, n * 0.45), CF(0, 0.02, -n * 0.1), w.color, Enum.Material.SmoothPlastic)
    if id == "rifle" then
        p(V3(0.28, 0.9, 0.42), CF(0, -0.6, -n * 0.14) * ANG(0.35, 0, 0), w.color)  -- مخزن
        p(V3(0.4, 0.36, n * 0.3), CF(0, -0.05, -n * 0.55), WOOD, Enum.Material.Wood)
    elseif id == "shotgun" then
        p(V3(0.2, 0.2, n * 0.55), CF(0, -0.14, -n * 0.75), DARK)
        p(V3(0.44, 0.4, n * 0.25), CF(0, -0.14, -n * 0.6), WOOD, Enum.Material.Wood)
    elseif id == "sniper" then
        p(V3(0.32, 0.32, 1.3), CF(0, 0.68, 0), BLACK)
        p(V3(0.36, 0.36, 0.08), CF(0, 0.68, -0.68), w.color, Enum.Material.Neon)
        p(V3(0.14, 0.3, 0.14), CF(0, 0.45, 0.3), DARK)
    end
    if id ~= "pistol" then
        p(V3(0.3, 0.42, 0.9), CF(0, -0.08, n * 0.68), id == "sniper" and DARK or WOOD)
        p(V3(0.34, 0.66, 0.2), CF(0, -0.18, n * 0.68 + 0.5), BLACK)
    end
    for _, x in ipairs(m:GetChildren()) do x.CanCollide, x.CanQuery = false, false end
    m.PrimaryPart = main
    return m
end

----------------------------------------------------------------
-- المباراة
----------------------------------------------------------------
local CENTER = V3(0, 7000, 0)
local PICKS = { -- نفس الأماكن عند الاثنين
    {"rifle", -22, 0}, {"rifle", 22, 0}, {"shotgun", 0, -14}, {"shotgun", 0, 14},
    {"sniper", 0, 0}, {"med", -34, 18}, {"med", 34, -18},
}
local match = nil
local Mat = Enum.Material

local function buildArena(folder)
    local function box(size, x, y, z, color, mat, rot)
        return part(folder, size, CF(CENTER + V3(x, y, z)) * ANG(0, math.rad(rot or 0), 0), color, mat)
    end
    box(V3(96, 4, 96), 0, -2, 0, RGB(168, 154, 126), Mat.Sand)
    box(V3(16, 0.1, 96), 0, 0.05, 0, RGB(120, 112, 100), Mat.Cobblestone)
    for _, g in ipairs({{-28,-30,22},{30,28,24},{-30,26,18},{28,-30,20}}) do
        box(V3(g[3], 0.12, g[3]), g[1], 0.06, g[2], RGB(96, 130, 66), Mat.Grass, g[1])
    end
    for i = 0, 3 do -- سور خرساني
        local r = ANG(0, math.pi / 2 * i, 0)
        part(folder, V3(96, 16, 3), CF(CENTER) * r * CF(0, 8, -48), RGB(150, 146, 138), Mat.Concrete)
        part(folder, V3(97, 1.2, 4), CF(CENTER) * r * CF(0, 16.5, -48), RGB(90, 84, 76), Mat.Concrete)
        for x = -36, 36, 18 do
            part(folder, V3(2, 17, 4), CF(CENTER) * r * CF(x, 8.5, -48), RGB(108, 102, 94), Mat.Concrete)
        end
    end
    local function container(x, z, color, rot)
        local base = CF(CENTER + V3(x, 3.5, z)) * ANG(0, math.rad(rot), 0)
        part(folder, V3(15, 7, 6), base, color, Mat.Metal)
        for dx = -6, 6, 2 do
            part(folder, V3(0.5, 6.4, 6.3), base * CF(dx, 0, 0), color:Lerp(RGB(0, 0, 0), 0.22), Mat.Metal)
        end
        part(folder, V3(15.3, 0.5, 6.4), base * CF(0, 3.6, 0), color:Lerp(RGB(0, 0, 0), 0.4), Mat.Metal)
    end
    container(-15, -24, RGB(170, 62, 48), 0)
    container(15, 24, RGB(46, 98, 150), 0)
    container(-35, -6, RGB(196, 142, 40), 90)
    container(35, 6, RGB(64, 124, 82), 90)
    for _, s in ipairs({{-12,8},{12,-8},{9,30},{-9,-30}}) do -- أكياس رمل
        for row = 0, 2 do
            for k = -1, (row == 2 and 0 or 1) do
                box(V3(2.8, 1.1, 1.8), s[1] + k * 2.9 + (row == 2 and 1.45 or 0), 0.55 + row * 1.05, s[2],
                    RGB(214, 194, 146):Lerp(RGB(180, 160, 118), (row + k) % 2), Mat.Sand)
            end
        end
    end
    for _, c in ipairs({{27,-12,4},{-27,12,4},{6,6,3},{-6,-6,3},{22,38,4},{-22,-38,4}}) do
        local s = c[3]
        box(V3(s, s, s), c[1], s / 2, c[2], RGB(150, 108, 62), Mat.WoodPlanks, c[1] * 3)
    end
    for _, b in ipairs({{-24,-14},{-21,-15},{24,14},{21,15},{38,-36},{-38,36}}) do
        local drum = box(V3(4, 2.6, 2.6), b[1], 2, b[2], RGB(150, 70, 40), Mat.CorrodedMetal)
        drum.Shape = Enum.PartType.Cylinder
        drum.CFrame = CF(drum.Position) * ANG(0, 0, math.pi / 2)
    end
    for _, t in ipairs({{-40,-40},{40,40},{-42,20},{42,-20}}) do -- أشجار
        box(V3(1.6, 11, 1.6), t[1], 5.5, t[2], RGB(104, 74, 48), Mat.Wood)
        for k = 0, 2 do
            local leaf = box(V3(8 - k * 1.6, 8 - k * 1.6, 8 - k * 1.6), t[1], 11 + k * 2.4, t[2], RGB(70, 118 + k * 10, 52), Mat.Grass)
            leaf.Shape, leaf.CanCollide = Enum.PartType.Ball, false
        end
    end
end

local function mood(restore) -- إضاءة الغروب (عندك فقط) وترجع بعد القتال
    local Lighting = game:GetService("Lighting")
    local want = {ClockTime = 15.6, Brightness = 2.4, Ambient = RGB(110, 108, 118), OutdoorAmbient = RGB(150, 148, 150),
        ExposureCompensation = 0.1, FogStart = 200, FogEnd = 1200, FogColor = RGB(232, 170, 130), GlobalShadows = true}
    for k, v in pairs(want) do
        local old = Lighting[k]
        Lighting[k] = v
        table.insert(restore, function() Lighting[k] = old end)
    end
    for _, x in ipairs(Lighting:GetChildren()) do
        if x:IsA("Atmosphere") then
            x.Parent = nil
            table.insert(restore, function() x.Parent = Lighting end)
        elseif x:IsA("PostEffect") and x.Enabled then
            x.Enabled = false
            table.insert(restore, function() x.Enabled = true end)
        end
    end
    for _, fx in ipairs({
        new("ColorCorrectionEffect", {Saturation = 0.18, Contrast = 0.12, TintColor = RGB(255, 250, 242)}, Lighting),
        new("BloomEffect", {Intensity = 0.5, Size = 20, Threshold = 1.3}, Lighting),
        new("SunRaysEffect", {Intensity = 0.08, Spread = 0.7}, Lighting),
    }) do
        table.insert(restore, function() fx:Destroy() end)
    end
end

local function decorate(folder)
    local function at(size, cf, color, mat)
        return part(folder, size, CF(CENTER) * cf, color, mat)
    end
    local function glow(p, color, range)
        new("PointLight", {Color = color, Range = range, Brightness = 2}, p)
    end
    for _, c in ipairs({{-43, -43}, {43, -43}, {-43, 43}, {43, 43}}) do -- أعمدة إنارة
        at(V3(0.8, 18, 0.8), CF(c[1], 9, c[2]), RGB(40, 40, 46), Mat.Metal)
        glow(at(V3(2.4, 0.8, 2.4), CF(c[1], 18.4, c[2]), RGB(255, 214, 150), Mat.Neon), RGB(255, 200, 130), 45)
    end
    for _, side in ipairs({-1, 1}) do
        local team = side == -1 and RGB(70, 150, 255) or RGB(255, 80, 70)
        for _, x in ipairs({-10, 10}) do -- أعلام الفريقين
            at(V3(0.4, 12, 0.4), CF(x, 6, 46 * side), RGB(210, 210, 215), Mat.Metal)
            at(V3(4, 2.4, 0.15), CF(x + 2.2, 10.6, 46 * side), team, Mat.Fabric)
        end
        local ring = at(V3(0.15, 11, 11), CF(0, 0.1, 40 * side) * ANG(0, 0, math.pi / 2), team, Mat.Neon)
        ring.Shape, ring.Transparency, ring.CanCollide, ring.CanQuery = Enum.PartType.Cylinder, 0.65, false, false
        local tx = 41 * side -- برج مراقبة
        for _, o in ipairs({{-3, -3}, {3, -3}, {-3, 3}, {3, 3}}) do
            at(V3(0.8, 14, 0.8), CF(tx + o[1], 7, o[2] - 26 * side), RGB(110, 80, 50), Mat.Wood)
        end
        at(V3(9, 0.8, 9), CF(tx, 14, -26 * side), RGB(130, 96, 60), Mat.WoodPlanks)
        at(V3(10, 0.8, 10), CF(tx, 19, -26 * side), team, Mat.Metal)
        -- شاحنة قديمة
        local car = CF(26 * side, 0, 34 * side) * ANG(0, math.rad(25), 0)
        at(V3(10, 3.4, 5), car * CF(0, 2.4, 0), RGB(92, 100, 66), Mat.CorrodedMetal)
        at(V3(4, 2.6, 5), car * CF(3, 5.4, 0), RGB(80, 88, 58), Mat.CorrodedMetal)
        for _, w in ipairs({{-3.4, -2.8}, {3.4, -2.8}, {-3.4, 2.8}, {3.4, 2.8}}) do
            local tire = at(V3(1.2, 2.6, 2.6), car * CF(w[1], 1.3, w[2]) * ANG(0, math.pi / 2, 0), RGB(24, 24, 26), Mat.Rubber)
            tire.Shape = Enum.PartType.Cylinder
        end
    end
end

local function landmarks(folder)
    local function at(size, cf, color, mat)
        return part(folder, size, CF(CENTER) * cf, color, mat)
    end
    -- مظلة الوسط (فوق القناص)
    for _, o in ipairs({{-9, -9}, {9, -9}, {-9, 9}, {9, 9}}) do
        at(V3(1.4, 11, 1.4), CF(o[1], 5.5, o[2]), RGB(70, 72, 80), Mat.Metal)
    end
    for _, o in ipairs({{0, -9, 20, 1}, {0, 9, 20, 1}, {-9, 0, 1, 20}, {9, 0, 1, 20}}) do
        at(V3(o[3], 0.8, o[4]), CF(o[1], 11.2, o[2]), RGB(56, 58, 66), Mat.Metal)
        at(V3(o[3] * 0.96, 0.2, o[4] * 0.96), CF(o[1], 10.7, o[2]), RGB(255, 172, 40), Mat.Neon)
    end
    -- لافتات على السور
    for i = 0, 3 do
        local sign = at(V3(26, 6, 0.3), ANG(0, math.pi / 2 * i, 0) * CF(9, 10, -46.2), RGB(20, 22, 30), Mat.Metal)
        local sg = new("SurfaceGui", {Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
            PixelsPerStud = 30}, sign)
        local t = label(sg, "CRYPTIC  ⚔  1v1", UDim2.fromScale(1, 1), UDim2.new(), 70)
        t.TextColor3, t.Font = RGB(255, 172, 40), Enum.Font.GothamBlack
    end
    -- جبال خلف السور
    for i = 0, 11 do
        local a = i / 12 * math.pi * 2
        local h = 34 + (i * 7) % 26
        local rock = at(V3(46, h, 46), CF(math.cos(a) * 105, h / 2 - 8, math.sin(a) * 105) * ANG(0, a, 0),
            RGB(112, 104, 100):Lerp(RGB(80, 110, 70), (i % 3) / 3), Mat.Rock)
        rock.Shape = Enum.PartType.Ball
        rock.Size = V3(h, h, h)
        rock.CanCollide, rock.CanQuery = false, false
    end
end

local function myChar()
    local c = LP.Character
    if not c then return end
    return c, c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart")
end

local function showResult(text, win)
    local sg = screen("CrypticDuelResult", 1001)
    local band = new("Frame", {Size = UDim2.new(1, 0, 0, 96), Position = UDim2.fromScale(0, 0.28),
        BackgroundColor3 = RGB(10, 10, 14), BackgroundTransparency = 0.3, BorderSizePixel = 0}, sg)
    local l = label(band, win and "BOOYAH!" or text, UDim2.new(1, 0, 0, 62), UDim2.fromOffset(0, 6), 46)
    l.Font, l.TextColor3, l.TextStrokeTransparency = Enum.Font.GothamBlack, win and RGB(255, 190, 40) or WHITE, 0
    local badgeBox = new("Frame", {Size = UDim2.fromOffset(72, 72), Position = UDim2.new(0.5, -36, 0, -76), BackgroundTransparency = 1}, band)
    addIcon(badgeBox, win and "crown" or "skull", 1, win and RGB(255, 190, 40) or RED)
    local zoom = new("UIScale", {Scale = 2.2}, l)
    game:GetService("TweenService"):Create(zoom, TweenInfo.new(0.45, Enum.EasingStyle.Back), {Scale = 1}):Play()
    label(band, win and text or "", UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 68), 15)
    Debris:AddItem(sg, 4)
end

local function endMatch(text, win)
    local M = match
    if not M then return end
    match = nil
    pcall(function() RunService:UnbindFromRenderStep("CrypticDuel") end)
    for _, c in ipairs(M.conns) do c:Disconnect() end
    for _, undo in ipairs(M.restore) do pcall(undo) end
    local _, hum, root = myChar()
    if hum then hum.CameraOffset, hum.AutoRotate = Vector3.zero, true end
    Workspace.CurrentCamera.FieldOfView = M.fov
    if root and hum.Health > 0 then
        root.AssemblyLinearVelocity = Vector3.zero
        root.CFrame = M.returnCF
    end
    M.folder:Destroy()
    M.gui:Destroy()
    if M.link then M.link.close() end
    if IS_OWNER then task.delay(10, function() db("DELETE", "l/" .. M.id) end) end
    if text then showResult(text, win) end
end

local function showVS(oppId)
    local sg = screen("CrypticDuelVS", 1002)
    sg.IgnoreGuiInset = true
    local bg = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(8, 8, 14), BackgroundTransparency = 0.15}, sg)
    local function card(uid, color, from, to)
        local p = Players:GetPlayerByUserId(uid)
        local f = new("Frame", {Size = UDim2.fromOffset(150, 180), AnchorPoint = Vector2.new(0.5, 0.5), Position = from, BackgroundColor3 = color}, bg)
        round(f, 16)
        new("UIGradient", {Color = ColorSequence.new(WHITE, RGB(50, 50, 60)), Rotation = 90}, f)
        round(new("ImageLabel", {Size = UDim2.fromOffset(120, 120), Position = UDim2.fromOffset(15, 14),
            Image = thumb(uid), BackgroundColor3 = RGB(20, 20, 28)}, f), 60)
        label(f, p and p.DisplayName or "?", UDim2.new(1, -10, 0, 30), UDim2.fromOffset(5, 142), 16)
        Tween:Create(f, TweenInfo.new(0.45, Enum.EasingStyle.Back), {Position = to}):Play()
    end
    card(LP.UserId, RGB(70, 160, 255), UDim2.fromScale(-0.3, 0.5), UDim2.fromScale(0.27, 0.5))
    card(oppId, RGB(255, 72, 72), UDim2.fromScale(1.3, 0.5), UDim2.fromScale(0.73, 0.5))
    local vs = label(bg, "VS", UDim2.fromScale(1, 1), UDim2.new(), 70)
    vs.Font, vs.TextColor3, vs.TextStrokeTransparency = Enum.Font.GothamBlack, RGB(255, 172, 40), 0
    play(SND.hit, 1, 0.6)
    Debris:AddItem(sg, 6)
    return sg
end

local starting = false
local function startMatch(id, oppId, at)
    if match or starting then return end
    starting = true
    at = tonumber(at) or now() + 4.5
    local vsGui = showVS(oppId)
    task.wait(math.max(0, at - 3.2 - now())) -- الاثنين ينتقلون بنفس اللحظة
    starting = false
    vsGui:Destroy()
    local c, hum, root = myChar()
    if match or not alive or not (root and hum and hum.Health > 0) then return end
    if type(env.CrypticDR_Cleanup) == "function" then pcall(env.CrypticDR_Cleanup) end

    local folder = new("Folder", {Name = "CrypticDuelArena"}, Workspace)
    local arena = new("Folder", {}, folder)
    buildArena(arena)
    decorate(arena)
    landmarks(arena)
    local M = {id = id, opp = oppId, folder = folder, conns = {}, restore = {}, returnCF = root.CFrame,
        fov = Workspace.CurrentCamera.FieldOfView, gui = screen("CrypticDuelHUD", 999),
        me = {r = 1, dmg = 0, deaths = 0, shot = 0, w = "pistol", pk = {}, t = now()},
        enemy = nil, seenShot = 0, seenGloo = 0, weapon = "pistol", slots = {"pistol"}, ammo = {WEAPONS.pistol.mag}, cur = 1,
        meds = 1, gloos = 2, glooAt = 0, healed = 0, hp = 100, nextShot = 0, firing = false, freeze = at,
        kick = 0, spread = 0, at = at, started = math.max(at, now()), guns = {}, picks = {}}
    match = M
    mood(M.restore)

    -- إخفاء شنطة وأدوات اللعبة والمؤثرات وقت القتال
    local StarterGui = game:GetService("StarterGui")
    hum:UnequipTools()
    for _, kind in ipairs({Enum.CoreGuiType.Backpack, Enum.CoreGuiType.Health}) do
        local was = StarterGui:GetCoreGuiEnabled(kind)
        StarterGui:SetCoreGuiEnabled(kind, false)
        table.insert(M.restore, function() StarterGui:SetCoreGuiEnabled(kind, was) end)
    end
    local function calm(ch)
        if not ch then return end
        for _, x in ipairs(ch:GetDescendants()) do
            if (x:IsA("ParticleEmitter") or x:IsA("Sparkles") or x:IsA("Trail") or x:IsA("Fire")) and x.Enabled then
                x.Enabled = false
                table.insert(M.restore, function() x.Enabled = true end)
            end
        end
    end

    local side = IS_OWNER and -1 or 1
    local spawnCF = CFrame.lookAt(CENTER + V3(0, 3.5, 40 * side), CENTER + V3(0, 3.5, 0))
    local function toSpawn()
        local _, _, r = myChar()
        if r then r.AssemblyLinearVelocity = Vector3.zero r.CFrame = spawnCF end
        local cam = Workspace.CurrentCamera
        cam.CFrame = CFrame.lookAt(spawnCF.Position - spawnCF.LookVector * 10 + V3(0, 3, 0), spawnCF.Position)
    end
    toSpawn()
    hum.Sit, hum.AutoRotate, hum.CameraOffset = false, false, V3(2.2, 0.6, 0)

    for i, p in ipairs(PICKS) do
        local pos = CENTER + V3(p[2], 2, p[3])
        local model
        if p[1] == "med" then
            model = new("Model", {}, folder)
            model.PrimaryPart = part(model, V3(2, 1.4, 1), CF(pos), WHITE)
            part(model, V3(1.1, 0.35, 1.1), CF(pos), RED, Mat.Neon)
            part(model, V3(0.35, 1.1, 1.1), CF(pos), RED, Mat.Neon)
            for _, x in ipairs(model:GetChildren()) do x.CanCollide, x.CanQuery = false, false end
        else
            model = buildGun(folder, p[1])
        end
        local beam = part(folder, V3(5, 0.25, 0.25), CF(pos + V3(0, 0.6, 0)) * ANG(0, 0, math.pi / 2), RGB(255, 196, 60), Mat.Neon)
        beam.Shape, beam.Transparency, beam.CanCollide, beam.CanQuery = Enum.PartType.Cylinder, 0.55, false, false
        new("PointLight", {Color = RGB(255, 190, 70), Range = 9, Brightness = 2}, beam)
        M.picks[i] = {kind = p[1], pos = pos, model = model, beam = beam}
    end

    ------------------------------------------------------------
    -- الواجهة
    ------------------------------------------------------------
    local g = M.gui
    g.IgnoreGuiInset = true
    local INK, ORANGE, BLUE, FOE = RGB(14, 16, 22), RGB(255, 172, 40), RGB(70, 160, 255), RGB(255, 72, 72)
    local function box(parent, size, pos, color, alpha, r)
        local f = new("Frame", {Size = size, Position = pos, BackgroundColor3 = color or INK,
            BackgroundTransparency = alpha or 0, BorderSizePixel = 0}, parent)
        if r then round(f, r) end
        return f
    end
    local function outline(o, color, alpha, th)
        return new("UIStroke", {Color = color or WHITE, Transparency = alpha or 0.6, Thickness = th or 1.5,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
    end
    local function glass(f) -- لوح زجاجي غامق
        f.BackgroundColor3 = WHITE
        new("UIGradient", {Color = ColorSequence.new(RGB(34, 38, 52), RGB(10, 11, 16)), Rotation = 90}, f)
        outline(f, WHITE, 0.82, 1)
        return f
    end
    local flash = box(g, UDim2.fromScale(1, 1), UDim2.new(), RED, 1)
    local oppPlayer = Players:GetPlayerByUserId(oppId)

    -- ===== لوحة النتيجة =====
    local top = glass(box(g, UDim2.fromOffset(300, 50), UDim2.new(0.5, -150, 0, 6), INK, 0.12, 12))
    local function side_(uid, name, mine2)
        local color = mine2 and BLUE or FOE
        local a = new("ImageLabel", {Size = UDim2.fromOffset(40, 40), Position = UDim2.fromOffset(mine2 and 5 or 255, 5),
            Image = thumb(uid), BackgroundColor3 = INK}, top)
        round(a, 8)
        outline(a, color, 0, 2)
        local n = label(top, name, UDim2.fromOffset(58, 12), UDim2.fromOffset(mine2 and 49 or 193, 4), 9)
        n.TextWrapped, n.TextTruncate, n.TextColor3 = false, Enum.TextTruncate.AtEnd, color
        local score = label(top, "0", UDim2.fromOffset(58, 24), UDim2.fromOffset(mine2 and 49 or 193, 15), 24)
        score.Font = Enum.Font.GothamBlack
        local pips = {}
        for i = 1, WIN_KILLS do
            pips[i] = box(top, UDim2.fromOffset(9, 4), UDim2.fromOffset((mine2 and 52 or 196) + (i - 1) * 11, 42), WHITE, 0.82, 2)
        end
        return score, pips, color
    end
    local myScore, myPips = side_(LP.UserId, LP.DisplayName, true)
    local opScore, opPips = side_(oppId, oppPlayer and oppPlayer.DisplayName or "?", false)
    local clock = label(top, "00:00", UDim2.fromOffset(80, 24), UDim2.fromOffset(110, 6), 18)
    local goal = label(top, "FIRST TO " .. WIN_KILLS, UDim2.fromOffset(80, 14), UDim2.fromOffset(110, 30), 9)
    goal.TextColor3 = ORANGE
    local opBack = box(g, UDim2.fromOffset(160, 5), UDim2.new(0.5, -80, 0, 60), INK, 0.35, 3)
    local opFill = box(opBack, UDim2.fromScale(1, 1), UDim2.new(), FOE, 0, 3)

    local feed = label(g, "", UDim2.fromOffset(280, 24), UDim2.new(0.5, -140, 0, 70), 14)
    feed.TextStrokeTransparency = 0.2
    local function announce(text, color)
        feed.Text, feed.TextColor3, M.feedUntil = text, color or ORANGE, now() + 2
        feed.TextSize = 24
        Tween:Create(feed, TweenInfo.new(0.2), {TextSize = 14}):Play()
    end
    local center = label(g, "", UDim2.new(1, 0, 0, 60), UDim2.fromScale(0, 0.24), 44)
    center.Font, center.TextColor3, center.TextStrokeTransparency = Enum.Font.GothamBlack, ORANGE, 0

    -- ===== مؤشر التصويب (يغطي كامل الشاشة) =====
    local aim = screen("CrypticDuelAim", 1000)
    aim.IgnoreGuiInset = true
    pcall(function() aim.ScreenInsets = Enum.ScreenInsets.None end)
    table.insert(M.restore, function() aim:Destroy() end)
    local cross = {}
    for i, d in ipairs({{0, -1}, {0, 1}, {-1, 0}, {1, 0}}) do
        local f = box(aim, UDim2.fromOffset(d[1] == 0 and 2 or 9, d[1] == 0 and 9 or 2), UDim2.new(), WHITE)
        outline(f, INK, 0.3, 1)
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        cross[i] = {f = f, x = d[1], y = d[2]}
    end
    local dotC = box(aim, UDim2.fromOffset(3, 3), UDim2.new(0.5, -1, 0.5, -1), ORANGE, 0, 2)
    local marker = label(aim, "✕", UDim2.fromOffset(30, 30), UDim2.new(0.5, -15, 0.5, -15), 26)
    marker.Visible = false

    -- ===== الخريطة =====
    local MS = 138
    local flip = IS_OWNER and -1 or 1 -- مكان بدايتك دايماً أسفل الخريطة
    local map = box(g, UDim2.fromOffset(MS, MS), UDim2.new(1, -MS - 8, 0, 34), RGB(150, 128, 90), 0.08, 12)
    map.ClipsDescendants = true
    outline(map, ORANGE, 0.15, 2)
    local function mapPos(x, z)
        return UDim2.fromScale(math.clamp(x * flip / 96 + 0.5, 0.03, 0.97), math.clamp(z * flip / 96 + 0.5, 0.03, 0.97))
    end
    local function block(x, z, w, d, color)
        local f = box(map, UDim2.fromScale(w / 96, d / 96), mapPos(x, z), color, 0.05, 2)
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        return f
    end
    block(0, 0, 16, 96, RGB(118, 110, 98))
    block(-15, -24, 15, 6, RGB(170, 62, 48))
    block(15, 24, 15, 6, RGB(46, 98, 150))
    block(-35, -6, 6, 15, RGB(196, 142, 40))
    block(35, 6, 6, 15, RGB(64, 124, 82))
    for _, o in ipairs({{-12,8},{12,-8},{9,30},{-9,-30}}) do block(o[1], o[2], 8, 2.5, RGB(205, 185, 135)) end
    for _, o in ipairs({{27,-12},{-27,12},{22,38},{-22,-38},{6,6},{-6,-6}}) do block(o[1], o[2], 4, 4, RGB(104, 72, 42)) end
    for _, s2 in ipairs({-1, 1}) do
        block(41 * s2, -26 * s2, 9, 9, RGB(80, 70, 60))
        block(26 * s2, 34 * s2, 10, 5, RGB(92, 100, 66))
        block(0, 40 * s2, 9, 9, s2 == flip and BLUE or FOE).BackgroundTransparency = 0.45
    end
    local pickDots = {}
    for i, p in ipairs(PICKS) do
        pickDots[i] = block(p[2], p[3], 3, 3, p[1] == "med" and RGB(90, 255, 130) or RGB(255, 230, 60))
    end
    local function mapDot(text, color)
        local d = label(map, text, UDim2.fromOffset(18, 18), UDim2.new(), 17)
        d.AnchorPoint, d.TextColor3, d.TextStrokeTransparency, d.ZIndex = Vector2.new(0.5, 0.5), color, 0, 3
        return d
    end
    local myDot, opDot = mapDot("▲", BLUE), mapDot("●", FOE)
    opDot.TextSize = 22
    local dist = label(g, "", UDim2.fromOffset(MS, 16), UDim2.new(1, -MS - 8, 0, 34 + MS + 3), 11)
    dist.TextColor3, dist.TextStrokeTransparency = FOE, 0.2

    -- علامة فوق راس الخصم
    local tag = new("BillboardGui", {Size = UDim2.fromOffset(70, 30), StudsOffset = V3(0, 3.6, 0), AlwaysOnTop = true}, g)
    local arrowT = label(tag, "▼", UDim2.new(1, 0, 0, 16), UDim2.fromOffset(0, 0), 14)
    arrowT.TextColor3, arrowT.TextStrokeTransparency = FOE, 0
    local tagBack = box(tag, UDim2.new(1, 0, 0, 5), UDim2.fromOffset(0, 20), INK, 0.2, 3)
    local tagFill = box(tagBack, UDim2.fromScale(1, 1), UDim2.new(), FOE, 0, 3)

    -- ===== الأزرار =====
    local function round_btn(text, size, x, y, fn, icon)
        local b = button(g, text, UDim2.fromOffset(size, size), UDim2.new(1, x - size / 2, 1, y - size / 2), INK, fn)
        b.BackgroundTransparency, b.TextSize = 0.3, size * 0.4
        b:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
        outline(b, WHITE, 0.45, 2)
        local press = new("UIScale", {}, b)
        b.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
                press.Scale = 0.88
                Tween:Create(press, TweenInfo.new(0.18, Enum.EasingStyle.Back), {Scale = 1}):Play()
            end
        end)
        if icon then addIcon(b, icon, 0.6, WHITE, function() b.Text = "" end) end
        return b
    end
    local function badge(b)
        local t = label(b, "", UDim2.fromOffset(20, 17), UDim2.new(1, -16, 0, -4), 11)
        t.BackgroundColor3, t.BackgroundTransparency, t.TextColor3, t.ZIndex = ORANGE, 0, INK, 4
        round(t, 9)
        return t
    end

    local hpBack = box(g, UDim2.fromOffset(200, 14), UDim2.new(0.5, -100, 1, -24), INK, 0.3, 4)
    outline(hpBack, WHITE, 0.55, 1)
    local hpFill = box(hpBack, UDim2.fromScale(1, 1), UDim2.new(), WHITE, 0, 4)
    new("UIGradient", {Color = ColorSequence.new(WHITE, RGB(190, 200, 210)), Rotation = 90}, hpFill)
    for i = 1, 3 do box(hpBack, UDim2.new(0, 1, 1, 0), UDim2.fromScale(i / 4, 0), INK, 0.5) end
    local hpText = label(hpBack, "200", UDim2.fromScale(1, 1), UDim2.new(), 11)
    hpText.TextStrokeTransparency, hpText.ZIndex = 0, 3

    local slotUI = {}
    local function refreshSlots()
        for i, s in ipairs(slotUI) do
            local wid = M.slots[i]
            s.stroke.Color, s.stroke.Transparency = M.cur == i and ORANGE or WHITE, M.cur == i and 0 or 0.7
            if s.id ~= wid then
                s.id = wid
                s.vp:ClearAllChildren()
                if wid then
                    local w = WEAPONS[wid]
                    buildGun(s.vp, wid)
                    local cam = new("Camera", {FieldOfView = 30}, s.vp)
                    cam.CFrame = CFrame.lookAt(V3(w.len * 2.7 + 1.2, 0.2, -w.len * 0.15), V3(0, -0.05, -w.len * 0.15))
                    s.vp.CurrentCamera = cam
                end
            end
            s.name.Text = wid and WEAPONS[wid].name:upper() or "—"
        end
    end
    local function select(i)
        local wid = M.slots[i]
        if not wid then return end
        M.cur, M.weapon, M.me.w, M.reloadAt = i, wid, wid, nil
        Workspace.CurrentCamera.FieldOfView = M.fov
        play(SND.reload, 1, 1.2)
        refreshSlots()
    end
    for i = 1, 2 do
        local b = button(g, "", UDim2.fromOffset(96, 50), UDim2.new(0.5, i == 1 and -100 or 4, 1, -80), INK, function() select(i) end)
        b.BackgroundTransparency = 0.25
        local st = outline(b, WHITE, 0.7, 2)
        local vp = new("ViewportFrame", {Size = UDim2.new(1, -4, 1, -8), Position = UDim2.fromOffset(2, -2),
            BackgroundTransparency = 1, Ambient = RGB(230, 230, 230), LightColor = WHITE}, b)
        local nm = label(b, "", UDim2.new(0.6, 0, 0, 12), UDim2.new(0, 6, 1, -14), 9)
        nm.TextXAlignment = Enum.TextXAlignment.Left
        local am = label(b, "", UDim2.new(0.4, -6, 0, 14), UDim2.new(0.6, 0, 1, -16), 14)
        am.TextXAlignment, am.TextColor3, am.Font = Enum.TextXAlignment.Right, ORANGE, Enum.Font.GothamBlack
        slotUI[i] = {vp = vp, name = nm, ammo = am, stroke = st}
    end

    local function give(wid)
        local i = table.find(M.slots, wid)
        if not i then
            i = #M.slots < 2 and #M.slots + 1 or M.cur
            M.slots[i] = wid
        end
        M.ammo[i] = WEAPONS[wid].mag
        select(i)
    end
    local function reload()
        if M.reloadAt or M.healAt or M.ammo[M.cur] >= WEAPONS[M.weapon].mag then return end
        M.reloadAt = now() + 1.5
        play(SND.reload, 1, 0.8)
    end

    local function holdFire(b)
        b.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
                M.firing, M.trigger = true, true
                i.Changed:Connect(function()
                    if i.UserInputState == Enum.UserInputState.End then M.firing = false end
                end)
            end
        end)
    end
    local fire = round_btn("●", 84, -196, -116, nil, "fire")
    fire.BackgroundColor3 = RGB(120, 40, 34)
    holdFire(fire)
    local fire2 = round_btn("●", 54, 0, 0, nil, "fire") -- زر نار ثاني على اليسار
    fire2.Position = UDim2.new(0, 44, 0.45, 0)
    holdFire(fire2)

    round_btn("⟳", 48, -280, -50, reload, "reload")
    round_btn("🔭", 50, -100, -156, function()
        local cam = Workspace.CurrentCamera
        local goal2 = cam.FieldOfView > 50 and (M.weapon == "sniper" and 20 or 45) or M.fov
        Tween:Create(cam, TweenInfo.new(0.12), {FieldOfView = goal2}):Play()
    end, "scope")
    local function heal()
        if M.meds < 1 or M.healAt or M.hp >= 100 or now() < M.freeze then return end
        M.healAt, M.reloadAt = now() + 2.5, nil
        play(SND.reload, 1, 0.6)
    end
    local medBtn = round_btn("➕", 50, -286, -124, heal, "med")
    local medCount = badge(medBtn)

    local function makeWall(x, y, z, lx, lz)
        local at = V3(x, y, z)
        local cf = CFrame.lookAt(at, at + V3(lx, 0, lz))
        local wall = new("Model", {}, arena)
        for k = -2, 2 do
            local h = 6.4 - math.abs(k) * 0.5
            local shard = part(wall, V3(2.1, h, 1.1), cf * CF(k * 2, h / 2 - 3, math.abs(k) * 0.35), RGB(120, 210, 255), Mat.Ice)
            shard.Transparency = 0.2
        end
        play(SND.click, 1, 0.5)
        Debris:AddItem(wall, 12)
    end
    local function gloo()
        local _, _, r = myChar()
        if not r or M.gloos < 1 or now() < M.glooAt or now() < M.freeze then return end
        M.gloos -= 1
        M.glooAt = now() + 3
        local l = V3(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z).Unit
        local at = r.Position + l * 6
        M.me.gl = {n = (M.me.gl and M.me.gl.n or 0) + 1, p = {at.X, at.Y, at.Z, l.X, l.Z}}
        makeWall(at.X, at.Y, at.Z, l.X, l.Z)
        if M.link then M.link.dirty = true end
    end
    local glooBtn = round_btn("🧊", 50, -196, -40, gloo, "shield")
    local glooCount = badge(glooBtn)

    local leave = button(g, "✕", UDim2.fromOffset(30, 30), UDim2.new(1, -MS - 46, 0, 34), RED, function()
        M.me.quit = true
        endMatch()
    end)
    leave.BackgroundTransparency = 0.25
    addIcon(leave, "leave", 0.55, WHITE, function() leave.Text = "" end)
    refreshSlots()

    table.insert(M.conns, UIS.InputBegan:Connect(function(i, gp)
        if gp then return end
        local k = i.KeyCode
        if k == Enum.KeyCode.R then reload()
        elseif k == Enum.KeyCode.G then gloo()
        elseif k == Enum.KeyCode.H then heal()
        elseif k == Enum.KeyCode.One then select(1)
        elseif k == Enum.KeyCode.Two then select(2)
        elseif i.UserInputType == Enum.UserInputType.MouseButton1 then M.firing, M.trigger = true, true end
    end))
    table.insert(M.conns, UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then M.firing = false end
    end))
    table.insert(M.conns, hum.Died:Connect(function() M.me.quit = true endMatch() end))

    ------------------------------------------------------------
    -- إطلاق النار
    ------------------------------------------------------------
    local function enemyChar()
        local p = Players:GetPlayerByUserId(oppId)
        return p and p.Character
    end
    calm(c)
    calm(enemyChar())

    local function tracer(a, b)
        local spark = part(folder, V3(0.2, 0.2, 0.2), CF(b), RGB(255, 210, 110), Mat.Neon)
        spark.CanCollide, spark.CanQuery = false, false
        Tween:Create(spark, TweenInfo.new(0.2), {Size = V3(1.1, 1.1, 1.1), Transparency = 1}):Play()
        Debris:AddItem(spark, 0.2)
        local d = (b - a).Magnitude
        if d < 0.5 then return end
        local t = part(folder, V3(0.08, 0.08, d), CFrame.lookAt(a:Lerp(b, 0.5), b), RGB(255, 220, 130), Mat.Neon)
        t.CanCollide, t.CanQuery, t.Transparency = false, false, 0.25
        Debris:AddItem(t, 0.06)
        for _, v in ipairs({{a, 0.6}, {b, 0.35}}) do
            local f = part(folder, V3(1, 1, 1) * v[2], CF(v[1]), RGB(255, 180, 60), Mat.Neon)
            f.Shape, f.CanCollide, f.CanQuery = Enum.PartType.Ball, false, false
            Debris:AddItem(f, 0.05)
        end
    end
    local function burst(pos, color, count)
        for _ = 1, count do
            local p = part(folder, V3(0.25, 0.25, 0.25), CF(pos), color, Mat.Neon)
            p.CanCollide, p.CanQuery = false, false
            local to = pos + V3(math.random() - 0.5, math.random() - 0.2, math.random() - 0.5) * (count > 8 and 10 or 3)
            Tween:Create(p, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {Position = to, Transparency = 1}):Play()
            Debris:AddItem(p, 0.35)
        end
    end
    local function muzzle(pos)
        local p = part(folder, V3(0.2, 0.2, 0.2), CF(pos), WHITE)
        p.Transparency, p.CanCollide, p.CanQuery = 1, false, false
        new("PointLight", {Color = RGB(255, 180, 70), Range = 14, Brightness = 5}, p)
        Debris:AddItem(p, 0.05)
    end
    local function shell(cf)
        local p = part(folder, V3(0.12, 0.12, 0.34), cf, RGB(230, 180, 70), Mat.Metal)
        p.CanCollide, p.CanQuery = false, false
        Tween:Create(p, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            {CFrame = cf * CF(2, -2.5, 0.5) * ANG(3, 2, 1)}):Play()
        Debris:AddItem(p, 0.4)
    end

    local function damageNumber(pos, amount, isHead)
        local a = part(folder, V3(0.2, 0.2, 0.2), CF(pos), WHITE)
        a.Transparency, a.CanCollide, a.CanQuery = 1, false, false
        local bb = new("BillboardGui", {Size = UDim2.fromOffset(60, 26), AlwaysOnTop = true}, a)
        local t = label(bb, tostring(amount), UDim2.fromScale(1, 1), UDim2.new(), isHead and 22 or 17)
        t.TextColor3, t.TextStrokeTransparency = isHead and RGB(255, 60, 50) or RGB(255, 225, 80), 0
        game:GetService("TweenService"):Create(bb, TweenInfo.new(0.6), {StudsOffset = V3(1, 2.5, 0)}):Play()
        Debris:AddItem(a, 0.6)
    end

    local function shoot()
        local ch, _, r = myChar()
        local w = WEAPONS[M.weapon]
        local cam = Workspace.CurrentCamera
        local ray = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
        local enemy = enemyChar()
        -- الشعاع يبدأ من عند شخصيتك (ما يصطدم بشي ورا ظهرك)
        local depth = math.max(0, (r.Position - ray.Origin):Dot(ray.Direction))
        local start = ray.Origin + ray.Direction * depth
        local wallOnly = RaycastParams.new()
        wallOnly.FilterType = Enum.RaycastFilterType.Include
        wallOnly.FilterDescendantsInstances = {arena}
        local all = RaycastParams.new()
        all.FilterType = Enum.RaycastFilterType.Include
        all.FilterDescendantsInstances = {arena, enemy}
        M.ammo[M.cur] -= 1
        M.nextShot = now() + w.delay
        M.kick, M.spread = 0.3, math.min(M.spread + 7, 18)
        local head = r.Position + V3(0, 1.5, 0)
        local from = M.guns[ch] and (M.guns[ch].model.PrimaryPart.CFrame * CF(0, 0.1, -w.len)).Position or head
        local last, dealt, headshot = ray.Origin + ray.Direction * 150, 0, false
        for _ = 1, w.pellets do
            local zoomed = cam.FieldOfView < 50
            local s = V3(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * w.spread * (zoomed and 0.6 or 1.6)
            local dir = (ray.Direction + s).Unit
            local hit = Workspace:Raycast(start, dir * 200, all)
            last = hit and hit.Position or (start + dir * 150)
            local blocked = Workspace:Raycast(head, (last - head) * 0.97, wallOnly) -- ما تصيب من ورا الساتر
            if hit and enemy and not blocked and hit.Instance:IsDescendantOf(enemy) then
                local isHead = hit.Instance.Name == "Head"
                headshot = headshot or isHead
                dealt += w.dmg * (isHead and 1.8 or 1)
            end
            tracer(from, blocked and blocked.Position or last)
        end
        if dealt > 0 then
            M.me.dmg += math.floor(dealt)
            play(SND.hit, 1, headshot and 1.8 or 1.3)
            marker.Visible, marker.TextColor3, M.markUntil = true, headshot and RED or WHITE, now() + 0.15
            local er = enemy:FindFirstChild("HumanoidRootPart")
            if er then damageNumber(er.Position + V3(0, 2.5, 0), math.floor(dealt) * 2, headshot) end
            if headshot then announce("HEADSHOT!", RGB(255, 70, 60)) end
        end
        M.me.shot += 1
        M.me.a = {from.X, from.Y, from.Z}
        M.me.b = {last.X, last.Y, last.Z}
        if M.link then M.link.dirty = true end
        play(SND.shot, 0.8, w.pitch)
        muzzle(from)
        local gun = M.guns[ch]
        if gun then shell(gun.model.PrimaryPart.CFrame * CF(0.4, 0.2, 0)) end
        M.shake = M.weapon == "sniper" and 0.9 or (M.weapon == "shotgun" and 0.7 or 0.2)
        play(SND.click, 1, w.pitch * 0.6)
        if M.ammo[M.cur] < 1 then reload() end
    end

    -- ===== حركة اليد (أنيميشن) =====
    local function pose(ch, pitch, lowered)
        local torso = ch:FindFirstChild("Torso")
        local arm = ch:FindFirstChild("RightUpperArm")
        local motor = arm and arm:FindFirstChild("RightShoulder") or torso and torso:FindFirstChild("Right Shoulder")
        if not motor then return end
        local a = math.rad(90) + pitch - (lowered and 0.9 or 0)
        motor.Transform = arm and ANG(a, 0, 0) or ANG(0, 0, a)
        local left = ch:FindFirstChild("LeftUpperArm")
        local lm = left and left:FindFirstChild("LeftShoulder") or torso and torso:FindFirstChild("Left Shoulder")
        local held = M.guns[ch]
        if lm and held and held.id ~= "pistol" then -- اليد الثانية تمسك السلاح
            lm.Transform = left and ANG(0, -0.6, 0) * ANG(a - 0.1, 0, 0) or ANG(0, 0, -a) * ANG(0.5, 0, 0)
        end
    end
    table.insert(M.conns, RunService.Stepped:Connect(function()
        local ch = myChar()
        if ch then
            local pitch = math.asin(math.clamp(Workspace.CurrentCamera.CFrame.LookVector.Y, -1, 1))
            pose(ch, pitch + M.kick, M.reloadAt ~= nil or M.healAt ~= nil)
        end
        local e = enemyChar()
        if e then pose(e, M.enemy and M.enemy.pi or 0, false) end
    end))

    local function holdGun(ch, wid, look)
        if not ch then return end
        local g2 = M.guns[ch]
        if not g2 or g2.id ~= wid or not g2.model.Parent then
            if g2 then g2.model:Destroy() end
            g2 = {id = wid, model = buildGun(folder, wid)}
            M.guns[ch] = g2
        end
        local hand = ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
        if hand then g2.model:PivotTo(CFrame.lookAt(hand.Position, hand.Position + look) * CF(0, 0, -0.5)) end
    end

    -- ===== النقاط والجولات =====
    local function newRound(at)
        M.me.r = 1 + M.me.deaths + (M.enemy and M.enemy.deaths or 0)
        M.me.dmg, M.healed, M.hp, M.freeze = 0, 0, 100, at or now() + 3
        M.me.rs = M.freeze
        M.firing, M.healAt, M.meds, M.gloos = false, nil, 1, 2
        M.slots, M.ammo, M.cur = {"pistol"}, {WEAPONS.pistol.mag}, 1
        select(1)
        toSpawn()
    end

    RunService:BindToRenderStep("CrypticDuel", Enum.RenderPriority.Camera.Value + 1, function(dt)
        if match ~= M then return end
        local ch, h, r = myChar()
        if not (r and h) then return end
        local t = now()
        if r.Position.Y < CENTER.Y - 15 then toSpawn() end
        local look = Workspace.CurrentCamera.CFrame.LookVector
        local flat = V3(look.X, 0, look.Z)
        if flat.Magnitude > 0.05 then r.CFrame = CFrame.lookAt(r.Position, r.Position + flat) end
        M.kick = math.max(0, M.kick - dt * 3)
        M.spread = math.max(0, M.spread - dt * 45)
        for _, v in ipairs(cross) do
            local d = 8 + M.spread
            v.f.Position = UDim2.new(0.5, v.x * d, 0.5, v.y * d)
        end
        if M.markUntil and t > M.markUntil then marker.Visible = false M.markUntil = nil end
        if M.feedUntil and t > M.feedUntil then feed.Text = "" M.feedUntil = nil end
        M.me.pi = math.floor(math.asin(math.clamp(look.Y, -1, 1)) * 100) / 100
        M.shake = math.max(0, (M.shake or 0) - dt * 5)
        if M.shake > 0 then
            local cam = Workspace.CurrentCamera
            cam.CFrame *= ANG(M.shake * 0.012, (math.random() - 0.5) * M.shake * 0.01, 0)
        end
        holdGun(ch, M.weapon, look)
        local rel = r.Position - CENTER
        myDot.Position = mapPos(rel.X, rel.Z)
        myDot.Rotation = math.deg(math.atan2(look.X * flip, -look.Z * flip))
        local e = enemyChar()
        local er = e and e:FindFirstChild("HumanoidRootPart")
        opDot.Visible = er ~= nil and M.enemy ~= nil
        tag.Adornee, tag.Enabled = er, er ~= nil and M.enemy ~= nil
        if er then
            holdGun(e, M.enemy and M.enemy.w or "pistol", er.CFrame.LookVector)
            local o = er.Position - CENTER
            opDot.Position = mapPos(o.X, o.Z)
            opDot.TextTransparency = (math.sin(t * 8) + 1) * 0.18
            dist.Text = string.format("● %dm", math.floor((er.Position - r.Position).Magnitude * 0.28 + 0.5))
        end
        -- أول ما يوصل الخصم للساحة يبدأ العد عند الاثنين
        if M.enemy and not M.synced then
            M.synced = true
            if t > M.at then M.freeze = t + 1 end
        end
        if M.reloadAt and t >= M.reloadAt then M.reloadAt, M.ammo[M.cur] = nil, WEAPONS[M.weapon].mag end
        if M.healAt and t >= M.healAt then
            M.healAt = nil
            M.meds -= 1
            M.healed += math.min(40, 100 - M.hp)
            play(SND.hit, 1, 0.7)
        end
        local secs = math.max(0, math.floor(t - M.started))
        clock.Text = string.format("%02d:%02d", secs // 60, secs % 60)
        if not M.synced then
            center.Text, center.TextSize = "⏳", 44
            r.AssemblyLinearVelocity = Vector3.zero
            r.CFrame = CF(spawnCF.Position) * r.CFrame.Rotation
        elseif t < M.freeze then
            center.Text = tostring(math.ceil(M.freeze - t))
            local part1 = (M.freeze - t) % 1
            center.TextSize = 44 + math.floor(part1 * 30)
            r.AssemblyLinearVelocity = Vector3.zero
            r.CFrame = CF(spawnCF.Position) * r.CFrame.Rotation
        else
            center.TextSize = 44
            center.Text = t < M.freeze + 0.8 and TT("fight") or (M.healAt and string.format("➕ %.1f", M.healAt - t) or "")
            if (M.trigger or M.firing) and not M.reloadAt and not M.healAt and t >= M.nextShot then
                if M.ammo[M.cur] > 0 then shoot() else reload() end
            end
        end
        M.trigger = false

        -- أسلحة وعلاج على الأرض
        local theirs = M.enemy and M.enemy.pk or {}
        for i, p in ipairs(M.picks) do
            local key = "s" .. i
            local ready = t - math.max(M.me.pk[key] or 0, theirs[key] or 0) > 10
            p.model:PivotTo(CF(p.pos + V3(0, ready and math.sin(t * 3 + i) * 0.25 or -500, 0)) * ANG(0, t * 1.5, 0))
            p.beam.Transparency = ready and 0.55 or 1
            pickDots[i].Visible = ready
            if ready and M.synced and t >= M.freeze and (r.Position - p.pos).Magnitude < 4.5 then
                if p.kind == "med" then
                    if M.meds < 3 then M.meds += 1 M.me.pk[key] = t announce("+1 ➕", RGB(120, 255, 150)) play(SND.click, 1, 1) end
                elseif not table.find(M.slots, p.kind) then
                    give(p.kind)
                    M.me.pk[key] = t
                    announce("+ " .. WEAPONS[p.kind].name:upper())
                end
            end
        end

        -- الدم = ضرر الخصم في نفس الجولة
        local en = M.enemy
        local taken = (en and en.r == M.me.r) and en.dmg or 0
        local hp = math.clamp(100 - taken + M.healed, 0, 100)
        if hp < M.hp then
            flash.BackgroundTransparency = 0.65
            play(SND.hurt, 0.7, 1)
        end
        M.hp = hp
        flash.BackgroundTransparency = math.min(1, flash.BackgroundTransparency + dt * 2)
        hpFill.Size = UDim2.fromScale(hp / 100, 1)
        hpFill.BackgroundColor3 = hp > 35 and WHITE or RGB(255, 60, 50)
        hpText.Text = tostring(math.ceil(hp * 2))
        local mk, ok2 = en and en.deaths or 0, M.me.deaths
        myScore.Text, opScore.Text = tostring(mk), tostring(ok2)
        for i = 1, WIN_KILLS do
            myPips[i].BackgroundColor3, myPips[i].BackgroundTransparency = i <= mk and BLUE or WHITE, i <= mk and 0 or 0.82
            opPips[i].BackgroundColor3, opPips[i].BackgroundTransparency = i <= ok2 and FOE or WHITE, i <= ok2 and 0 or 0.82
        end
        local foeHp = math.clamp((en and en.hp or 100) / 100, 0, 1)
        opFill.Size, tagFill.Size = UDim2.fromScale(foeHp, 1), UDim2.fromScale(foeHp, 1)
        if M.me.hp ~= hp then
            M.me.hp = hp
            if M.link then M.link.dirty = true end
        end
        medCount.Text, glooCount.Text = tostring(M.meds), tostring(M.gloos)
        for i, s in ipairs(slotUI) do
            s.ammo.TextColor3 = (M.ammo[i] or 99) <= 3 and FOE or ORANGE
            s.ammo.Text = M.slots[i] and ((M.cur == i and M.reloadAt) and "..." or tostring(M.ammo[i])) or ""
        end
        if hp <= 0 then
            M.me.deaths += 1
            burst(r.Position, RED, 16)
            if M.link then M.link.dirty = true end
            if M.me.deaths >= WIN_KILLS then endMatch(TT("lose")) else newRound() end
        end
    end)

    -- ===== المزامنة =====
    M.link = openLink(id, oppId, M.me, function(data)
        if match ~= M then return end
        local oldDeaths = M.enemy and M.enemy.deaths or 0
        M.enemy = table.clone(data)
        M.lastSeen = now()
        if data.shot ~= M.seenShot and data.a and data.b then
            M.seenShot = data.shot
            local w = WEAPONS[data.w] or WEAPONS.pistol
            local a, b = V3(data.a[1], data.a[2], data.a[3]), V3(data.b[1], data.b[2], data.b[3])
            tracer(a, b)
            M.spotted = now() + 2
            local er = enemyChar()
            play(SND.shot, 1, w.pitch, er and er:FindFirstChild("HumanoidRootPart"))
        end
        if data.gl and data.gl.n ~= M.seenGloo and data.gl.p then
            M.seenGloo = data.gl.n
            makeWall(table.unpack(data.gl.p))
        end
        if data.deaths >= WIN_KILLS then endMatch(TT("win"), true) return end
        if data.quit then endMatch(TT("left")) return end
        if data.deaths > oldDeaths then
            local p = Players:GetPlayerByUserId(oppId)
            local er = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if er then burst(er.Position, RGB(255, 190, 40), 18) end
            announce("☠ " .. (p and p.DisplayName or ""))
            newRound(data.rs and math.max(data.rs, now() + 1))
        end
    end)
    task.delay(3.5, function() -- يوضح نوع الاتصال
        if match == M then announce(M.link.live and "⚡ LIVE" or "REST (أبطأ)", M.link.live and GLOW or ORANGE) end
    end)
    task.spawn(function()
        while match == M and alive do
            if not Players:GetPlayerByUserId(oppId) or now() - (M.lastSeen or M.started) > 20 then
                endMatch(TT("left"))
                break
            end
            task.wait(1)
        end
    end)
end

----------------------------------------------------------------
-- دعوة التحدي (عند المستخدم)
----------------------------------------------------------------
local inviteGui
local function closeInvite()
    if inviteGui then inviteGui:Destroy() inviteGui = nil end
end

local function showInvite(m, owner)
    closeInvite()
    local sg = screen("CrypticDuelInvite", 1000)
    inviteGui = sg
    local f = new("Frame", {Size = UDim2.fromOffset(290, 165), Position = UDim2.new(0.5, -145, 0, -180)}, sg)
    skin(f, 18)
    round(new("ImageLabel", {Size = UDim2.fromOffset(58, 58), Position = UDim2.new(0.5, -29, 0, 10),
        Image = thumb(OWNER_ID), BackgroundColor3 = RGB(30, 34, 46)}, f), 30)
    label(f, string.format(TT("invite"), owner.DisplayName), UDim2.new(1, -20, 0, 36), UDim2.fromOffset(10, 72), 15).TextColor3 = GOLD
    local bar = new("Frame", {Size = UDim2.new(1, -40, 0, 3), Position = UDim2.fromOffset(20, 111), BackgroundColor3 = GLOW, BorderSizePixel = 0}, f)
    local function answer(st)
        closeInvite()
        task.spawn(function()
            local ok, cur = db("GET", "m/" .. JOB)
            if ok and cur and cur.id == m.id and cur.st == "invite" then
                local at = now() + 4.5
                if db("PATCH", "m/" .. JOB, {st = st, at = at}) and st == "accepted" then
                    startMatch(m.id, OWNER_ID, at)
                end
            end
        end)
    end
    button(f, TT("accept"), UDim2.fromOffset(128, 36), UDim2.fromOffset(12, 120), RGB(0, 135, 82), function() answer("accepted") end)
    button(f, TT("decline"), UDim2.fromOffset(128, 36), UDim2.fromOffset(150, 120), RED, function() answer("declined") end)
    f:TweenPosition(UDim2.new(0.5, -145, 0, 70), Enum.EasingDirection.Out, Enum.EasingStyle.Back, 0.4, true)
    game:GetService("TweenService"):Create(bar, TweenInfo.new(20, Enum.EasingStyle.Linear), {Size = UDim2.fromOffset(0, 3)}):Play()
    play(SND.hit, 1, 0.9)
    task.delay(20, function() if inviteGui == sg then closeInvite() end end)
end

----------------------------------------------------------------
-- لوحة المالك
----------------------------------------------------------------
local panelGui
local function ownerPanel()
    local sg = screen("CrypticDuelPanel", 998)
    panelGui = sg
    local ar = lang():sub(1, 2) == "ar"
    local W, H = 310, 276

    local f = new("Frame", {Size = UDim2.fromOffset(W, H), Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2), Active = true}, sg)
    skin(f)
    local head = new("Frame", {Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, Active = true}, f)
    local title = label(head, "⚔️ " .. TT("title"), UDim2.new(1, -96, 0, 26), UDim2.fromOffset(14, 5), 17)
    title.Font, title.TextColor3, title.TextXAlignment = Enum.Font.GothamBlack, GOLD, Enum.TextXAlignment.Left
    local conn = label(head, "● ...", UDim2.new(1, -96, 0, 16), UDim2.fromOffset(14, 30), 11)
    conn.TextColor3, conn.TextXAlignment, conn.Font = SUB, Enum.TextXAlignment.Left, Enum.Font.Gotham
    new("Frame", {Size = UDim2.new(1, -24, 0, 1), Position = UDim2.fromOffset(12, 51), BorderSizePixel = 0,
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.85}, f)

    local list = new("ScrollingFrame", {Size = UDim2.new(1, -16, 1, -104), Position = UDim2.fromOffset(8, 58),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = GOLD,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, f)
    new("UIListLayout", {Padding = UDim.new(0, 6)}, list)

    local status = label(f, "", UDim2.new(1, -20, 0, 34), UDim2.new(0, 10, 1, -42), 12)
    status.TextColor3 = SUB

    -- ===== السحب (للوحة وللزر المصغر) =====
    local function drag(handle, target, onTap)
        local active, start, origin, moved
        handle.InputBegan:Connect(function(i)
            if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            active, start, origin, moved = i, i.Position, target.Position, false
            local c
            c = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    c:Disconnect()
                    active = nil
                    if not moved and onTap then onTap() end
                end
            end)
        end)
        table.insert(rootConns, UIS.InputChanged:Connect(function(i)
            if active and (i == active or i.UserInputType == Enum.UserInputType.MouseMovement) then
                local d = i.Position - start
                if d.Magnitude > 6 then moved = true end
                if moved then
                    target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
                end
            end
        end))
    end

    local bubble = new("TextButton", {Size = UDim2.fromOffset(52, 52), Position = UDim2.new(0, 16, 0.3, 0),
        Text = "⚔️", TextSize = 24, Visible = false, BackgroundColor3 = CARD, AutoButtonColor = false}, sg)
    round(bubble, 26)
    new("UIStroke", {Color = GOLD, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, bubble)
    addIcon(bubble, "swords", 0.66, GOLD, function() bubble.Text = "" end)
    drag(head, f)
    drag(bubble, bubble, function() bubble.Visible, f.Visible = false, true end)

    local mini = button(head, "—", UDim2.fromOffset(32, 32), UDim2.new(1, -40, 0, 9), CARD, function()
        f.Visible, bubble.Visible = false, true
    end)
    mini.TextColor3 = GOLD
    local refreshNow = true
    local shown = nil
    button(head, "⟳", UDim2.fromOffset(32, 32), UDim2.new(1, -78, 0, 9), CARD, function()
        refreshNow, shown = true, nil
    end).TextSize = 18

    -- ===== التحدي =====
    local pending
    local cancel
    local function setStatus(text, waiting)
        status.Text = text
        status.Size = UDim2.new(1, waiting and -110 or -20, 0, 34)
        cancel.Visible = waiting == true
    end
    cancel = button(f, TT("cancel"), UDim2.fromOffset(88, 32), UDim2.new(1, -98, 1, -40), RED, function()
        if pending then
            pending = nil
            setStatus("")
            task.spawn(db, "DELETE", "m/" .. JOB)
        end
    end)
    cancel.Visible = false

    local function challenge(uid)
        if match or pending then return end
        local m = {id = Http:GenerateGUID(false), target = uid, st = "invite", t = now()}
        pending = m
        setStatus(TT("wait"), true)
        task.spawn(function()
            local sent, _, err = db("PUT", "m/" .. JOB, m)
            if not sent then
                pending = nil
                setStatus("Firebase: " .. tostring(err))
                return
            end
            while alive and pending == m do
                task.wait(0.25)
                local ok, cur = db("GET", "m/" .. JOB)
                if pending ~= m then return end
                if ok and cur and cur.id == m.id and cur.st == "accepted" then
                    pending = nil
                    setStatus("")
                    startMatch(m.id, uid, cur.at)
                elseif ok and cur and cur.st == "declined" then
                    pending = nil
                    setStatus(TT("declined"))
                elseif now() - m.t > 22 then
                    pending = nil
                    setStatus(TT("noresp"))
                    db("DELETE", "m/" .. JOB)
                end
            end
        end)
    end

    local function clearList()
        for _, ch in ipairs(list:GetChildren()) do
            if not ch:IsA("UIListLayout") then ch:Destroy() end
        end
    end

    local function card(p, code)
        local row = new("Frame", {Size = UDim2.new(1, -6, 0, 54), BackgroundColor3 = CARD, BackgroundTransparency = 0.25}, list)
        round(row, 12)
        local av = new("ImageLabel", {Size = UDim2.fromOffset(42, 42), Position = UDim2.fromOffset(6, 6),
            Image = thumb(p.UserId), BackgroundColor3 = RGB(30, 24, 42)}, row)
        round(av, 21)
        new("UIStroke", {Color = GOLD, Thickness = 1.5}, av)
        local name = label(row, p.DisplayName, UDim2.new(1, -144, 0, 20), UDim2.fromOffset(56, 8), 13)
        local user = label(row, "@" .. p.Name .. "  •  " .. code:upper(), UDim2.new(1, -144, 0, 16), UDim2.fromOffset(56, 29), 10)
        for _, l in ipairs({name, user}) do
            l.TextXAlignment, l.TextWrapped, l.TextTruncate = Enum.TextXAlignment.Left, false, Enum.TextTruncate.AtEnd
        end
        user.TextColor3, user.Font = SUB, Enum.Font.Gotham
        local go = button(row, TT("challenge"), UDim2.fromOffset(76, 34), UDim2.new(1, -82, 0, 10), GOLD, function()
            challenge(p.UserId)
        end)
        go.TextColor3 = RGB(30, 20, 36)
    end

    task.spawn(function()
        local lastPoll = 0
        while alive do
            sg.Enabled = match == nil -- نخفي اللوحة وقت القتال
            if refreshNow or os.clock() - lastPoll >= 4 then
                refreshNow, lastPoll = false, os.clock()
                local ok, data, err = db("GET", "p/" .. JOB)
                if not alive then break end
                if not ok then
                    conn.Text, conn.TextColor3 = "● Firebase " .. tostring(err), RGB(255, 95, 95)
                    local why
                    if err == 401 or err == 403 then
                        why = ar and "القاعدة ترفض الوصول.\nافتح Rules في Firebase وانشر القواعد (Publish)"
                            or "Permission denied.\nPublish the Firebase Rules"
                    else
                        why = (ar and "تعذر الاتصال بالقاعدة\n" or "Cannot reach the database\n") .. tostring(err):sub(1, 90)
                    end
                    if shown ~= why then
                        shown = why
                        clearList()
                        label(list, why, UDim2.new(1, -6, 0, 100), UDim2.new(), 12).TextColor3 = RGB(255, 140, 140)
                    end
                else
                    local found = {}
                    for uid, info in pairs(type(data) == "table" and data or {}) do
                        local p = Players:GetPlayerByUserId(tonumber(uid) or 0)
                        if p and p ~= LP and now() - (info.t or 0) < 75 then table.insert(found, {p, info.l or "?"}) end
                    end
                    table.sort(found, function(a, b) return a[1].UserId < b[1].UserId end)
                    conn.TextColor3 = GLOW
                    conn.Text = string.format(ar and "● متصل  |  اللاعبين %d  |  بالسكربت %d" or "● Online  |  players %d  |  script %d",
                        #Players:GetPlayers(), #found)
                    local sig = "ok"
                    for _, v in ipairs(found) do sig ..= v[1].UserId .. v[2] .. "," end
                    if sig ~= shown then
                        shown = sig
                        clearList()
                        if #found == 0 then
                            label(list, "👥", UDim2.new(1, -6, 0, 50), UDim2.new(), 32)
                            label(list, TT("none"), UDim2.new(1, -6, 0, 40), UDim2.new(), 13).TextColor3 = SUB
                        end
                        for _, v in ipairs(found) do card(v[1], v[2]) end
                    end
                end
            end
            task.wait(0.3)
        end
    end)
end

----------------------------------------------------------------
-- التشغيل
----------------------------------------------------------------
env.CrypticDuel_Stop = function()
    alive = false
    endMatch()
    closeInvite()
    if panelGui then panelGui:Destroy() end
    for _, c in ipairs(rootConns) do c:Disconnect() end
end

if IS_OWNER then
    ownerPanel()
else
    task.spawn(function()
        local lastBeat, lastInvite = 0, nil
        while alive do
            local owner = Players:GetPlayerByUserId(OWNER_ID)
            -- ما في أي طلب لـ Firebase إلا لو المالك معك بنفس السيرفر
            if owner and not match then
                if now() - lastBeat > 30 then
                    local ok, _, err = db("PUT", "p/" .. JOB .. "/" .. LP.UserId, {t = now(), l = lang()})
                    if ok then lastBeat = now() else warn("Cryptic Duel: Firebase " .. tostring(err)) end
                end
                local ok, m = db("GET", "m/" .. JOB)
                if ok and type(m) == "table" and m.st == "invite" and m.target == LP.UserId
                    and m.id ~= lastInvite and now() - m.t < 20 then
                    lastInvite = m.id
                    showInvite(m, owner)
                end
            elseif not owner then
                lastBeat = 0
                closeInvite()
            end
            task.wait(2.5)
        end
    end)
end

return true
