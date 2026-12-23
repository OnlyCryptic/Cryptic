return function(bar, color)
    local chip = bar:FindFirstChild("LangChip")
    if not chip then return end
    chip.Size = UDim2.fromOffset(26, 24)
    for _, child in ipairs(chip:GetChildren()) do
        if child:IsA("TextLabel") then child.Visible = false end
    end

    local fallback = Instance.new("TextLabel")
    fallback.Size = UDim2.new(1, 0, 1, 0)
    fallback.BackgroundTransparency = 1
    fallback.Text = "A"
    fallback.TextSize = 10
    fallback.Font = Enum.Font.GothamBold
    fallback.TextColor3 = color
    fallback.Parent = chip

    local function load()
        local path = "Cryptic/Images/icon_lang.png"
        if not isfile(path) then
            writefile(path, game:HttpGet("https://raw.githubusercontent.com/OnlyCryptic/Cryptic/main/icon_lang.png"))
        end
        local getAsset = getcustomasset or getsynasset
        local icon = Instance.new("ImageLabel")
        icon.Size = UDim2.fromOffset(16, 16)
        icon.Position = UDim2.new(0.5, -8, 0.5, -8)
        icon.BackgroundTransparency = 1
        icon.Image = getAsset(path)
        icon.Parent = chip
        fallback.Visible = false
    end
    task.spawn(function() pcall(load) end)
end
