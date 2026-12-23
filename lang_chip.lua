return function(bar, color)
    -- bigger, brighter, more spaced window buttons
    for _, holder in ipairs(bar:GetChildren()) do
        local layout = holder:IsA("Frame") and holder:FindFirstChildOfClass("UIListLayout")
        if layout then
            holder.Size = UDim2.fromOffset(72, 32)
            layout.Padding = UDim.new(0, 12)
            for _, btn in ipairs(holder:GetChildren()) do
                if btn:IsA("TextButton") then
                    local function brighten()
                        btn.TextColor3 = color
                        btn.BackgroundTransparency = 0.5
                    end
                    btn.Size = UDim2.fromOffset(30, 30)
                    btn.TextSize = 16
                    brighten()
                    btn.MouseLeave:Connect(function() task.delay(0.2, brighten) end)
                end
            end
        end
    end

    -- bigger FPS / ping line in the player card
    for _, label in ipairs(bar.Parent:GetDescendants()) do
        if label:IsA("TextLabel") and label.Position.X.Offset == 33
            and label.Position.Y.Offset == 17 and label.Size.Y.Offset == 11 then
            label.Position = UDim2.new(0, 33, 0, 16)
            label.Size = UDim2.new(1, -38, 0, 14)
            label.TextSize = 11
        end
    end

    local chip = bar:FindFirstChild("LangChip")
    if not chip then return end
    chip.Size = UDim2.fromOffset(30, 30)
    chip.Position = UDim2.new(1, -94, 0.5, 0)
    for _, child in ipairs(chip:GetChildren()) do
        if child:IsA("TextLabel") then child.Visible = false end
    end

    local fallback = Instance.new("TextLabel")
    fallback.Size = UDim2.new(1, 0, 1, 0)
    fallback.BackgroundTransparency = 1
    fallback.Text = "A"
    fallback.TextSize = 13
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
        icon.Size = UDim2.fromOffset(20, 20)
        icon.Position = UDim2.new(0.5, -10, 0.5, -10)
        icon.BackgroundTransparency = 1
        icon.Image = getAsset(path)
        icon.ImageColor3 = color
        icon.Parent = chip
        fallback.Visible = false
    end
    task.spawn(function() pcall(load) end)
end
