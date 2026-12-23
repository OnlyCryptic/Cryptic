-- [[ Cryptic Hub - Language Picker  (Compact Mobile Design v2) ]]

local TweenService = game:GetService("TweenService")
local CoreGui      = game:GetService("CoreGui")
local Players      = game:GetService("Players")
local lp           = Players.LocalPlayer

local M = {}

-- ============================================================
-- Helpers
-- ============================================================
local function corner(parent, r)
    local c = Instance.new("UICorner", parent)
    c.CornerRadius = UDim.new(0, r or 10)
    return c
end

local function pad(parent, l, t, r, b)
    local p = Instance.new("UIPadding", parent)
    p.PaddingLeft   = UDim.new(0, l or 0)
    p.PaddingTop    = UDim.new(0, t or 0)
    p.PaddingRight  = UDim.new(0, r or l or 0)
    p.PaddingBottom = UDim.new(0, b or t or 0)
    return p
end

local function stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke", parent)
    s.Color        = color or Color3.fromRGB(60, 65, 85)
    s.Thickness    = thickness or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    return s
end

local function tween(obj, props, t, style)
    return TweenService:Create(
        obj,
        TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        props
    )
end

local function getGuiParent()
    local ok, _ = pcall(function() return CoreGui:GetChildren() end)
    if ok then return CoreGui end
    return lp:WaitForChild("PlayerGui")
end

-- ============================================================
-- M.Show(i18n, onPick, opts)
-- ============================================================
function M.Show(i18n, onPick, opts)
    opts = opts or {}

    -- follow the hub theme
    local theme = "Yellow"
    pcall(function()
        theme = game:GetService("HttpService"):JSONDecode(readfile("Cryptic/ui_prefs_v2.json")).theme
    end)
    local ACCENTS = {
        Yellow = { Color3.fromRGB(255, 205, 70), Color3.fromRGB(255, 145, 60) },
        Blue   = { Color3.fromRGB(95, 190, 255), Color3.fromRGB(70, 120, 255) },
        Black  = { Color3.fromRGB(175, 180, 195), Color3.fromRGB(115, 120, 140) },
    }
    local A, B = table.unpack(ACCENTS[theme] or ACCENTS.Yellow)
    local BLACK = Color3.new(0, 0, 0)

    local parent = getGuiParent()
    local old = parent:FindFirstChild("CrypticLanguagePicker")
    if old then old:Destroy() end

    local Screen = Instance.new("ScreenGui")
    Screen.Name            = "CrypticLanguagePicker"
    Screen.ResetOnSpawn    = false
    Screen.IgnoreGuiInset  = true
    Screen.DisplayOrder    = 9999
    Screen.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
    Screen.Parent          = parent

    -- خلفية خفيفة مظلمة
    local Backdrop = Instance.new("Frame", Screen)
    Backdrop.Size                   = UDim2.new(1, 0, 1, 0)
    Backdrop.BackgroundColor3       = Color3.fromRGB(0, 0, 0)
    Backdrop.BackgroundTransparency = 1
    Backdrop.BorderSizePixel        = 0

    -- ──────────────────────────────────────────────────────
    -- الأبعاد — مصممة للموبايل أولاً، أقصر من السابق
    -- ──────────────────────────────────────────────────────
    local CARD_W   = 265   -- عرض الكارت
    local HDR_H    = 42    -- ارتفاع الهيدر
    local BTN_H    = 32    -- زر متابعة
    local BTN_PAD  = 8     -- padding فوق وتحت الزر
    local COLS     = 3     -- 3 أعمدة
    local CELL_H   = 42
    local CELL_G   = 5     -- فراغ بين الخلايا
    local SIDE     = 8     -- padding جانبي
    local ROWS_VIS = 3     -- نعرض 3 صفوف كاملة

    -- احسب عدد اللغات مسبقاً عشان نعرف إذا في صف رابع
    local langCount = 0
    local _order = i18n.Order or {}
    for _, _c in ipairs(_order) do
        if i18n.Languages[_c] then langCount = langCount + 1 end
    end
    local totalRows  = math.ceil(langCount / COLS)
    local PEEK       = (totalRows > ROWS_VIS) and 18 or 0  -- 18px من الصف الرابع يطل
    local GRID_H     = CELL_H * ROWS_VIS + CELL_G * (ROWS_VIS - 1) + PEEK
    local CARD_H     = HDR_H + GRID_H + BTN_H + BTN_PAD * 2 + 14

    -- ── Card الرئيسية — شفافة نصف شفافة ──
    local Card = Instance.new("Frame", Screen)
    Card.AnchorPoint            = Vector2.new(0.5, 0.5)
    Card.Position               = UDim2.new(0.5, 0, 0.5, 0)
    Card.Size                   = UDim2.new(0, 0, 0, 0)
    Card.BackgroundColor3       = Color3.fromRGB(12, 14, 22)
    Card.BackgroundTransparency = 0.1   -- شفافية خفيفة تظهر الخلفية
    Card.BorderSizePixel        = 0
    corner(Card, 16)

    -- حدود ملوّنة
    local borderStroke = Instance.new("UIStroke", Card)
    borderStroke.Thickness        = 1.2
    borderStroke.Transparency     = 0.05
    borderStroke.ApplyStrokeMode  = Enum.ApplyStrokeMode.Border
    local bGrad = Instance.new("UIGradient", borderStroke)
    bGrad.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, A),
        ColorSequenceKeypoint.new(1, B),
    }
    bGrad.Rotation = 45

    -- ── زر إغلاق — X نص بسيط بدون إطار ──
    local CloseBtn
    if opts.closable then
        CloseBtn = Instance.new("TextButton", Card)
        CloseBtn.AnchorPoint             = Vector2.new(1, 0)
        CloseBtn.Position                = UDim2.new(1, -8, 0, 6)
        CloseBtn.Size                    = UDim2.new(0, 28, 0, 28)
        CloseBtn.BackgroundTransparency  = 1   -- بدون خلفية
        CloseBtn.BorderSizePixel         = 0
        CloseBtn.Text                    = "X"
        CloseBtn.TextColor3              = Color3.fromRGB(180, 185, 205)
        CloseBtn.Font                    = Enum.Font.GothamBold
        CloseBtn.TextSize                = 14
        CloseBtn.AutoButtonColor         = false
        -- تأثير hover فقط على اللون
        CloseBtn.MouseEnter:Connect(function()
            CloseBtn.TextColor3 = Color3.fromRGB(240, 80, 80)
        end)
        CloseBtn.MouseLeave:Connect(function()
            CloseBtn.TextColor3 = Color3.fromRGB(180, 185, 205)
        end)
    end

    -- ── العنوان ──
    local Title = Instance.new("TextLabel", Card)
    Title.Position               = UDim2.new(0, 8, 0, 8)
    Title.Size                   = UDim2.new(1, -16, 0, 16)
    Title.BackgroundTransparency = 1
    Title.Text                   = i18n.T("lang.title")
    Title.TextColor3             = A
    Title.Font                   = Enum.Font.GothamBold
    Title.TextSize               = 13
    Title.TextXAlignment         = Enum.TextXAlignment.Center

    -- ── العنوان الفرعي ──
    local Sub = Instance.new("TextLabel", Card)
    Sub.Position               = UDim2.new(0, 8, 0, 26)
    Sub.Size                   = UDim2.new(1, -16, 0, 11)
    Sub.BackgroundTransparency = 1
    Sub.Text                   = i18n.T("lang.subtitle")
    Sub.TextColor3             = Color3.fromRGB(120, 128, 155)
    Sub.Font                   = Enum.Font.Gotham
    Sub.TextSize               = 8
    Sub.TextXAlignment         = Enum.TextXAlignment.Center

    -- ── فاصل ──
    local Sep = Instance.new("Frame", Card)
    Sep.Position         = UDim2.new(0, SIDE, 0, HDR_H - 2)
    Sep.Size             = UDim2.new(1, -SIDE * 2, 0, 1)
    Sep.BackgroundColor3 = Color3.fromRGB(40, 45, 62)
    Sep.BorderSizePixel  = 0

    -- ──────────────────────────────────────────────
    -- ScrollingFrame — 3 صفوف ظاهرة ثم تمرير
    -- ──────────────────────────────────────────────
    local Scroll = Instance.new("ScrollingFrame", Card)
    Scroll.Position              = UDim2.new(0, SIDE, 0, HDR_H + 4)
    Scroll.Size                  = UDim2.new(1, -SIDE * 2, 0, GRID_H)
    Scroll.BackgroundTransparency = 1
    Scroll.BorderSizePixel       = 0
    Scroll.ScrollBarThickness    = 2
    Scroll.ScrollBarImageColor3  = A
    Scroll.ScrollBarImageTransparency = 0.3
    Scroll.CanvasSize            = UDim2.new(0, 0, 0, 0)
    Scroll.AutomaticCanvasSize   = Enum.AutomaticSize.Y
    Scroll.ElasticBehavior       = Enum.ElasticBehavior.Always
    Scroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
    pad(Scroll, 0, 2, 0, 4)

    -- UIGridLayout — 3 أعمدة
    local Grid = Instance.new("UIGridLayout", Scroll)
    Grid.CellSize            = UDim2.new(1/COLS, -(math.ceil(CELL_G * (COLS-1)/COLS) + 1), 0, CELL_H)
    Grid.CellPadding         = UDim2.new(0, CELL_G, 0, CELL_G)
    Grid.FillDirection       = Enum.FillDirection.Horizontal
    Grid.SortOrder           = Enum.SortOrder.LayoutOrder
    Grid.HorizontalAlignment = Enum.HorizontalAlignment.Center
    Grid.VerticalAlignment   = Enum.VerticalAlignment.Top

    -- ──────────────────────────────────────────────
    -- بناء خلايا اللغات
    -- ──────────────────────────────────────────────
    local langCards    = {}
    local selectedCode = opts.preselected
    local Continue

    local function refreshSelection()
        for code, item in pairs(langCards) do
            local isSel = (code == selectedCode)
            tween(item.Frame, {
                BackgroundColor3       = isSel and A:Lerp(BLACK, 0.78) or Color3.fromRGB(18, 20, 30),
                BackgroundTransparency = isSel and 0.1 or 0.35,
            }, 0.14):Play()
            item.SelBar.Visible = isSel
            item.Check.Visible  = isSel
        end
        -- زر التأكيد يصير واضح بعد الاختيار (كان خافت قبل)
        if Continue then
            if selectedCode then
                tween(Continue, {
                    BackgroundTransparency = 0,
                    TextTransparency       = 0,
                }, 0.22):Play()
            end
        end
    end

    local order = i18n.Order or { "en", "ar", "ru", "pt" }
    for idx, code in ipairs(order) do
        local meta = i18n.Languages[code]
        if not meta then continue end

        local C = Instance.new("TextButton", Scroll)
        C.LayoutOrder            = idx
        C.BackgroundColor3       = Color3.fromRGB(18, 20, 30)
        C.BackgroundTransparency = 0.35
        C.AutoButtonColor        = false
        C.Text                   = ""
        corner(C, 8)
        local cs = stroke(C, Color3.fromRGB(42, 48, 66), 1, 0.55)

        -- شريط اختيار أخضر (يسار)
        local SelBar = Instance.new("Frame", C)
        SelBar.Size             = UDim2.new(0, 2, 0.65, 0)
        SelBar.Position         = UDim2.new(0, 0, 0.175, 0)
        SelBar.BackgroundColor3 = A
        SelBar.BorderSizePixel  = 0
        SelBar.Visible          = false
        Instance.new("UICorner", SelBar).CornerRadius = UDim.new(0, 2)

        -- العلم
        local Flag = Instance.new("TextLabel", C)
        Flag.AnchorPoint           = Vector2.new(0.5, 0)
        Flag.Position              = UDim2.new(0.5, 0, 0, 3)
        Flag.Size                  = UDim2.new(1, -4, 0, 21)
        Flag.BackgroundTransparency = 1
        Flag.Text                   = meta.flag
        Flag.TextSize               = 17
        Flag.Font                   = Enum.Font.GothamBold
        Flag.TextXAlignment         = Enum.TextXAlignment.Center
        Flag.TextYAlignment         = Enum.TextYAlignment.Center

        -- اسم اللغة
        local Name = Instance.new("TextLabel", C)
        Name.AnchorPoint           = Vector2.new(0.5, 1)
        Name.Position              = UDim2.new(0.5, 0, 1, -4)
        Name.Size                  = UDim2.new(1, -4, 0, 14)
        Name.BackgroundTransparency = 1
        Name.Text                   = meta.native
        Name.TextColor3             = Color3.fromRGB(210, 218, 232)
        Name.Font                   = Enum.Font.GothamBold
        Name.TextSize               = 9
        Name.TextXAlignment         = Enum.TextXAlignment.Center
        Name.TextTruncate           = Enum.TextTruncate.AtEnd

        -- ✓ علامة التحديد
        local Check = Instance.new("TextLabel", C)
        Check.AnchorPoint           = Vector2.new(1, 1)
        Check.Position              = UDim2.new(1, -2, 1, -2)
        Check.Size                  = UDim2.new(0, 11, 0, 11)
        Check.BackgroundTransparency = 1
        Check.Text                   = "✓"
        Check.TextColor3             = A
        Check.Font                   = Enum.Font.GothamBold
        Check.TextSize               = 9
        Check.Visible                = false

        -- Hover
        C.MouseEnter:Connect(function()
            if selectedCode ~= code then
                tween(C,  { BackgroundColor3 = Color3.fromRGB(24, 28, 42), BackgroundTransparency = 0.2 }, 0.1):Play()
                tween(cs, { Transparency = 0.2 }, 0.1):Play()
            end
        end)
        C.MouseLeave:Connect(function()
            if selectedCode ~= code then
                tween(C,  { BackgroundColor3 = Color3.fromRGB(18, 20, 30), BackgroundTransparency = 0.35 }, 0.1):Play()
                tween(cs, { Transparency = 0.55 }, 0.1):Play()
            end
        end)

        C.MouseButton1Click:Connect(function()
            selectedCode = code
            refreshSelection()
            Title.Text = i18n.TIn("lang.title",    code)
            Sub.Text   = i18n.TIn("lang.subtitle", code)
            if Continue then
                Continue.Text = i18n.TIn("lang.continue", code)
            end
        end)

        langCards[code] = { Frame = C, Check = Check, SelBar = SelBar }
    end

    -- ──────────────────────────────────────────────
    -- زر متابعة — مخفي حتى يختار المستخدم لغة
    -- ──────────────────────────────────────────────
    Continue = Instance.new("TextButton", Card)
    Continue.AnchorPoint             = Vector2.new(0.5, 1)
    Continue.Position                = UDim2.new(0.5, 0, 1, -(BTN_PAD + 2))
    Continue.Size                    = UDim2.new(1, -(SIDE * 2), 0, BTN_H)
    Continue.BackgroundColor3        = Color3.new(1, 1, 1)
    Continue.BackgroundTransparency  = 0.42    -- ظاهر بشكل معقول قبل الاختيار
    Continue.Text                    = i18n.T("lang.continue")
    Continue.TextColor3              = Color3.new(1, 1, 1)
    Continue.TextTransparency        = 0.28    -- النص مقروء حتى قبل الاختيار
    Continue.Font                    = Enum.Font.GothamBold
    Continue.TextSize                = 13
    Continue.AutoButtonColor         = false
    Continue.Visible                 = true    -- ظاهر من البداية
    corner(Continue, 9)

    local contBorder = Instance.new("UIStroke", Continue)
    contBorder.Thickness = 1
    contBorder.Transparency = 0.15
    local cg = Instance.new("UIGradient", contBorder)
    cg.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, A),
        ColorSequenceKeypoint.new(1, B),
    }
    cg.Rotation = 25

    local btnGrad = Instance.new("UIGradient", Continue)
    btnGrad.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, A:Lerp(BLACK, 0.5)),
        ColorSequenceKeypoint.new(1, B:Lerp(BLACK, 0.6)),
    }
    btnGrad.Rotation = 20

    -- ──────────────────────────────────────────────
    -- إغلاق + callback
    -- ──────────────────────────────────────────────
    local function close(picked)
        tween(Card,     { Size = UDim2.new(0, 0, 0, 0) }, 0.18):Play()
        tween(Backdrop, { BackgroundTransparency = 1 },   0.18):Play()
        task.wait(0.2)
        Screen:Destroy()
        if picked and onPick then onPick(picked) end
    end

    Continue.MouseButton1Click:Connect(function()
        if not selectedCode then return end
        close(selectedCode)
    end)

    if CloseBtn then
        CloseBtn.MouseButton1Click:Connect(function() close(nil) end)
    end

    -- ── فتح متحرك ──
    Card.Size = UDim2.new(0, CARD_W, 0, CARD_H)
    local scale = Instance.new("UIScale", Card)
    scale.Scale = 0.9
    tween(Backdrop, { BackgroundTransparency = 0.5 }, 0.12):Play()
    tween(scale, { Scale = 1 }, 0.14):Play()

    if selectedCode then
        task.wait(0.05)
        refreshSelection()
    end
end

return M
