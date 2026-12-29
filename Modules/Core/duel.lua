-- [[ Cryptic Hub - 1v1 Duel | Modules/Core/duel.lua | يتحمل تلقائياً ]]
local env = (getgenv and getgenv()) or {}

----------------------------------------------------------------
-- الإعدادات
----------------------------------------------------------------
local FIREBASE_URL = "https://hiidkkd-default-rtdb.firebaseio.com" -- رابط القاعدة (بدون / بالآخر)
local OWNERS = {[3875086037] = true, [7536106759] = true} -- حسابات المالك
local ROUNDS, NEED = 3, 2 -- 3 جولات، أول واحد يفوز بجولتين

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Http = game:GetService("HttpService")
local Debris = game:GetService("Debris")
local Tween = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer
local IS_OWNER = OWNERS[LP.UserId] == true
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
local DRAW = {ar = "تعادل!", ru = "НИЧЬЯ", pt = "EMPATE", es = "EMPATE", fr = "ÉGALITÉ", id = "SERI", fil = "TABLA", tr = "BERABERE",
    hi = "बराबरी", de = "UNENTSCHIEDEN", nl = "GELIJKSPEL", pl = "REMIS", uk = "НІЧИЯ", it = "PAREGGIO", vi = "HÒA", th = "เสมอ",
    zh = "平局", tw = "平手", ko = "무승부", ja = "引き分け"}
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
    boom = "rbxasset://sounds/action_jump_land.mp3", whoosh = "rbxasset://sounds/swordlunge.wav",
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
local WEAPONS = {}
local ARSENAL = {"ak", "m4", "mp5", "uzi", "m1887", "spas", "awm", "kar98", "m249", "minigun", "plasma", "deagle", "katana"}
do
    local function W(id, name, dmg, delay, mag, pellets, spread, len, pitch, reload, range, color, extra)
        local w = {name = name, dmg = dmg, delay = delay, mag = mag, pellets = pellets, spread = spread, len = len,
            pitch = pitch, reload = reload, range = range, color = color, sound = ""} -- sound: حط rbxassetid://
        for k, v in pairs(extra or {}) do w[k] = v end
        WEAPONS[id] = w
    end
    W("pistol", "G18", 11, 0.2, 15, 1, 0.012, 1.3, 1.8, 1.0, 60, RGB(150, 155, 170), {one = true})
    W("deagle", "DEAGLE", 30, 0.45, 7, 1, 0.008, 1.7, 0.9, 1.3, 90, RGB(215, 220, 230), {one = true})
    W("uzi", "UZI", 7, 0.065, 32, 1, 0.034, 1.6, 2.2, 1.2, 45, RGB(90, 95, 110), {one = true, clip = "long"})
    W("mp5", "MP5", 9, 0.085, 35, 1, 0.022, 2.1, 1.8, 1.4, 60, RGB(70, 200, 255), {clip = "curve", stock = true})
    W("ak", "AK47", 14, 0.13, 30, 1, 0.018, 2.7, 1.2, 1.7, 110, RGB(230, 140, 40), {clip = "curve", stock = true, wood = true})
    W("m4", "M4A1", 12, 0.1, 30, 1, 0.012, 2.7, 1.45, 1.6, 120, RGB(120, 200, 110), {clip = "curve", stock = true, scope = "dot"})
    W("m1887", "M1887", 11, 0.8, 4, 8, 0.065, 2.7, 0.6, 1.7, 28, RGB(230, 70, 60), {stock = true, wood = true, pump = true})
    W("spas", "SPAS-12", 9, 0.55, 8, 7, 0.075, 3.0, 0.7, 2.3, 32, RGB(255, 120, 60), {stock = true, pump = true})
    W("awm", "AWM", 90, 1.4, 5, 1, 0.001, 3.9, 0.45, 2.4, 400, RGB(80, 255, 140), {clip = "box", stock = true, scope = "big", bolt = true})
    W("kar98", "KAR98", 60, 1.0, 5, 1, 0.002, 3.6, 0.55, 2.0, 300, RGB(190, 140, 80), {stock = true, wood = true, scope = "big", bolt = true})
    W("m249", "M249", 10, 0.09, 80, 1, 0.03, 3.2, 1.0, 3.0, 100, RGB(170, 110, 255), {clip = "drum", stock = true, bipod = true})
    W("minigun", "MINIGUN", 7, 0.05, 120, 1, 0.045, 3.0, 1.55, 3.6, 70, RGB(255, 210, 60), {clip = "drum", gatling = true})
    W("plasma", "PLASMA", 26, 0.28, 16, 1, 0.006, 2.5, 2.8, 1.8, 160, RGB(0, 240, 255), {energy = true, stock = true})
    W("katana", "KATANA", 40, 0.55, 1, 1, 0, 1.2, 1.0, 0.1, 10, RGB(200, 230, 255), {one = true, melee = true})
    W("gold", "GOLD AK", 20, 0.11, 45, 1, 0.008, 2.9, 1.1, 1.2, 180, RGB(255, 205, 50), {clip = "curve", stock = true, wood = true})
end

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
    local DARK, BLACK = RGB(52, 55, 62), RGB(22, 23, 27)
    local WOOD = RGB(128, 82, 46)
    if id == "gold" then DARK, WOOD = RGB(255, 200, 50), RGB(150, 100, 20) end
    local function p(size, cf, color, mat) return part(m, size, cf, color, mat or Enum.Material.Metal) end
    local n, main = w.len
    if w.melee then
        main = p(V3(0.26, 0.3, 1.3), CF(), BLACK, Enum.Material.Fabric)
        p(V3(0.6, 0.6, 0.12), CF(0, 0, -0.7), RGB(235, 190, 60))
        p(V3(0.1, 0.34, 3.8), CF(0, 0, -2.7), RGB(225, 232, 240))
        p(V3(0.12, 0.08, 3.8), CF(0, -0.18, -2.7), w.color, Enum.Material.Neon)
    else
        main = p(V3(0.38, 0.52, n), CF(), DARK)
        p(V3(0.4, 0.16, n * 0.8), CF(0, 0.32, -n * 0.05), BLACK)
        if w.gatling then
            for i = 0, 5 do
                local a = i * math.pi / 3
                p(V3(0.13, 0.13, n * 0.95), CF(math.cos(a) * 0.24, math.sin(a) * 0.24, -n * 0.9), BLACK)
            end
            p(V3(0.66, 0.66, 0.18), CF(0, 0, -n * 1.3), w.color)
        else
            p(V3(0.18, 0.18, n * 0.6), CF(0, 0.12, -n * 0.78), BLACK)
            p(V3(0.28, 0.28, 0.3), CF(0, 0.12, -n * 1.08), DARK)
        end
        p(V3(0.3, 0.8, 0.34), CF(0, -0.55, n * 0.25) * ANG(-0.28, 0, 0), BLACK)
        p(V3(0.41, 0.12, n * 0.5), CF(0, 0.03, -n * 0.1), w.color, w.energy and Enum.Material.Neon or Enum.Material.SmoothPlastic)
        if w.clip == "curve" then
            p(V3(0.28, 0.55, 0.42), CF(0, -0.45, -n * 0.14) * ANG(0.2, 0, 0), w.color)
            p(V3(0.28, 0.5, 0.42), CF(0, -0.9, -n * 0.2) * ANG(0.5, 0, 0), w.color)
        elseif w.clip == "long" then
            p(V3(0.24, 1.2, 0.3), CF(0, -0.95, n * 0.25), w.color)
        elseif w.clip == "box" then
            p(V3(0.3, 0.45, 0.6), CF(0, -0.42, -n * 0.1), BLACK)
        elseif w.clip == "drum" then
            local d = p(V3(0.5, 0.95, 0.95), CF(0, -0.6, -n * 0.1), RGB(60, 74, 44))
            d.Shape = Enum.PartType.Cylinder
        end
        if w.wood or w.pump then p(V3(0.44, 0.38, n * 0.28), CF(0, -0.12, -n * 0.55), WOOD, Enum.Material.Wood) end
        if w.stock then
            p(V3(0.3, 0.42, n * 0.3), CF(0, -0.08, n * 0.65), w.wood and WOOD or DARK)
            p(V3(0.34, 0.66, 0.2), CF(0, -0.18, n * 0.65 + n * 0.16), BLACK)
        end
        if w.scope == "big" then
            p(V3(0.32, 0.32, 1.3), CF(0, 0.7, 0), BLACK)
            p(V3(0.38, 0.38, 0.08), CF(0, 0.7, -0.68), w.color, Enum.Material.Neon)
            p(V3(0.14, 0.3, 0.14), CF(0, 0.47, 0.3), DARK)
        elseif w.scope == "dot" then
            p(V3(0.24, 0.3, 0.4), CF(0, 0.55, 0), BLACK)
            p(V3(0.08, 0.08, 0.05), CF(0, 0.58, -0.22), RGB(255, 40, 40), Enum.Material.Neon)
        end
        if w.bipod then
            for _, x in ipairs({-0.3, 0.3}) do p(V3(0.1, 0.8, 0.1), CF(x, -0.35, -n * 0.85) * ANG(0, 0, x), BLACK) end
        end
        if w.energy then
            for k = 0, 2 do p(V3(0.5, 0.5, 0.1), CF(0, 0.12, -n * (0.65 + k * 0.16)), w.color, Enum.Material.Neon) end
        end
    end
    for _, x in ipairs(m:GetChildren()) do x.CanCollide, x.CanQuery = false, false end
    m.PrimaryPart = main
    return m
end

----------------------------------------------------------------
-- المباراة
----------------------------------------------------------------
local CENTER = V3(0, 7000, 0)
local HALF = 52
local ROUND_TIME = 90 -- وقت الجولة بالثواني
local BUY = 10 -- ثواني اختيار السلاح
local Mat = Enum.Material
local match = nil

local PICKS = {{"med", -38, 0}, {"med", 38, 0}, {"nade", 0, -25}, {"nade", 0, 25}}
local DROPS = {{0, 0}, {-27, 0}, {27, 0}}

-- نفس توزيع القتال في كل المابات (3 ممرات ومتماثل)، والشكل يتغير حسب الثيم
-- {النوع, x, z, دوران} والنسخة المعكوسة تنضاف تلقائياً
local LAYOUT = {}
for _, o in ipairs({
    {"shield", 0, 34},                                  -- ساتر أمام القاعدة
    {"div", -18, 18}, {"div", 18, 18},                  -- فواصل الممرات
    {"low", 0, 13},                                     -- ساتر الوسط
    {"tall", -35, 17}, {"low", -30, -7}, {"low", 33, 31, 90}, {"tall", 40, -39},
}) do
    table.insert(LAYOUT, o)
    table.insert(LAYOUT, {o[1], -o[2], -o[3], o[4] or 0})
end
local SIZES = {shield = {14, 4, RGB(235, 200, 90)}, div = {3, 18, RGB(225, 225, 230)}, low = {9, 4, RGB(190, 150, 100)},
    tall = {10, 10, RGB(150, 110, 80)}}

local MAPS = { -- asset = "rbxassetid://..." يستبدل الماب المبني بماب من Studio
    {name = "WAREHOUSE", asset = "", theme = "ware", floor = RGB(98, 100, 108), floorMat = Mat.Concrete, wall = RGB(78, 86, 100), wallMat = Mat.Metal,
        roof = RGB(44, 48, 58), trim = RGB(255, 172, 40), time = 14, ambient = RGB(138, 136, 146), tint = RGB(238, 244, 255), layout = LAYOUT},
    {name = "DESERT TEMPLE", asset = "", theme = "desert", floor = RGB(206, 174, 120), floorMat = Mat.Sand, wall = RGB(188, 146, 98), wallMat = Mat.Sandstone,
        roof = RGB(120, 84, 54), trim = RGB(40, 170, 170), time = 16, ambient = RGB(150, 126, 104), tint = RGB(255, 240, 220), layout = LAYOUT},
    {name = "SNOW LODGE", asset = "", theme = "snow", floor = RGB(232, 240, 250), floorMat = Mat.Snow, wall = RGB(108, 74, 52), wallMat = Mat.WoodPlanks,
        roof = RGB(70, 48, 36), trim = RGB(90, 200, 255), time = 0, ambient = RGB(120, 134, 166), tint = RGB(226, 238, 255), layout = LAYOUT},
}

local function buildArena(folder, map)
    local th, H, TOP = map.theme, HALF, 28
    local function at(size, cf, color, mat) return part(folder, size, CF(CENTER) * cf, color, mat) end
    local function deco(p) p.CanCollide, p.CanQuery, p.CastShadow = false, false, false return p end
    local function neon(size, cf, color) return deco(at(size, cf, color, Mat.Neon)) end
    local function light(p, color, range, bright) new("PointLight", {Color = color, Range = range, Brightness = bright or 1.6}, p) end
    local function darker(c, k) return c:Lerp(RGB(0, 0, 0), k) end

    -- أرضية، جدران، سقف مقفل
    at(V3(H * 2, 4, H * 2), CF(0, -2, 0), map.floor, map.floorMat)
    for i = 0, 3 do
        local r = ANG(0, math.pi / 2 * i, 0)
        at(V3(H * 2 + 8, TOP, 4), r * CF(0, TOP / 2, -H - 2), map.wall, map.wallMat).CastShadow = false
        deco(at(V3(H * 2, 3, 0.6), r * CF(0, 1.5, -H + 0.3), darker(map.wall, 0.35), map.wallMat))
        deco(at(V3(H * 2, 1.4, 0.9), r * CF(0, 17, -H + 0.45), darker(map.wall, 0.25), map.wallMat))
        neon(V3(H * 2, 0.35, 0.2), r * CF(0, 3.3, -H + 0.65), map.trim)
        for x = -39, 39, 13 do
            at(V3(2, TOP, 1.6), r * CF(x, TOP / 2, -H + 0.8), darker(map.wall, 0.18), map.wallMat)
            deco(at(V3(2.8, 1.2, 2.2), r * CF(x, TOP - 0.6, -H + 1.1), darker(map.wall, 0.4), map.wallMat))
        end
        for _, x in ipairs({-26, 26}) do light(neon(V3(1.2, 2, 0.6), r * CF(x, 12, -H + 0.6), map.trim), map.trim, 24) end
        for _, x in ipairs({-32.5, -6.5, 19.5}) do
            if th == "ware" then -- أنابيب ومراوح تهوية
                deco(at(V3(11, 0.9, 0.9), r * CF(x, 20.5, -H + 0.9), RGB(150, 80, 50), Mat.CorrodedMetal)).Shape = Enum.PartType.Cylinder
                deco(at(V3(5, 4, 0.3), r * CF(x, 10, -H + 0.2), RGB(40, 44, 52), Mat.DiamondPlate))
                for k = -1, 1 do deco(at(V3(4.4, 0.35, 0.2), r * CF(x, 10 + k, -H + 0.4), RGB(120, 126, 138), Mat.Metal)) end
            elseif th == "desert" then -- أقواس وأعلام قماش
                deco(at(V3(6, 9, 0.3), r * CF(x, 7.5, -H + 0.2), darker(map.wall, 0.45), Mat.Sandstone))
                deco(at(V3(0.3, 6, 6), r * CF(x, 12, -H + 0.2) * ANG(0, math.pi / 2, 0), darker(map.wall, 0.45), Mat.Sandstone)).Shape = Enum.PartType.Cylinder
                deco(at(V3(3, 7, 0.2), r * CF(x + 6.5, 20, -H + 1.8), i % 2 == 0 and RGB(170, 50, 45) or map.trim, Mat.Fabric))
            else -- شبابيك ليلية وحبال إنارة
                deco(at(V3(6, 6, 0.3), r * CF(x, 10, -H + 0.2), RGB(36, 56, 100), Mat.Glass))
                deco(at(V3(6.6, 0.4, 0.5), r * CF(x, 10, -H + 0.4), RGB(225, 230, 240), Mat.WoodPlanks))
                deco(at(V3(0.4, 6.6, 0.5), r * CF(x, 10, -H + 0.4), RGB(225, 230, 240), Mat.WoodPlanks))
                for k = -5, 5, 2 do
                    neon(V3(0.45, 0.45, 0.45), r * CF(x + k, 15.6 - math.cos(k / 5 * 1.4) * 0.9, -H + 1.2),
                        ({RGB(255, 80, 80), RGB(255, 215, 80), RGB(90, 200, 255), RGB(90, 230, 120)})[(k + 5) / 2 % 4 + 1])
                end
                for k = -5, 5, 1.6 do deco(at(V3(0.4, 1 + (k * 7) % 2, 0.4), r * CF(x + k, 6.6 - ((k * 7) % 2) / 2, -H + 0.8), RGB(200, 235, 255), Mat.Ice)) end
            end
        end
        local sign = deco(at(V3(20, 5, 0.3), r * CF(0, 23, -H + 1.8), RGB(16, 18, 24), Mat.Metal))
        local sg = new("SurfaceGui", {Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 30}, sign)
        local t = label(sg, map.name, UDim2.fromScale(1, 1), UDim2.new(), 80)
        t.TextColor3, t.Font = map.trim, Enum.Font.GothamBlack
    end
    local roof = at(V3(H * 2 + 8, 2, H * 2 + 8), CF(0, TOP + 1, 0), map.roof, th == "ware" and Mat.Metal or Mat.WoodPlanks)
    roof.CastShadow = false
    for z = -39, 39, 19.5 do
        deco(at(V3(H * 2, 1.4, 1.4), CF(0, TOP - 0.7, z), darker(map.roof, 0.35), th == "ware" and Mat.Metal or Mat.Wood))
    end
    for _, x in ipairs({-27, 0, 27}) do
        for _, z in ipairs({-29, 0, 29}) do
            deco(at(V3(0.2, 3, 0.2), CF(x, TOP - 1.5, z), RGB(30, 30, 34), Mat.Metal))
            light(neon(V3(3.4, 0.6, 3.4), CF(x, TOP - 3.3, z), th == "snow" and RGB(255, 224, 170) or RGB(255, 244, 220)),
                RGB(255, 232, 200), 40, th == "snow" and 1.3 or 1.6)
        end
    end

    -- خطوط الممرات وقواعد الفريقين
    for _, x in ipairs({-18, 18}) do
        for z = -48, 48, 8 do neon(V3(0.4, 0.08, 4), CF(x, 0.06, z), map.trim).Transparency = 0.45 end
    end
    for _, side in ipairs({-1, 1}) do
        local team = side == -1 and RGB(70, 150, 255) or RGB(255, 80, 70)
        deco(at(V3(26, 0.1, 10), CF(0, 0.07, side * (H - 5)), darker(team, 0.25), Mat.Fabric))
        neon(V3(26, 0.12, 0.5), CF(0, 0.1, side * (H - 10)), team)
        for _, x in ipairs({-9, 9}) do deco(at(V3(4, 9, 0.2), CF(x, 13, side * (H - 1.8)), team, Mat.Fabric)) end
    end

    -- السواتر
    for _, o in ipairs(map.layout) do
        local kind, x, z = o[1], o[2], o[3]
        local base = CF(x, 0, z) * ANG(0, math.rad(o[4] or 0), 0)
        local function p(size, cf, c, m) return at(size, base * cf, c, m) end
        local function d(size, cf, c, m) return deco(p(size, cf, c, m)) end
        if th == "ware" then
            local blue, red, wood = RGB(46, 98, 150), RGB(170, 62, 48), RGB(160, 116, 70)
            if kind == "div" then -- رفوف بضاعة
                p(V3(0.6, 9, 18), CF(0, 4.5, 0), RGB(60, 66, 78), Mat.DiamondPlate)
                for _, dz in ipairs({-9, -3, 3, 9}) do p(V3(3, 10, 0.5), CF(0, 5, dz), RGB(230, 150, 40), Mat.Metal) end
                for _, y in ipairs({0.4, 3.6, 6.8}) do
                    p(V3(3, 0.4, 18), CF(0, y, 0), RGB(90, 96, 110), Mat.Metal)
                    for k = -1, 1 do
                        local h = 1.8 + (k + y) % 2 * 0.5
                        p(V3(2.6, h, 4.2), CF(0, y + 0.2 + h / 2, k * 6), (k + math.floor(y)) % 2 == 0 and wood or RGB(186, 148, 100), Mat.Cardboard)
                        d(V3(2.66, h + 0.04, 0.5), CF(0, y + 0.2 + h / 2, k * 6), RGB(230, 210, 170))
                    end
                end
            elseif kind == "tall" or kind == "shield" then -- كونتينرات
                local w, depth = SIZES[kind][1], kind == "tall" and 10 or 4
                local c = x < 0 and blue or red
                p(V3(w, 7, depth), CF(0, 3.5, 0), c, Mat.Metal)
                for dx = -w / 2 + 1, w / 2 - 1, 1.6 do d(V3(0.5, 6.4, depth + 0.3), CF(dx, 3.5, 0), darker(c, 0.25), Mat.Metal) end
                d(V3(w + 0.3, 0.4, depth + 0.3), CF(0, 7, 0), darker(c, 0.45), Mat.Metal)
                d(V3(w + 0.3, 0.4, depth + 0.3), CF(0, 0.2, 0), darker(c, 0.45), Mat.Metal)
                if kind == "tall" then p(V3(6, 4, 6), CF(0, 9.2, 0) * ANG(0, 0.4, 0), wood, Mat.WoodPlanks) end
            else -- صناديق
                for _, dx in ipairs({-2.3, 2.3}) do
                    p(V3(4.4, 4, 4), CF(dx, 2, 0), wood, Mat.WoodPlanks)
                    for _, y in ipairs({0.3, 3.7}) do d(V3(4.5, 0.5, 4.1), CF(dx, y, 0), darker(wood, 0.35), Mat.Wood) end
                    d(V3(0.5, 4.6, 4.12), CF(dx, 2, 0) * ANG(0, 0, 0.82), darker(wood, 0.35), Mat.Wood)
                end
            end
        elseif th == "desert" then
            local stone = RGB(204, 164, 112)
            if kind == "div" or kind == "shield" then
                local len = kind == "div" and 18 or 14
                local r = kind == "div" and ANG(0, 0, 0) or ANG(0, math.pi / 2, 0)
                p(V3(2.4, 8, len), r * CF(0, 4, 0), stone, Mat.Sandstone)
                d(V3(3.2, 0.8, len + 0.6), r * CF(0, 8.2, 0), darker(stone, 0.2), Mat.Sandstone)
                d(V3(3, 1, len + 0.3), r * CF(0, 0.5, 0), darker(stone, 0.3), Mat.Cobblestone)
                d(V3(2.55, 0.5, len), r * CF(0, 6, 0), map.trim, Mat.Marble)
                for k = -len / 2 + 1.5, len / 2 - 1.5, 3 do p(V3(3, 1.4, 1.6), r * CF(0, 9.3, k), stone, Mat.Sandstone) end
                for k = -len / 3, len / 3, len / 3 do d(V3(2.5, 2.6, 1.2), r * CF(0, 3.6, k), RGB(70, 46, 30), Mat.Wood) end
            elseif kind == "tall" then
                p(V3(10, 9, 10), CF(0, 4.5, 0), stone, Mat.Sandstone)
                d(V3(11, 1, 11), CF(0, 9.3, 0), darker(stone, 0.2), Mat.Sandstone)
                d(V3(10.2, 0.6, 10.2), CF(0, 7, 0), map.trim, Mat.Marble)
                d(V3(7, 6, 7), CF(0, 12, 0), darker(stone, 0.08), Mat.Sandstone)
                d(V3(8, 8, 8), CF(0, 15, 0), map.trim, Mat.Marble).Shape = Enum.PartType.Ball
                for s = 0, 3 do
                    local r = ANG(0, s * math.pi / 2, 0)
                    d(V3(3, 4.6, 0.3), r * CF(0, 2.6, -5.1), RGB(84, 54, 34), Mat.WoodPlanks)
                    d(V3(5, 0.25, 2.2), r * CF(0, 6, -5.8) * ANG(-0.35, 0, 0), RGB(170, 50, 45), Mat.Fabric)
                end
            else
                for row = 0, 2 do
                    for k = -1, (row == 2 and 0 or 1) do
                        p(V3(2.9, 1.3, 2.6), CF(k * 3 + (row == 2 and 1.5 or 0), 0.65 + row * 1.25, 0),
                            RGB(214, 190, 140):Lerp(RGB(172, 148, 104), (row + k) % 2), Mat.Fabric)
                    end
                end
                for _, dx in ipairs({-5.4, 5.4}) do
                    d(V3(2.4, 2.4, 2.4), CF(dx, 1.2, 0), RGB(176, 96, 56), Mat.Slate).Shape = Enum.PartType.Ball
                    d(V3(1, 0.8, 1), CF(dx, 2.6, 0), RGB(150, 80, 46), Mat.Slate)
                end
            end
        else
            local log, snow = RGB(138, 94, 60), RGB(244, 249, 255)
            if kind == "div" or kind == "shield" then
                local len = kind == "div" and 18 or 14
                local r = kind == "div" and ANG(0, 0, 0) or ANG(0, math.pi / 2, 0)
                p(V3(1.6, 8, len), r * CF(0, 4, 0), darker(log, 0.3), Mat.Wood)
                for y = 0.7, 7.1, 1.6 do d(V3(len + 0.8, 1.7, 1.7), r * CF(0.7, y, 0) * ANG(0, math.pi / 2, 0), log, Mat.Wood).Shape = Enum.PartType.Cylinder end
                for y = 0.7, 7.1, 1.6 do d(V3(len + 0.8, 1.7, 1.7), r * CF(-0.7, y, 0) * ANG(0, math.pi / 2, 0), darker(log, 0.1), Mat.Wood).Shape = Enum.PartType.Cylinder end
                d(V3(3.4, 0.7, len + 1), r * CF(0, 8.3, 0), snow, Mat.Snow)
            elseif kind == "tall" then
                p(V3(10, 8, 10), CF(0, 4, 0), log, Mat.WoodPlanks)
                for _, s in ipairs({-1, 1}) do
                    d(V3(11.6, 0.8, 7), CF(0, 10, s * 2.8) * ANG(s * 0.55, 0, 0), snow, Mat.Snow)
                end
                for s = 0, 3 do
                    local r = ANG(0, s * math.pi / 2, 0)
                    d(V3(3.4, 3, 0.3), r * CF(0, 4.4, -5.05), RGB(255, 204, 110), Mat.Neon)
                    d(V3(3.8, 0.35, 0.5), r * CF(0, 4.4, -5.15), darker(log, 0.4), Mat.Wood)
                    d(V3(0.35, 3.4, 0.5), r * CF(0, 4.4, -5.15), darker(log, 0.4), Mat.Wood)
                    d(V3(4.2, 0.5, 0.8), r * CF(0, 2.7, -5.2), snow, Mat.Snow)
                end
            else
                p(V3(9, 2.6, 3.4), CF(0, 1.3, 0), snow, Mat.Snow)
                for k = -1, 1 do d(V3(4.2, 3.4, 4.2), CF(k * 3, 2.2, 0), snow, Mat.Snow).Shape = Enum.PartType.Ball end
                local c = RGB(200, 40, 50)
                p(V3(2.4, 2.4, 2.4), CF(5.6, 1.2, 0), c, Mat.SmoothPlastic)
                d(V3(2.5, 2.5, 0.5), CF(5.6, 1.2, 0), RGB(255, 210, 70), Mat.Neon)
            end
        end
    end

    -- معلم الوسط (أعمدة رفيعة ما تعيق القتال)
    local pillar = th == "ware" and RGB(230, 150, 40) or th == "desert" and RGB(214, 180, 130) or RGB(110, 74, 50)
    for _, c in ipairs({{-8, -8}, {8, -8}, {-8, 8}, {8, 8}}) do
        at(V3(1.4, 11, 1.4), CF(c[1], 5.5, c[2]), pillar, th == "desert" and Mat.Marble or Mat.Wood)
        deco(at(V3(2.4, 0.7, 2.4), CF(c[1], 0.35, c[2]), darker(pillar, 0.3), Mat.Slate))
    end
    for _, c in ipairs({{0, -8, 17.4, 1.4}, {0, 8, 17.4, 1.4}, {-8, 0, 1.4, 17.4}, {8, 0, 1.4, 17.4}}) do
        at(V3(c[3], 1, c[4]), CF(c[1], 11.5, c[2]), darker(pillar, 0.2), Mat.Wood)
        neon(V3(c[3] * 0.94, 0.2, c[4] * 0.94), CF(c[1], 10.9, c[2]), map.trim)
    end
    local emblem = neon(V3(0.1, 10, 10), CF(0, 0.08, 0) * ANG(0, 0, math.pi / 2), map.trim)
    emblem.Shape, emblem.Transparency = Enum.PartType.Cylinder, 0.55

    -- زينة الزوايا
    for _, c in ipairs({{-1, -1}, {1, -1}, {-1, 1}, {1, 1}}) do
        local x, z = c[1] * (H - 6), c[2] * (H - 6)
        if th == "ware" then
            for _, o in ipairs({{0, 1.8, 0}, {-3, 1.8, 0}, {0, 1.8, -3}, {-1.4, 5.4, -1.4}}) do
                at(V3(3.6, 2.6, 2.6), CF(x + o[1] * c[1], o[2], z + o[3] * c[2]) * ANG(0, 0, math.pi / 2), RGB(160, 80, 46), Mat.CorrodedMetal).Shape = Enum.PartType.Cylinder
            end
        elseif th == "desert" then
            for k = 0, 4 do deco(at(V3(1.4, 2.8, 1.4), CF(x + k * 0.3 * c[1], 1.4 + k * 2.6, z), RGB(136, 100, 62), Mat.Wood)) end
            for k = 0, 5 do deco(at(V3(1.8, 0.3, 7), CF(x + 1.4 * c[1], 14, z) * ANG(0, k * math.pi / 3, 0) * CF(0, 0, -3) * ANG(-0.35, 0, 0), RGB(64, 138, 62), Mat.Grass)) end
        else
            for k = 0, 3 do
                local w = 8 - k * 1.8
                deco(at(V3(w, 2.4, w), CF(x, 3 + k * 2.2, z) * ANG(0, k * 0.5, 0), RGB(36, 102, 70), Mat.Grass))
                deco(at(V3(w * 0.8, 0.3, w * 0.8), CF(x, 4.3 + k * 2.2, z) * ANG(0, k * 0.5, 0), WHITE, Mat.Snow))
            end
            for _, b in ipairs({{3, 1.2}, {2.2, 3.4}, {1.5, 5}}) do
                deco(at(V3(b[1], b[1], b[1]), CF(x - 6 * c[1], b[2], z), WHITE, Mat.Snow)).Shape = Enum.PartType.Ball
            end
        end
    end
    if th == "snow" then
        local sky = deco(at(V3(H * 1.8, 1, H * 1.8), CF(0, TOP - 4, 0), WHITE))
        sky.Transparency = 1
        new("ParticleEmitter", {Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 90,
            Lifetime = NumberRange.new(5), Speed = NumberRange.new(4), EmissionDirection = Enum.NormalId.Bottom,
            Size = NumberSequence.new(0.25), LightEmission = 1}, sky)
    end
end

-- طبقة التفاصيل: بلاط، مخلفات، ممرات علوية، أشعة إنارة وغبار (نفس الشكل عند الاثنين)
local function polish(folder, map)
    local th, H, rng = map.theme, HALF, Random.new(#map.name * 977)
    local function deco(size, cf, color, mat, alpha)
        local p = part(folder, size, CF(CENTER) * cf, color, mat)
        p.CanCollide, p.CanQuery, p.CastShadow, p.Transparency = false, false, false, alpha or 0
        return p
    end
    local function shade(c, k) return k < 0 and c:Lerp(RGB(0, 0, 0), -k) or c:Lerp(WHITE, k) end
    -- أرضية بدرجات مختلفة
    local step = 13
    for ix = -4, 3 do
        for iz = -4, 3 do
            deco(V3(step - 0.25, 0.04, step - 0.25), CF(ix * step + step / 2, 0.02, iz * step + step / 2),
                shade(map.floor, rng:NextNumber(-0.11, 0.05)), map.floorMat)
        end
    end
    -- مخلفات صغيرة
    local bits = th == "ware" and {RGB(186, 148, 100), RGB(70, 74, 84), RGB(150, 80, 50)}
        or th == "desert" and {RGB(150, 120, 90), RGB(176, 96, 56), RGB(110, 130, 60)}
        or {WHITE, RGB(190, 215, 240), RGB(110, 74, 50)}
    for _ = 1, 110 do
        local x, z = rng:NextNumber(-H + 3, H - 3), rng:NextNumber(-H + 3, H - 3)
        deco(V3(rng:NextNumber(0.25, 1.4), rng:NextNumber(0.1, 0.35), rng:NextNumber(0.25, 1.1)),
            CF(x, 0.14, z) * ANG(0, rng:NextNumber(0, 6.28), 0), bits[rng:NextInteger(1, #bits)],
            th == "snow" and Mat.Snow or Mat.Slate)
    end
    -- ممر علوي بدرابزين حول الجدران
    local beam = th == "ware" and RGB(58, 64, 76) or th == "desert" and RGB(122, 86, 56) or RGB(96, 64, 44)
    local bm = th == "ware" and Mat.DiamondPlate or Mat.WoodPlanks
    for i = 0, 3 do
        local r = ANG(0, math.pi / 2 * i, 0)
        deco(V3(H * 2 - 8, 0.5, 4.2), r * CF(0, 14, -H + 3.4), beam, bm)
        deco(V3(H * 2 - 8, 0.25, 0.25), r * CF(0, 16.4, -H + 5.4), shade(beam, 0.25), Mat.Metal)
        for x = -45, 45, 5 do deco(V3(0.2, 2.2, 0.2), r * CF(x, 15.3, -H + 5.4), shade(beam, 0.15), Mat.Metal) end
        for x = -39, 39, 13 do deco(V3(0.6, 4.4, 0.6), r * CF(x, 12.2, -H + 3) * ANG(0.75, 0, 0), shade(beam, -0.2), bm) end
        for _, x in ipairs({-19.5, 19.5}) do -- حمولة فوق الممر
            deco(V3(3, 2.6, 2.6), r * CF(x, 15.6, -H + 2.8) * ANG(0, rng:NextNumber(-0.4, 0.4), 0),
                th == "snow" and RGB(200, 45, 55) or RGB(164, 118, 74), th == "snow" and Mat.SmoothPlastic or Mat.WoodPlanks)
        end
    end
    -- فتحات سقف وأشعة نازلة منها
    local ray = th == "snow" and RGB(150, 200, 255) or RGB(255, 226, 170)
    for _, c in ipairs({{-27, -15}, {27, 15}, {-12, 30}, {12, -30}}) do
        deco(V3(8, 0.2, 8), CF(c[1], 27.8, c[2]), ray, Mat.Neon, 0.25)
        for k = 0, 2 do
            deco(V3(5 + k * 2.2, 27, 0.05), CF(c[1], 14, c[2]) * ANG(0, k * math.pi / 3, 0.17), ray, Mat.Neon, 0.965)
        end
        local src = deco(V3(1, 1, 1), CF(c[1], 27, c[2]), ray, Mat.SmoothPlastic, 1)
        new("SpotLight", {Face = Enum.NormalId.Bottom, Angle = 70, Range = 40, Brightness = 2.5, Color = ray}, src)
    end
    local air = deco(V3(H * 1.7, 14, H * 1.7), CF(0, 9, 0), WHITE, Mat.SmoothPlastic, 1)
    new("ParticleEmitter", {Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = 18,
        Lifetime = NumberRange.new(6), Speed = NumberRange.new(0.4), SpreadAngle = Vector2.new(180, 180),
        Size = NumberSequence.new(0.12), Transparency = NumberSequence.new(0.6), LightEmission = 1}, air)
end

-- ماب مصمم في Studio: يتحمل من asset وإذا فشل نرجع للماب المبني بالكود
local function loadStudioMap(folder, map)
    if not map.asset or map.asset == "" then return false end
    local ok, objs = pcall(function() return game:GetObjects(map.asset) end)
    if not (ok and objs and objs[1]) then
        warn("Cryptic Duel: map failed to load " .. map.asset)
        return false
    end
    local model = Instance.new("Model")
    for _, o in ipairs(objs) do o.Parent = model end
    for _, o in ipairs(model:GetDescendants()) do
        if o:IsA("LuaSourceContainer") then
            o:Destroy() -- ما نشغل أي سكربت من داخل الماب
        elseif o:IsA("BasePart") then
            o.Anchored = true
        end
    end
    local origin = model:FindFirstChild("Origin", true) -- قطعة بنص الأرضية، سطحها هو الأرض
    local from
    if origin and origin:IsA("BasePart") then
        from = origin.Position + V3(0, origin.Size.Y / 2, 0)
    else
        local cf, size = model:GetBoundingBox()
        from = cf.Position - V3(0, size.Y / 2 - 1, 0)
    end
    model:PivotTo(model:GetPivot() + (CENTER - from))
    model.Parent = folder
    return true
end

local function buildMap(folder, map)
    if loadStudioMap(folder, map) then return end
    buildArena(folder, map)
    polish(folder, map)
end

local function mood(restore) -- إضاءة الغروب (عندك فقط) وترجع بعد القتال
    local Lighting = game:GetService("Lighting")
    local want = {ClockTime = 15.6, Brightness = 2.4, Ambient = RGB(110, 108, 118), OutdoorAmbient = RGB(150, 148, 150),
        ExposureCompensation = 0.1, FogStart = 500, FogEnd = 2000, FogColor = RGB(232, 170, 130), GlobalShadows = true}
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
        new("ColorCorrectionEffect", {Name = "CrypticDuelCC", Saturation = 0.18, Contrast = 0.12, TintColor = RGB(255, 250, 242)}, Lighting),
        new("BloomEffect", {Intensity = 0.5, Size = 20, Threshold = 1.3}, Lighting),
        new("SunRaysEffect", {Intensity = 0.08, Spread = 0.7}, Lighting),
    }) do
        table.insert(restore, function() fx:Destroy() end)
    end
end

local function applyTheme(map)
    local L2 = game:GetService("Lighting")
    L2.ClockTime, L2.Ambient, L2.OutdoorAmbient = map.time, map.ambient, map.ambient:Lerp(WHITE, 0.2)
    local cc = L2:FindFirstChild("CrypticDuelCC")
    if cc then cc.TintColor = map.tint end
end

local function myChar()
    local c = LP.Character
    if not c then return end
    return c, c:FindFirstChildOfClass("Humanoid"), c:FindFirstChild("HumanoidRootPart")
end

local function showResult(text, win, draw)
    local sg = screen("CrypticDuelResult", 1001)
    local band = new("Frame", {Size = UDim2.new(1, 0, 0, 96), Position = UDim2.fromScale(0, 0.28),
        BackgroundColor3 = RGB(10, 10, 14), BackgroundTransparency = 0.3, BorderSizePixel = 0}, sg)
    local l = label(band, win and "BOOYAH!" or text, UDim2.new(1, 0, 0, 62), UDim2.fromOffset(0, 6), 46)
    l.Font, l.TextColor3, l.TextStrokeTransparency = Enum.Font.GothamBlack, win and RGB(255, 190, 40) or WHITE, 0
    if draw then l.TextColor3 = RGB(255, 172, 40) end
    local badgeBox = new("Frame", {Size = UDim2.fromOffset(72, 72), Position = UDim2.new(0.5, -36, 0, -76), BackgroundTransparency = 1}, band)
    addIcon(badgeBox, draw and "swords" or win and "crown" or "skull", 1, (win or draw) and RGB(255, 190, 40) or RED)
    local zoom = new("UIScale", {Scale = 2.2}, l)
    game:GetService("TweenService"):Create(zoom, TweenInfo.new(0.45, Enum.EasingStyle.Back), {Scale = 1}):Play()
    label(band, win and text or "", UDim2.new(1, 0, 0, 22), UDim2.fromOffset(0, 68), 15)
    Debris:AddItem(sg, 4)
end

local function endMatch(text, win, draw)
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
    env.CrypticDuelGun = M.primary
    if M.host then task.delay(10, function() db("DELETE", "l/" .. M.id) end) end
    if text then showResult(text, win, draw) end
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
local function startMatch(id, oppId, at, host)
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
    buildMap(arena, MAPS[1])
    local M = {id = id, host = host, opp = oppId, folder = folder, conns = {}, restore = {}, returnCF = root.CFrame,
        fov = Workspace.CurrentCamera.FieldOfView, gui = screen("CrypticDuelHUD", 999),
        me = {r = 1, dmg = 0, deaths = 0, shot = 0, w = "pistol", pk = {}, t = now()},
        enemy = nil, seenShot = 0, seenGloo = 0, weapon = "pistol", slots = {"pistol"}, ammo = {WEAPONS.pistol.mag}, cur = 1,
        meds = 1, nades = 2, gloos = 2, primary = env.CrypticDuelGun or "ak", equipAt = 0, round = 1, glooAt = 0, healed = 0, hp = 100, nextShot = 0, firing = false, freeze = at + BUY,
        kick = 0, spread = 0, at = at, started = math.max(at, now()), guns = {}, picks = {}}
    match = M
    mood(M.restore)
    applyTheme(MAPS[1])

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

    local oldSpeed = hum.WalkSpeed
    hum.WalkSpeed = 23
    table.insert(M.restore, function() hum.WalkSpeed = oldSpeed end)

    local side = host and -1 or 1
    local spawnCF = CFrame.lookAt(CENTER + V3(0, 3.5, (HALF - 9) * side), CENTER + V3(0, 3.5, 0))
    local function toSpawn()
        local _, _, r = myChar()
        if r then r.AssemblyLinearVelocity = Vector3.zero r.CFrame = spawnCF end
        M.yaw, M.pitch = host and math.pi or 0, -0.08
    end
    toSpawn()
    hum.Sit, hum.AutoRotate = false, false

    for i, p in ipairs(PICKS) do
        local pos = CENTER + V3(p[2], 2, p[3])
        local model
        if p[1] == "nade" then
            model = new("Model", {}, folder)
            model.PrimaryPart = part(model, V3(1.4, 1.4, 1.4), CF(pos), RGB(60, 90, 50), Mat.Metal)
            model.PrimaryPart.Shape = Enum.PartType.Ball
            part(model, V3(0.5, 0.5, 0.5), CF(pos + V3(0, 0.85, 0)), RGB(230, 190, 60), Mat.Metal)
            for _, x in ipairs(model:GetChildren()) do x.CanCollide, x.CanQuery = false, false end
        elseif p[1] == "med" then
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
        for i = 1, ROUNDS do
            pips[i] = box(top, UDim2.fromOffset(20, 4), UDim2.fromOffset((mine2 and 56 or 200) + (i - 1) * 24, 42), WHITE, 0.82, 2)
        end
        return score, pips, color
    end
    local myScore, myPips = side_(LP.UserId, LP.DisplayName, true)
    local opScore, opPips = side_(oppId, oppPlayer and oppPlayer.DisplayName or "?", false)
    local clock = label(top, "00:00", UDim2.fromOffset(80, 24), UDim2.fromOffset(110, 6), 18)
    local goal = label(top, "ROUND 1/" .. ROUNDS, UDim2.fromOffset(80, 14), UDim2.fromOffset(110, 30), 9)
    goal.TextColor3 = ORANGE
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
    local MS = 132
    local flip = host and -1 or 1 -- مكان بدايتك دايماً أسفل الخريطة
    local map = box(g, UDim2.fromOffset(MS, MS), UDim2.new(1, -MS - 8, 0, 34), RGB(140, 126, 96), 0.12, 12)
    map.ClipsDescendants = true
    outline(map, ORANGE, 0.15, 2)
    local function mapPos(x, z)
        local k = HALF * 2
        return UDim2.fromScale(math.clamp(x * flip / k + 0.5, 0.03, 0.97), math.clamp(z * flip / k + 0.5, 0.03, 0.97))
    end
    local function block(x, z, w, d, color)
        local f = box(map, UDim2.fromScale(w / (HALF * 2), d / (HALF * 2)), mapPos(x, z), color, 0.05, 2)
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        return f
    end
    local layer = box(map, UDim2.fromScale(1, 1), UDim2.new(), INK, 1)
    local function drawMini(data)
        layer:ClearAllChildren()
        map.BackgroundColor3 = data.floor
        for _, o in ipairs((data.asset == "") and data.layout or {}) do
            local z = SIZES[o[1]]
            local turned = o[4] == 90
            block(o[2], o[3], turned and z[2] or z[1], turned and z[1] or z[2], z[3]).Parent = layer
        end
        for _, s2 in ipairs({-1, 1}) do
            local f = block(0, s2 * (HALF - 7), 12, 12, s2 == flip and BLUE or FOE)
            f.BackgroundTransparency, f.Parent = 0.4, layer
        end
    end
    drawMini(MAPS[1])
    local mapX = button(map, "—", UDim2.fromOffset(20, 16), UDim2.fromOffset(3, 3), INK)
    mapX.ZIndex = 5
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
    -- صحة الخصم تحت الخريطة
    local foe = glass(box(g, UDim2.fromOffset(MS, 40), UDim2.new(1, -MS - 8, 0, 34 + MS + 4), INK, 0.2, 8))
    local foeName = label(foe, oppPlayer and oppPlayer.DisplayName or "?", UDim2.new(1, -46, 0, 16), UDim2.fromOffset(6, 3), 11)
    foeName.TextXAlignment, foeName.TextWrapped, foeName.TextTruncate = Enum.TextXAlignment.Left, false, Enum.TextTruncate.AtEnd
    local dist = label(foe, "", UDim2.fromOffset(40, 16), UDim2.new(1, -44, 0, 3), 10)
    dist.TextColor3 = ORANGE
    local opBack = box(foe, UDim2.new(1, -12, 0, 14), UDim2.fromOffset(6, 21), RGB(50, 20, 24), 0, 4)
    local opFill = box(opBack, UDim2.fromScale(1, 1), UDim2.new(), FOE, 0, 4)
    local opNum = label(opBack, "200", UDim2.fromScale(1, 1), UDim2.new(), 11)
    opNum.ZIndex, opNum.TextStrokeTransparency = 3, 0
    mapX.Activated:Connect(function()
        local small = map.Size.X.Offset > 40
        map.Size = small and UDim2.fromOffset(26, 22) or UDim2.fromOffset(MS, MS)
        map.Position = UDim2.new(1, small and -34 or -MS - 8, 0, 34)
        mapX.Text = small and "🗺" or "—"
        foe.Position = UDim2.new(1, -MS - 8, 0, small and 60 or 34 + MS + 4)
    end)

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
        M.equipAt = now()
        M.zoom = false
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
        if M.reloadAt or M.healAt or WEAPONS[M.weapon].melee or M.ammo[M.cur] >= WEAPONS[M.weapon].mag then return end
        M.reloadAt = now() + WEAPONS[M.weapon].reload
        M.reloadFrom = now()
        play(SND.reload, 1, 0.8)
    end

    local function holdFire(b)
        b.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
                M.firing, M.trigger = true, true
                if i.UserInputType == Enum.UserInputType.Touch then M.lookTouch = i end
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

    round_btn("R", 48, -280, -50, reload, "reload")
    round_btn("🔭", 50, -100, -156, function()
        if not WEAPONS[M.weapon].melee then M.zoom = not M.zoom end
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

    local function boom(pos, mine2, round_)
        play(SND.boom, 3, 0.45)
        play(SND.whoosh, 2, 0.4)
        local ball = part(folder, V3(3, 3, 3), CF(pos), RGB(255, 160, 40), Mat.Neon)
        ball.Shape, ball.CanCollide, ball.CanQuery = Enum.PartType.Ball, false, false
        Tween:Create(ball, TweenInfo.new(0.35), {Size = V3(22, 22, 22), Transparency = 1}):Play()
        new("PointLight", {Color = RGB(255, 150, 40), Range = 40, Brightness = 6}, ball)
        Debris:AddItem(ball, 0.35)
        M.boomAt, M.boomPos = now(), pos
        local p = mine2 and Players:GetPlayerByUserId(oppId)
        local er = p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if not (er and M.me.r == round_) then return end
        local d = (er.Position - pos).Magnitude
        local params = RaycastParams.new()
        params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {arena}
        if d < 18 and not Workspace:Raycast(pos + V3(0, 1, 0), er.Position - pos - V3(0, 1, 0), params) then
            local dmg = math.floor(65 * (1 - d / 26))
            M.me.dmg += dmg
            if M.link then M.link.dirty = true end
            marker.Visible, marker.TextColor3, M.markUntil = true, RED, now() + 0.2
            announce("💥 -" .. dmg * 2)
        end
    end
    local function flyNade(pos, vel, mine2)
        local round_ = M.me.r
        local ball = part(folder, V3(1.1, 1.1, 1.1), CF(pos), RGB(60, 90, 50), Mat.Metal)
        ball.Shape, ball.CanCollide, ball.CanQuery = Enum.PartType.Ball, false, false
        play(SND.whoosh, 1, 1.4)
        task.spawn(function()
            local life = 0
            local params = RaycastParams.new()
            params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {arena}
            while life < 1.8 and match == M do
                local dt = math.min(task.wait(), 0.05)
                life += dt
                vel += V3(0, -90, 0) * dt
                local hit = Workspace:Raycast(pos, vel * dt, params)
                if hit then
                    vel = (vel - hit.Normal * 2 * vel:Dot(hit.Normal)) * 0.45
                    pos = hit.Position + hit.Normal * 0.6
                else
                    pos += vel * dt
                end
                ball.CFrame = CF(pos) * ANG(life * 9, life * 7, 0)
                ball.Color = (life * (4 + life * 6)) % 1 < 0.5 and RGB(255, 60, 40) or RGB(60, 90, 50)
            end
            ball:Destroy()
            if match == M then boom(pos, mine2, round_) end
        end)
    end
    local function throwNade()
        local _, _, r = myChar()
        if not r or M.nades < 1 or now() < M.freeze then return end
        M.nades -= 1
        local look = Workspace.CurrentCamera.CFrame.LookVector
        local from = r.Position + V3(0, 2, 0) + r.CFrame.LookVector * 2
        local vel = look * 75 + V3(0, 26, 0)
        M.me.nd = {n = (M.me.nd and M.me.nd.n or 0) + 1, p = {from.X, from.Y, from.Z}, v = {vel.X, vel.Y, vel.Z}}
        if M.link then M.link.dirty = true end
        M.equipAt = now()
        flyNade(from, vel, true)
    end
    local nadeBtn = round_btn("💣", 46, -190, -196, throwNade)
    local nadeCount = badge(nadeBtn)

    local leave = button(g, "✕", UDim2.fromOffset(30, 30), UDim2.new(1, -MS - 46, 0, 34), RED, function()
        M.me.quit = true
        endMatch()
    end)
    leave.BackgroundTransparency = 0.25
    addIcon(leave, "leave", 0.55, WHITE, function() leave.Text = "" end)
    refreshSlots()

    ------------------------------------------------------------
    -- كاميرا القتال: تصوّب وأنت ضاغط على النار
    ------------------------------------------------------------
    local looks = {}
    M.yaw, M.pitch, M.zoom = host and math.pi or 0, -0.08, false
    env.CrypticDuelSens = env.CrypticDuelSens or 1
    local function turn(dx, dy)
        local s = env.CrypticDuelSens * (M.zoom and (M.weapon == "awm" and 0.25 or 0.55) or 1)
        M.yaw -= dx * s
        M.pitch = math.clamp(M.pitch - dy * s, -1.2, 1.2)
    end
    table.insert(M.conns, UIS.InputBegan:Connect(function(i, gp)
        if i.UserInputType == Enum.UserInputType.Touch and not gp and not M.shopOpen
            and i.Position.X > Workspace.CurrentCamera.ViewportSize.X * 0.4 then
            looks[i] = i.Position
        end
    end))
    table.insert(M.conns, UIS.InputChanged:Connect(function(i)
        if looks[i] then
            local d = i.Position - looks[i]
            looks[i] = i.Position
            turn(d.X * 0.0075, d.Y * 0.006)
        elseif i.UserInputType == Enum.UserInputType.MouseMovement and UIS.MouseBehavior == Enum.MouseBehavior.LockCenter then
            turn(i.Delta.X * 0.004, i.Delta.Y * 0.004)
        end
    end))
    table.insert(M.conns, UIS.InputEnded:Connect(function(i) looks[i] = nil end))
    table.insert(M.restore, function()
        Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
        UIS.MouseBehavior = Enum.MouseBehavior.Default
    end)
    local camRay = RaycastParams.new()
    camRay.FilterType, camRay.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {arena}
    local function updateCamera(r, dt)
        local cam = Workspace.CurrentCamera
        cam.CameraType = Enum.CameraType.Scriptable
        if not UIS.TouchEnabled then
            UIS.MouseBehavior = (M.shopOpen or UIS:IsKeyDown(Enum.KeyCode.LeftAlt)) and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
        end
        local pivot = r.Position + V3(0, 2.2, 0)
        local rot = ANG(0, M.yaw, 0) * ANG(M.pitch, 0, 0)
        local offset = M.zoom and V3(1.7, 0.5, 4) or V3(2.6, 1, 10)
        local want = (CF(pivot) * rot * CF(offset)).Position
        local hit = Workspace:Raycast(pivot, want - pivot, camRay)
        if hit then want = hit.Position + (pivot - want).Unit * 0.7 end
        cam.CFrame = CF(want) * rot
        local fov = M.zoom and (M.weapon == "awm" and 20 or M.weapon == "kar98" and 30 or 45) or 72
        cam.FieldOfView += (fov - cam.FieldOfView) * math.min(1, dt * 16)
    end

    ------------------------------------------------------------
    -- قائمة اختيار السلاح
    ------------------------------------------------------------
    local shop = box(g, UDim2.fromOffset(470, 248), UDim2.new(0.5, -235, 0.5, -112), INK, 0.08, 14)
    shop.Visible, shop.ZIndex = false, 10
    outline(shop, ORANGE, 0.3, 2)
    local shopTitle = label(shop, "", UDim2.new(1, -90, 0, 28), UDim2.fromOffset(12, 3), 14)
    shopTitle.TextColor3, shopTitle.TextXAlignment = ORANGE, Enum.TextXAlignment.Left
    local ok = button(shop, "✔", UDim2.fromOffset(64, 24), UDim2.new(1, -72, 0, 5), RGB(0, 140, 84), function()
        M.shopOpen, shop.Visible = false, false
    end)
    local grid = new("ScrollingFrame", {Size = UDim2.new(1, -12, 1, -38), Position = UDim2.fromOffset(6, 34), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, shop)
    new("UIGridLayout", {CellSize = UDim2.fromOffset(108, 76), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder}, grid)
    local cards = {}
    local function choose(wid)
        M.primary = wid
        M.slots, M.ammo = {wid, "pistol"}, {WEAPONS[wid].mag, WEAPONS.pistol.mag}
        select(1)
        for id, st in pairs(cards) do st.Color, st.Transparency = id == wid and ORANGE or WHITE, id == wid and 0 or 0.8 end
    end
    for order, wid in ipairs(ARSENAL) do
        local w = WEAPONS[wid]
        local b = button(grid, "", UDim2.new(), UDim2.new(), RGB(30, 34, 48), function() choose(wid) end)
        b.LayoutOrder = order
        cards[wid] = outline(b, WHITE, 0.8, 2)
        local vp = new("ViewportFrame", {Size = UDim2.new(1, -4, 0, 44), Position = UDim2.fromOffset(2, 1), BackgroundTransparency = 1,
            Ambient = RGB(230, 230, 230), LightColor = WHITE}, b)
        buildGun(vp, wid)
        local cam = new("Camera", {FieldOfView = 30}, vp)
        cam.CFrame = CFrame.lookAt(V3(w.len * 2.4 + 1.8, 0.2, -w.len * 0.15), V3(0, 0, -w.len * 0.15))
        vp.CurrentCamera = cam
        label(b, w.name, UDim2.new(1, 0, 0, 14), UDim2.fromOffset(0, 46), 11)
        local info = label(b, "⚔" .. w.dmg * w.pellets * 2 .. "  ⚡" .. string.format("%.1f", 1 / w.delay) .. "  •" .. w.mag,
            UDim2.new(1, 0, 0, 12), UDim2.fromOffset(0, 60), 9)
        info.TextColor3 = RGB(160, 168, 190)
    end
    local function openShop()
        M.shopOpen, shop.Visible, M.firing = true, true, false
        table.clear(looks)
        choose(M.primary)
    end

    local sensText = label(g, "", UDim2.fromOffset(44, 22), UDim2.new(0, 40, 0, 120), 10)
    local function setSens(d)
        env.CrypticDuelSens = math.clamp(env.CrypticDuelSens + d, 0.4, 2.6)
        sensText.Text = string.format("🎯%.1f", env.CrypticDuelSens)
    end
    button(g, "−", UDim2.fromOffset(28, 22), UDim2.new(0, 10, 0, 120), INK, function() setSens(-0.2) end).BackgroundTransparency = 0.3
    button(g, "+", UDim2.fromOffset(28, 22), UDim2.new(0, 86, 0, 120), INK, function() setSens(0.2) end).BackgroundTransparency = 0.3
    setSens(0)

    table.insert(M.conns, UIS.InputBegan:Connect(function(i, gp)
        if gp then return end
        local k = i.KeyCode
        if k == Enum.KeyCode.R then reload()
        elseif k == Enum.KeyCode.G then gloo()
        elseif k == Enum.KeyCode.F then throwNade()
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

    local function blood(pos)
        for _ = 1, 9 do
            local d = math.random(12, 34) / 100
            local p = part(folder, V3(d, d, d), CF(pos), RGB(190, 20, 30))
            p.Shape, p.CanCollide, p.CanQuery = Enum.PartType.Ball, false, false
            local to = pos + V3(math.random() - 0.5, math.random() * 0.4 - 0.7, math.random() - 0.5) * 4
            Tween:Create(p, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = to, Transparency = 0.8}):Play()
            Debris:AddItem(p, 0.4)
        end
    end
    local drop
    local function airdrop(round_)
        local d = DROPS[round_] or DROPS[1]
        local goalPos = CENTER + V3(d[1], 2, d[2])
        local model = buildGun(folder, "gold")
        model:PivotTo(CF(goalPos + V3(0, 28, 0)))
        local chute = part(folder, V3(7, 2.5, 7), CF(goalPos + V3(0, 32, 0)), RGB(255, 172, 40), Mat.Fabric)
        local beam = part(folder, V3(34, 0.8, 0.8), CF(goalPos + V3(0, 15, 0)) * ANG(0, 0, math.pi / 2), RGB(255, 210, 50), Mat.Neon)
        chute.CanCollide, chute.CanQuery, beam.CanCollide, beam.CanQuery = false, false, false, false
        beam.Transparency = 0.6
        drop = {pos = goalPos, model = model, beam = beam, chute = chute, born = now(), round = round_}
        announce("🎁 AIRDROP!", RGB(255, 215, 60))
        play(SND.hit, 2, 0.7)
    end
    local function clearDrop()
        if drop then drop.model:Destroy() drop.beam:Destroy() drop.chute:Destroy() drop = nil end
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
        M.nextShot, M.shotAt = now() + w.delay, now()
        if w.melee then
            play(SND.whoosh, 2, 1.1)
            local er = enemy and enemy:FindFirstChild("HumanoidRootPart")
            if er then
                local to = er.Position - r.Position
                if to.Magnitude < w.range and to.Unit:Dot(r.CFrame.LookVector) > 0.3 then
                    M.me.dmg += w.dmg
                    blood(er.Position)
                    damageNumber(er.Position + V3(0, 2.5, 0), w.dmg * 2, false)
                    play(SND.hit, 2, 1)
                    if M.link then M.link.dirty = true end
                end
            end
            return
        end
        M.ammo[M.cur] -= 1
        M.kick, M.spread = 0.3, math.min(M.spread + 7, 18)
        local head = r.Position + V3(0, 1.5, 0)
        local from = M.guns[ch] and (M.guns[ch].model.PrimaryPart.CFrame * CF(0, 0.1, -w.len)).Position or head
        local last, dealt, headshot = ray.Origin + ray.Direction * 150, 0, false
        for _ = 1, w.pellets do
            local zoomed = M.zoom
            local s = V3(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * w.spread * (zoomed and 0.4 or 1.1)
            local dir = (ray.Direction + s).Unit
            local hit = Workspace:Raycast(start, dir * 200, all)
            last = hit and hit.Position or (start + dir * 150)
            local blocked = Workspace:Raycast(head, (last - head) * 0.97, wallOnly) -- ما تصيب من ورا الساتر
            if hit and enemy and not blocked and hit.Instance:IsDescendantOf(enemy) then
                local isHead = hit.Instance.Name == "Head"
                headshot = headshot or isHead
                local far = (hit.Position - head).Magnitude > w.range
                dealt += w.dmg * (isHead and 1.8 or 1) * (far and 0.65 or 1)
                M.bloodAt = hit.Position
            end
            tracer(from, blocked and blocked.Position or last)
        end
        if dealt > 0 then
            M.me.dmg += math.floor(dealt)
            play(SND.hit, 1, headshot and 1.8 or 1.3)
            marker.Visible, marker.TextColor3, M.markUntil = true, headshot and RED or WHITE, now() + 0.15
            local er = enemy:FindFirstChild("HumanoidRootPart")
            if M.bloodAt then blood(M.bloodAt) end
            if er then damageNumber(er.Position + V3(0, 2.5, 0), math.floor(dealt) * 2, headshot) end
            if headshot then announce("HEADSHOT!", RGB(255, 70, 60)) end
        end
        M.me.shot += 1
        M.me.a = {from.X, from.Y, from.Z}
        M.me.b = {last.X, last.Y, last.Z}
        if M.link then M.link.dirty = true end
        play(w.sound ~= "" and w.sound or SND.shot, 0.9, w.pitch)
        if w.dmg >= 25 or w.pellets > 1 then play(SND.boom, 1.6, w.pitch * 0.9) end
        if w.energy then play(SND.hit, 1.2, 0.5) end
        muzzle(from)
        local gun = M.guns[ch]
        if gun then shell(gun.model.PrimaryPart.CFrame * CF(0.4, 0.2, 0)) end
        M.shake = (w.bolt and 0.9) or (w.pellets > 1 and 0.7) or 0.18
        M.pitch = math.min(1.2, M.pitch + (w.bolt and 0.035 or w.pellets > 1 and 0.028 or 0.004))
        play(SND.click, 1, w.pitch * 0.6)
        if M.ammo[M.cur] < 1 then reload() end
    end

    -- ===== حركة اليد (أنيميشن) =====
    local function pose(ch, pitch, lowered)
        local torso = ch:FindFirstChild("Torso")
        local arm = ch:FindFirstChild("RightUpperArm")
        local motor = arm and arm:FindFirstChild("RightShoulder") or torso and torso:FindFirstChild("Right Shoulder")
        if not motor then return end
        local a = math.rad(90) + pitch - (lowered and 0.9 - math.sin(os.clock() * 12) * 0.15 or 0)
        motor.Transform = arm and ANG(a, 0, 0) or ANG(0, 0, a)
        local left = ch:FindFirstChild("LeftUpperArm")
        local lm = left and left:FindFirstChild("LeftShoulder") or torso and torso:FindFirstChild("Left Shoulder")
        local held = M.guns[ch]
        if lm and held and not WEAPONS[held.id].one then -- اليد الثانية تمسك السلاح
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

    local function holdGun(ch, wid, look, extra)
        if not ch then return end
        local g2 = M.guns[ch]
        if not g2 or g2.id ~= wid or not g2.model.Parent then
            if g2 then g2.model:Destroy() end
            g2 = {id = wid, model = buildGun(folder, wid)}
            M.guns[ch] = g2
        end
        local hand = ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
        if hand then g2.model:PivotTo(CFrame.lookAt(hand.Position, hand.Position + look) * CF(0, 0, -0.5) * (extra or CF())) end
    end

    -- ===== النقاط والجولات =====
    local function finish()
        local won, lost = M.enemy and M.enemy.deaths or 0, M.me.deaths
        if won > lost then endMatch(TT("win"), true)
        elseif won < lost then endMatch(TT("lose"))
        else endMatch(DRAW[lang()] or DRAW[lang():sub(1, 2)] or "DRAW", false, true) end
    end

    local zone = {}
    for i = 1, 32 do
        local z = part(folder, V3(1, 14, 0.3), CF(CENTER - V3(0, 60, 0)), RGB(180, 80, 255), Mat.Neon)
        z.Transparency, z.CanCollide, z.CanQuery = 0.6, false, false
        zone[i] = z
    end
    local function setZone(radius)
        for i, z in ipairs(zone) do
            local a = i / #zone * math.pi * 2
            local pos = CENTER + V3(math.cos(a) * radius, radius < 90 and 7 or -60, math.sin(a) * radius)
            z.Size = V3(0.3, 14, radius * 0.198)
            z.CFrame = CF(pos) * ANG(0, -a, 0)
        end
    end

    local function newRound(at)
        M.me.r = 1 + M.me.deaths + (M.enemy and M.enemy.deaths or 0)
        M.me.dmg, M.healed, M.hp, M.freeze = 0, 0, 100, at or now() + BUY + 2
        M.me.rs = M.freeze
        M.round = M.me.r
        M.nades, M.beep = 2, nil
        M.timeout, M.deadline, M.me.dl, M.warned = false, nil, nil, false
        clearDrop()
        goal.Text = "ROUND " .. math.min(M.round, ROUNDS) .. "/" .. ROUNDS
        local n = math.min(M.round, ROUNDS)
        arena:ClearAllChildren()
        buildMap(arena, MAPS[n])
        applyTheme(MAPS[n])
        drawMini(MAPS[n])
        setZone(100)
        M.zoneSaid = false
        announce("ROUND " .. n .. "  •  " .. MAPS[n].name)
        M.firing, M.healAt, M.meds, M.gloos = false, nil, 1, 2
        M.slots, M.ammo, M.cur = {"pistol"}, {WEAPONS.pistol.mag}, 1
        toSpawn()
        openShop()
    end

    RunService:BindToRenderStep("CrypticDuel", Enum.RenderPriority.Camera.Value + 1, function(dt)
        if match ~= M then return end
        local ch, h, r = myChar()
        if not (r and h) then return end
        local t = now()
        if r.Position.Y < CENTER.Y - 15 then toSpawn() end
        updateCamera(r, dt)
        local look = Workspace.CurrentCamera.CFrame.LookVector
        local flat = V3(look.X, 0, look.Z)
        if flat.Magnitude > 0.05 then r.CFrame = CFrame.lookAt(r.Position, r.Position + flat) end
        M.kick = math.max(0, M.kick - dt * 3)
        M.spread = math.max(0, M.spread - dt * 45)
        for _, v in ipairs(cross) do
            local d = 8 + M.spread
            v.f.Position = UDim2.new(0.5, v.x * d, 0.5, v.y * d)
        end
        if M.lookTouch then
            if M.lookTouch.UserInputState ~= Enum.UserInputState.End then looks[M.lookTouch] = M.lookTouch.Position end
            M.lookTouch = nil
        end
        if M.markUntil and t > M.markUntil then marker.Visible = false M.markUntil = nil end
        if M.feedUntil and t > M.feedUntil then feed.Text = "" M.feedUntil = nil end
        M.me.pi = math.floor(math.asin(math.clamp(look.Y, -1, 1)) * 100) / 100
        M.shake = math.max(0, (M.shake or 0) - dt * 5)
        if M.shake > 0 then
            local cam = Workspace.CurrentCamera
            cam.CFrame *= ANG(M.shake * 0.012, (math.random() - 0.5) * M.shake * 0.01, 0)
        end
        -- سحب السلاح، الارتداد، التلقيم، واهتزاز المشي
        local pull = math.max(0, 1 - (t - M.equipAt) / 0.25)
        local moving = math.min(1, V3(r.AssemblyLinearVelocity.X, 0, r.AssemblyLinearVelocity.Z).Magnitude / 16)
        local anim = CF(0, math.sin(t * 11) * 0.09 * moving - pull * 1.2, M.kick * 1.4) * ANG(M.kick * 0.8 - pull * 1.3, 0, 0)
        if M.reloadAt and M.reloadFrom then
            local p = math.clamp((t - M.reloadFrom) / (M.reloadAt - M.reloadFrom), 0, 1)
            local wave = math.sin(p * math.pi)
            anim *= CF(0, -wave * 0.5, 0) * ANG(wave * 0.6, 0, math.sin(p * math.pi * 3) * 0.35 + wave * 0.5)
        end
        local cur, since = WEAPONS[M.weapon], t - (M.shotAt or 0)
        if cur.pump and since > 0.15 and since < 0.5 then
            anim *= CF(0, 0, math.sin((since - 0.15) / 0.35 * math.pi) * 0.7) * ANG(-0.2, 0, 0.25)
        elseif cur.bolt and since > 0.25 and since < 0.9 then
            local wv = math.sin((since - 0.25) / 0.65 * math.pi)
            anim *= CF(0, -wv * 0.3, wv * 0.3) * ANG(wv * 0.35, 0, wv * 0.8)
        elseif cur.melee and since < 0.35 then
            local k = since / 0.35
            anim *= ANG(1.2 - k * 2.8, (k - 0.5) * 2, 0)
        end
        holdGun(ch, M.weapon, look, anim)
        -- اهتزاز الانفجار
        if M.boomAt and t - M.boomAt < 0.4 and (M.boomPos - r.Position).Magnitude < 45 then M.shake = 1.4 end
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
            dist.Text = string.format("%dm", math.floor((er.Position - r.Position).Magnitude * 0.28 + 0.5))
        end
        -- أول ما يوصل الخصم للساحة يبدأ العد عند الاثنين
        if M.enemy and not M.synced then
            M.synced = true
            M.freeze = math.max(M.freeze, t + 3)
        end
        if M.reloadAt and t >= M.reloadAt then M.reloadAt, M.ammo[M.cur] = nil, WEAPONS[M.weapon].mag end
        if M.healAt and t >= M.healAt then
            M.healAt = nil
            M.meds -= 1
            M.healed += math.min(40, 100 - M.hp)
            play(SND.hit, 1, 0.7)
        end
        if M.shopOpen then
            shopTitle.Text = string.format("%s  •  %s  •  %d", MAPS[math.min(M.round, ROUNDS)].name,
                (lang():sub(1, 2) == "ar" and "اختر سلاحك" or "CHOOSE WEAPON"), math.max(0, math.ceil(M.freeze - t)))
            if M.synced and t >= M.freeze then M.shopOpen, shop.Visible = false, false end
        end
        -- الدائرة تضيق بعد 45 ثانية عشان تتواجهون
        if M.synced and t > M.freeze + 45 then
            local radius = math.max(16, 76 - (t - M.freeze - 45) * 1.6)
            setZone(radius)
            if not M.zoneSaid then M.zoneSaid = true announce("⚠ ZONE", RGB(200, 120, 255)) end
            local off = r.Position - CENTER
            if V3(off.X, 0, off.Z).Magnitude > radius then
                M.healed -= 7 * dt
                flash.BackgroundTransparency = math.min(flash.BackgroundTransparency, 0.8)
            end
        end
        -- عداد الجولة: الاثنين يستخدمون نفس الموعد (الأبعد بينهم)
        local left = ROUND_TIME
        if M.synced and t >= M.freeze then
            M.deadline = M.deadline or (M.freeze + ROUND_TIME)
            local en2 = M.enemy
            if en2 and en2.r == M.me.r and en2.dl and en2.dl > M.deadline then M.deadline = en2.dl end
            if M.me.dl ~= M.deadline then
                M.me.dl = M.deadline
                if M.link then M.link.dirty = true end
            end
            left = math.max(0, M.deadline - t)
        end
        local secs = math.ceil(left)
        clock.Text = string.format("%02d:%02d", secs // 60, secs % 60)
        clock.TextColor3 = left <= 15 and RGB(255, 72, 72) or WHITE
        if left <= 15 and not M.warned then
            M.warned = true
            announce("⏱ 15", RGB(255, 72, 72))
            play(SND.hit, 2, 0.6)
        end
        if not M.synced then
            center.Text, center.TextSize = "⏳", 44
            r.AssemblyLinearVelocity = Vector3.zero
            r.CFrame = CF(spawnCF.Position) * r.CFrame.Rotation
        elseif t < M.freeze then
            center.Text = M.shopOpen and "" or tostring(math.ceil(M.freeze - t))
            local part1 = (M.freeze - t) % 1
            center.TextSize = 44 + math.floor(part1 * 30)
            r.AssemblyLinearVelocity = Vector3.zero
            r.CFrame = CF(spawnCF.Position) * r.CFrame.Rotation
        else
            center.TextSize = 44
            center.Text = t < M.freeze + 0.8 and TT("fight") or (M.healAt and string.format("➕ %.1f", M.healAt - t) or "")
            if (M.trigger or M.firing) and not M.shopOpen and left > 0 and not M.reloadAt and not M.healAt and t >= M.nextShot then
                if M.ammo[M.cur] > 0 then shoot() else reload() end
            end
        end
        M.trigger = false

        if M.synced and not drop and M.dropped ~= M.round and t > M.freeze + 15 then
            M.dropped = M.round
            airdrop(M.round)
        end
        if drop then
            local fall = math.max(0, 1 - (t - drop.born) / 5)
            drop.model:PivotTo(CF(drop.pos + V3(0, fall * 28 + math.sin(t * 3) * 0.2, 0)) * ANG(0, t * 1.6, 0))
            drop.chute.CFrame = CF(drop.pos + V3(0, fall * 28 + 4, 0))
            drop.chute.Transparency = fall > 0 and 0 or 1
            local key = "g" .. drop.round
            if M.enemy and M.enemy.pk and M.enemy.pk[key] then
                clearDrop()
            elseif fall <= 0 and (r.Position - drop.pos).Magnitude < 5 then
                M.me.pk[key] = t
                give("gold")
                M.zoom = false
                announce("★ GOLD AK ★", RGB(255, 215, 60))
                clearDrop()
                if M.link then M.link.dirty = true end
            end
        end
        if M.synced and t < M.freeze and M.beep ~= math.ceil(M.freeze - t) then
            M.beep = math.ceil(M.freeze - t)
            play(SND.hit, 1, 0.8)
        end
        if M.hp <= 35 and t > (M.heart or 0) then
            M.heart = t + 0.8
            play(SND.boom, 1.2, 0.35)
            flash.BackgroundTransparency = math.min(flash.BackgroundTransparency, 0.82)
        end

        -- أسلحة وعلاج على الأرض
        local theirs = M.enemy and M.enemy.pk or {}
        for i, p in ipairs(M.picks) do
            local key = "s" .. i
            local ready = t - math.max(M.me.pk[key] or 0, theirs[key] or 0) > 10
            p.model:PivotTo(CF(p.pos + V3(0, ready and math.sin(t * 3 + i) * 0.25 or -500, 0)) * ANG(0, t * 1.5, 0))
            p.beam.Transparency = ready and 0.55 or 1
            pickDots[i].Visible = ready
            if ready and M.synced and t >= M.freeze and (r.Position - p.pos).Magnitude < 4.5 then
                if p.kind == "nade" then
                    if M.nades < 3 then M.nades += 1 M.me.pk[key] = t announce("+1 💣") play(SND.click, 1, 1) end
                elseif p.kind == "med" then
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
        if hp < M.hp - 1 then
            flash.BackgroundTransparency = 0.65
            play(SND.hurt, 0.7, 1)
            blood(r.Position + V3(0, 1, 0))
        end
        if M.deadline and t > M.deadline + 1.5 and not M.timeout then
            if en and en.r == M.me.r and en.hp then
                local mine3, theirs3 = math.ceil(hp), math.ceil(en.hp)
                if mine3 < theirs3 then
                    M.timeout = true
                    announce("⏱ TIME", RGB(255, 72, 72))
                elseif mine3 == theirs3 then
                    M.deadline += 20
                    announce("OVERTIME +20", RGB(255, 172, 40))
                end
            end
        end
        if M.timeout then hp = 0 end
        M.hp = hp
        flash.BackgroundTransparency = math.min(1, flash.BackgroundTransparency + dt * 2)
        hpFill.Size = UDim2.fromScale(hp / 100, 1)
        hpFill.BackgroundColor3 = hp > 35 and WHITE or RGB(255, 60, 50)
        hpText.Text = tostring(math.ceil(hp * 2))
        local mk, ok2 = en and en.deaths or 0, M.me.deaths
        myScore.Text, opScore.Text = tostring(mk), tostring(ok2)
        for i = 1, ROUNDS do
            myPips[i].BackgroundColor3, myPips[i].BackgroundTransparency = i <= mk and BLUE or WHITE, i <= mk and 0 or 0.82
            opPips[i].BackgroundColor3, opPips[i].BackgroundTransparency = i <= ok2 and FOE or WHITE, i <= ok2 and 0 or 0.82
        end
        local foeHp = math.clamp((en and en.hp or 100) / 100, 0, 1)
        opFill.Size, tagFill.Size = UDim2.fromScale(foeHp, 1), UDim2.fromScale(foeHp, 1)
        opNum.Text = tostring(math.ceil(foeHp * 200))
        nadeCount.Text = tostring(M.nades)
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
            if M.me.deaths >= NEED or M.me.deaths + (en and en.deaths or 0) >= ROUNDS then finish() else newRound() end
        end
    end)

    drawMini(MAPS[1])
    setZone(100)
    openShop()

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
        if data.deaths >= NEED or data.deaths + M.me.deaths >= ROUNDS then finish() return end
        if data.quit then endMatch(TT("left")) return end
        if data.nd and data.nd.n ~= M.seenNade then
            M.seenNade = data.nd.n
            flyNade(V3(table.unpack(data.nd.p)), V3(table.unpack(data.nd.v)), false)
        end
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
        Image = thumb(owner.UserId), BackgroundColor3 = RGB(30, 34, 46)}, f), 30)
    label(f, string.format(TT("invite"), owner.DisplayName), UDim2.new(1, -20, 0, 36), UDim2.fromOffset(10, 72), 15).TextColor3 = GOLD
    local bar = new("Frame", {Size = UDim2.new(1, -40, 0, 3), Position = UDim2.fromOffset(20, 111), BackgroundColor3 = GLOW, BorderSizePixel = 0}, f)
    local function answer(st)
        closeInvite()
        task.spawn(function()
            local ok, cur = db("GET", "m/" .. JOB)
            if ok and cur and cur.id == m.id and cur.st == "invite" then
                local at = now() + 4.5
                if db("PATCH", "m/" .. JOB, {st = st, at = at}) and st == "accepted" then
                    startMatch(m.id, owner.UserId, at)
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
    if not OWNERS[LP.UserId] then return end -- ما تنبني لأي أحد غير المالك
    local sg = screen("CrypticDuelPanel", 998)
    panelGui = sg
    local ar = lang():sub(1, 2) == "ar"
    local W, H = 206, 172

    local f = new("Frame", {Size = UDim2.fromOffset(W, H), Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2), Active = true}, sg)
    skin(f, 12)
    f.Position, f.BackgroundTransparency, f.Visible = UDim2.new(0, 58, 0.3, 0), 0.35, false
    local head = new("Frame", {Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Active = true}, f)
    local title = label(head, "⚔️ " .. TT("title"), UDim2.new(1, -66, 0, 18), UDim2.fromOffset(9, 3), 12)
    title.Font, title.TextColor3, title.TextXAlignment = Enum.Font.GothamBlack, GOLD, Enum.TextXAlignment.Left
    local conn = label(head, "● ...", UDim2.new(1, -12, 0, 13), UDim2.fromOffset(9, 20), 8)
    conn.TextColor3, conn.TextXAlignment, conn.Font = SUB, Enum.TextXAlignment.Left, Enum.Font.Gotham
    new("Frame", {Size = UDim2.new(1, -24, 0, 1), Position = UDim2.fromOffset(12, 36), BorderSizePixel = 0,
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.85}, f)

    local list = new("ScrollingFrame", {Size = UDim2.new(1, -10, 1, -68), Position = UDim2.fromOffset(5, 40),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = GOLD,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, f)
    new("UIListLayout", {Padding = UDim.new(0, 6)}, list)

    local status = label(f, "", UDim2.new(1, -16, 0, 24), UDim2.new(0, 8, 1, -28), 10)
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

    local bubble = new("TextButton", {Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 14, 0.3, 0),
        Text = "⚔️", TextSize = 15, BackgroundColor3 = CARD, BackgroundTransparency = 0.35, AutoButtonColor = false}, sg)
    round(bubble, 16)
    new("UIStroke", {Color = GOLD, Thickness = 1, Transparency = 0.4, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, bubble)
    addIcon(bubble, "swords", 0.66, GOLD, function() bubble.Text = "" end)
    local count = label(bubble, "", UDim2.fromOffset(14, 14), UDim2.new(1, -9, 0, -5), 9)
    count.BackgroundColor3, count.ZIndex, count.Visible = RED, 5, false
    round(count, 7)
    drag(head, f)
    drag(bubble, bubble, function() f.Visible = not f.Visible end)

    local x = button(head, "✕", UDim2.fromOffset(22, 22), UDim2.new(1, -28, 0, 6), CARD, function() f.Visible = false end)
    x.TextColor3, x.TextSize = GOLD, 11
    local refreshNow = true
    local shown = nil
    button(head, "🔄", UDim2.fromOffset(22, 22), UDim2.new(1, -54, 0, 6), CARD, function()
        refreshNow, shown = true, nil
    end).TextSize = 11

    -- ===== التحدي =====
    local pending
    local cancel
    local function setStatus(text, waiting)
        status.Text = text
        status.Size = UDim2.new(1, waiting and -80 or -16, 0, 24)
        cancel.Visible = waiting == true
    end
    cancel = button(f, TT("cancel"), UDim2.fromOffset(62, 22), UDim2.new(1, -68, 1, -27), RED, function()
        if pending then
            pending = nil
            setStatus("")
            task.spawn(db, "DELETE", "m/" .. JOB)
        end
    end)
    cancel.Visible = false

    local function challenge(uid)
        if match or pending then return end
        local m = {id = Http:GenerateGUID(false), from = LP.UserId, target = uid, st = "invite", t = now()}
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
                    startMatch(m.id, uid, cur.at, true)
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
        local row = new("Frame", {Size = UDim2.new(1, -6, 0, 36), BackgroundColor3 = CARD, BackgroundTransparency = 0.25}, list)
        round(row, 12)
        local av = new("ImageLabel", {Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(4, 4),
            Image = thumb(p.UserId), BackgroundColor3 = RGB(30, 24, 42)}, row)
        round(av, 21)
        new("UIStroke", {Color = GOLD, Thickness = 1.5}, av)
        local name = label(row, p.DisplayName, UDim2.new(1, -94, 0, 16), UDim2.fromOffset(37, 3), 10)
        local user = label(row, "@" .. p.Name .. "  •  " .. code:upper(), UDim2.new(1, -94, 0, 13), UDim2.fromOffset(37, 19), 8)
        for _, l in ipairs({name, user}) do
            l.TextXAlignment, l.TextWrapped, l.TextTruncate = Enum.TextXAlignment.Left, false, Enum.TextTruncate.AtEnd
        end
        user.TextColor3, user.Font = SUB, Enum.Font.Gotham
        local go = button(row, TT("challenge"), UDim2.fromOffset(52, 24), UDim2.new(1, -56, 0, 6), GOLD, function()
            challenge(p.UserId)
        end)
        go.TextColor3, go.TextSize = RGB(30, 20, 36), 9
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
                    count.Visible, count.Text = #found > 0, tostring(#found)
                    local sig = "ok"
                    for _, v in ipairs(found) do sig ..= v[1].UserId .. v[2] .. "," end
                    if sig ~= shown then
                        shown = sig
                        clearList()
                        if #found == 0 then
                            label(list, "👥", UDim2.new(1, -6, 0, 30), UDim2.new(), 20)
                            label(list, TT("none"), UDim2.new(1, -6, 0, 30), UDim2.new(), 10).TextColor3 = SUB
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

local function ownerHere() -- مالك ثاني موجود بنفس السيرفر
    for id in pairs(OWNERS) do
        if id ~= LP.UserId and Players:GetPlayerByUserId(id) then return true end
    end
    return false
end

if IS_OWNER then ownerPanel() end

-- الكل (حتى المالك الثاني) يستقبل دعوات من المالك
task.spawn(function()
    local lastBeat, lastInvite = 0, nil
    while alive do
        -- ما في أي طلب لـ Firebase إلا لو فيه مالك معك بنفس السيرفر
        if not ownerHere() then
            lastBeat = 0
            closeInvite()
        elseif not match then
            if now() - lastBeat > 30 then
                local ok, _, err = db("PUT", "p/" .. JOB .. "/" .. LP.UserId, {t = now(), l = lang()})
                if ok then lastBeat = now() else warn("Cryptic Duel: Firebase " .. tostring(err)) end
            end
            local ok, m = db("GET", "m/" .. JOB)
            if ok and type(m) == "table" and m.st == "invite" and m.target == LP.UserId
                and m.id ~= lastInvite and now() - m.t < 20 then
                local from = OWNERS[m.from] and Players:GetPlayerByUserId(m.from)
                if from then
                    lastInvite = m.id
                    showInvite(m, from)
                end
            end
        end
        task.wait(2.5)
    end
end)

return true
