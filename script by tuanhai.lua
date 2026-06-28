-- DỌN DẸP BẢN CŨ
if game.CoreGui:FindFirstChild("CheatMenu") then game.CoreGui.CheatMenu:Destroy() end

local player = game.Players.LocalPlayer
local uis = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local camera = workspace.CurrentCamera

-- CẤU HÌNH BIẾN
local settings = {aimEnabled = false, espEnabled = false, speedEnabled = false, fovRadius = 150, speedValue = 30}
local espObjects = {}
local clickCount = 0
local lastClick = tick()

-- 1. TẠO MENU CHÍNH
local screenGui = Instance.new("ScreenGui", game.CoreGui)
screenGui.Name = "CheatMenu"
local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 200, 0, 400) -- Tăng chiều cao thêm một chút
mainFrame.Position = UDim2.new(0.1, 0, 0.1, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.Draggable = true
mainFrame.Visible = true 

-- GHI CHÚ VÀ TIKTOK
local noteLabel = Instance.new("TextLabel", mainFrame)
noteLabel.Size = UDim2.new(1, 0, 0, 40)
noteLabel.Position = UDim2.new(0, 0, 0.82, 0)
noteLabel.Text = "Ấn 4 lần vào màn hình để Ẩn/Hiện"
noteLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
noteLabel.BackgroundTransparency = 1
noteLabel.TextSize = 9

local tiktokLabel = Instance.new("TextLabel", mainFrame)
tiktokLabel.Size = UDim2.new(1, 0, 0, 40)
tiktokLabel.Position = UDim2.new(0, 0, 0.90, 0)
tiktokLabel.Text = "TikTok: @Twuan.hai " -- THAY TÊN TIKTOK CỦA BẠN VÀO ĐÂY
tiktokLabel.TextColor3 = Color3.fromRGB(0, 255, 255)
tiktokLabel.BackgroundTransparency = 1
tiktokLabel.TextSize = 14
tiktokLabel.Font = Enum.Font.GothamBold

-- 2. LOGIC 4 LẦN NHẤN (ẨN/HIỆN MENU)
uis.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local now = tick()
        if now - lastClick < 0.5 then
            clickCount = clickCount + 1
        else
            clickCount = 1
        end
        lastClick = now
        
        if clickCount == 4 then
            mainFrame.Visible = not mainFrame.Visible
            clickCount = 0
        end
    end
end)

-- 3. CÁC NÚT ĐIỀU KHIỂN
local function createButton(name, pos, callback)
    local btn = Instance.new("TextButton", mainFrame)
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.Position = pos
    btn.Text = name .. ": OFF"
    btn.MouseButton1Click:Connect(function() callback(btn) end)
    return btn
end

createButton("Aimbot", UDim2.new(0.05, 0, 0.05, 0), function(btn)
    settings.aimEnabled = not settings.aimEnabled
    btn.Text = settings.aimEnabled and "Aimbot: ON" or "Aimbot: OFF"
end)

createButton("ESP", UDim2.new(0.05, 0, 0.20, 0), function(btn)
    settings.espEnabled = not settings.espEnabled
    btn.Text = settings.espEnabled and "ESP: ON" or "ESP: OFF"
end)

createButton("Speed", UDim2.new(0.05, 0, 0.35, 0), function(btn)
    settings.speedEnabled = not settings.speedEnabled
    btn.Text = settings.speedEnabled and "Speed: ON" or "Speed: OFF"
end)

local speedInput = Instance.new("TextBox", mainFrame)
speedInput.Size = UDim2.new(0.9, 0, 0, 40)
speedInput.Position = UDim2.new(0.05, 0, 0.50, 0)
speedInput.PlaceholderText = "SPEED (Enter)"
speedInput.Text = " Tốc độ (Enter)"
speedInput.FocusLost:Connect(function(enter) if enter then settings.speedValue = tonumber(speedInput.Text) or 30 end end)

-- 4. LOGIC RENDER
runService.RenderStepped:Connect(function()
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        player.Character.Humanoid.WalkSpeed = settings.speedEnabled and settings.speedValue or 16
    end

    for _, p in pairs(game.Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local head = p.Character:FindFirstChild("Head")
            local pos, onScreen = camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)

            if settings.espEnabled then
                if not espObjects[p.Name] then espObjects[p.Name] = {box = Drawing.new("Square"), line = Drawing.new("Line")} end
                local obj = espObjects[p.Name]
                if onScreen then
                    obj.box.Size = Vector2.new(50, 80); obj.box.Position = Vector2.new(pos.X - 25, pos.Y - 40); obj.box.Visible = true
                    obj.line.From = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y); obj.line.To = Vector2.new(pos.X, pos.Y); obj.line.Visible = true
                else
                    obj.box.Visible = false; obj.line.Visible = false
                end
            elseif espObjects[p.Name] then
                espObjects[p.Name].box:Remove(); espObjects[p.Name].line:Remove(); espObjects[p.Name] = nil
            end

            if settings.aimEnabled and head and onScreen then
                local dist = (Vector2.new(pos.X, pos.Y) - Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)).Magnitude
                if dist < settings.fovRadius then
                    local ray = Ray.new(camera.CFrame.Position, (head.Position - camera.CFrame.Position).Unit * 500)
                    local hit = workspace:FindPartOnRayWithIgnoreList(ray, {player.Character, workspace.CurrentCamera})
                    if hit and hit:IsDescendantOf(p.Character) then
                        camera.CFrame = CFrame.new(camera.CFrame.Position, head.Position)
                    end
                end
            end
        end
    end
end)