local BASE = "https://raw.githubusercontent.com/st4rs0ulbr-hub/ST4RHUB/refs/heads/main/"
local ok, status = pcall(function()
    return game:HttpGet(BASE .. "STATUS.txt", true)
end)

status = ok and (status or "") or ""
status = status:gsub("%s+", "")

if status == "ON" then
    loadstring(game:HttpGet(BASE .. "ST4RHUB_MAIN.lua", true))()
else
    local CoreGui = game:GetService("CoreGui")
    local sg = Instance.new("ScreenGui")
    sg.Name = "ST4R_HUB_Maint"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 2147483647
    sg.Parent = CoreGui

    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(0, 320, 0, 110)
    bg.Position = UDim2.new(0.5, -160, 0, 20)
    bg.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    bg.BorderSizePixel = 0
    bg.Parent = sg
    Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 12)
    local st = Instance.new("UIStroke", bg)
    st.Color = Color3.fromRGB(255, 215, 0)
    st.Thickness = 1.5

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 34)
    title.Position = UDim2.new(0, 0, 0, 6)
    title.BackgroundTransparency = 1
    title.Text = "ST4R HUB  •  UPDATING"
    title.TextColor3 = Color3.fromRGB(255, 215, 0)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 15
    title.Parent = bg

    local msg = Instance.new("TextLabel")
    msg.Size = UDim2.new(1, -20, 0, 50)
    msg.Position = UDim2.new(0, 10, 0, 44)
    msg.BackgroundTransparency = 1
    msg.Text = "We are currently updating the hub.\nPlease wait and try again in a few minutes."
    msg.TextColor3 = Color3.fromRGB(230, 230, 240)
    msg.Font = Enum.Font.Gotham
    msg.TextSize = 12
    msg.TextWrapped = true
    msg.TextYAlignment = Enum.TextYAlignment.Top
    msg.Parent = bg

    task.delay(6, function()
        pcall(function() sg:Destroy() end)
    end)

    warn("[ST4R HUB] Em atualizacao. Status:", status)
end
