--// DRAGON HUB - UI ONLY
--// หน้าต่าง UI + ปุ่มเปิด/ปิดแบบแคปซูล (โลโก้ D สีแดง + ชื่อ DRAGONHUB)

local LOGO_URL = "https://raw.githubusercontent.com/dragon2012y-create/effective-potato/refs/heads/main/file_00000000a6049211a704ea35deee5948.png"
local LOGO_FILE = "DragonHub_logo.png"

-- โหลดรูปโลโก้ลงเครื่องครั้งแรก แล้วใช้ซ้ำ (ต้องมี writefile / getcustomasset ในตัวรัน)
local function getLogo()
    local ok, asset = pcall(function()
        if not (isfile and isfile(LOGO_FILE)) then
            writefile(LOGO_FILE, game:HttpGet(LOGO_URL))
        end
        local loader = getcustomasset or getsynasset
        return loader(LOGO_FILE)
    end)
    if ok and asset and asset ~= "" then
        return asset, true
    end
    return LOGO_URL, false
end

local logo, logoLoaded = getLogo()

local WindUI = loadstring(game:HttpGet(
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
))()

local Window = WindUI:CreateWindow({
    Title = "DRAGON HUB",
    Icon = logoLoaded and logo or "",
    IconSize = 40,
    Folder = "MyTestHub",
    Size = UDim2.fromOffset(500, 400),
    Theme = "Dark",
    Transparent = true,
})

-- ปุ่มเปิด/ปิดแบบแคปซูล (โลโก้ + ชื่อ + ไอคอนย่อ) ลากย้ายตำแหน่งได้
pcall(function()
    Window:EditOpenButton({
        Title = "DRAGONHUB",
        Icon = logo,
        CornerRadius = UDim.new(0, 16),
        StrokeThickness = 3,
        Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
        OnlyMobile = false,
        Enabled = true,
        Draggable = true,
    })
end)

-- แท็บว่าง
local MainTab = Window:Tab({
    Title = "หน้าหลัก",
    Icon = "house",
})

-- ===================== วิ่งเร็ว =====================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- รันสคริปต์ซ้ำ: ตัดลูปเก่าทิ้ง กันซ้อนกัน
pcall(function()
    local g = getgenv and getgenv() or _G
    if g.DragonSpeedConn then g.DragonSpeedConn:Disconnect() end
end)

local Speed = { Enabled = false, Value = 50, Original = nil }

local function getHum()
    local ch = LocalPlayer.Character
    return ch and ch:FindFirstChildOfClass("Humanoid")
end

local function restoreSpeed()
    local hum = getHum()
    if hum and Speed.Original then hum.WalkSpeed = Speed.Original end
    Speed.Original = nil
end

-- ย้ำค่าความเร็วทุกเฟรม กันเกมรีเซ็ตกลับ
local conn = RunService.Heartbeat:Connect(function()
    if not Speed.Enabled then return end
    local hum = getHum()
    if not hum then return end
    if not Speed.Original and hum.WalkSpeed ~= Speed.Value then
        Speed.Original = hum.WalkSpeed
    end
    if hum.WalkSpeed ~= Speed.Value then hum.WalkSpeed = Speed.Value end
end)
pcall(function()
    local g = getgenv and getgenv() or _G
    g.DragonSpeedConn = conn
end)

LocalPlayer.CharacterAdded:Connect(function() Speed.Original = nil end)

MainTab:Section({ Title = "วิ่งเร็ว" })

-- ปุ่ม ? กดแล้วขึ้นหน้าต่างอ่านคำอธิบาย
MainTab:Button({
    Title = "?  วิ่งเร็วคืออะไร",
    Desc = "กดเพื่ออ่านคำอธิบาย",
    Icon = "circle-help",
    Callback = function()
        local info = "วิ่งเร็ว คือการเพิ่มความเร็วเดินของตัวละครให้เร็วกว่าปกติ\n\n"
            .. "วิธีใช้\n"
            .. "1. พิมพ์ตัวเลขความเร็วในช่อง \"ความเร็ว\" แล้วกด Enter หรือแตะนอกช่อง\n"
            .. "2. เปิดสวิตช์ \"วิ่งเร็ว\" ตัวละครจะวิ่งเร็วตามตัวเลขที่ใส่\n"
            .. "3. ปิดสวิตช์ ความเร็วจะกลับเป็นค่าเดิมของตัวละคร\n\n"
            .. "ปกติเกมส่วนใหญ่เดินที่ความเร็ว 16 ใส่ตัวเลขได้ไม่จำกัด แต่ถ้าสูงมากตัวละครอาจควบคุมยากหรือหลุดแมพ"
        local ok = pcall(function()
            Window:Dialog({
                Icon = "circle-help",
                Title = "วิ่งเร็ว",
                Content = info,
                Buttons = { { Title = "เข้าใจแล้ว", Variant = "Primary", Callback = function() end } },
            })
        end)
        if not ok then
            pcall(function()
                WindUI:Notify({ Title = "วิ่งเร็ว", Content = info, Duration = 12 })
            end)
        end
    end,
})

MainTab:Input({
    Title = "ความเร็ว",
    Desc = "พิมพ์ตัวเลขได้ไม่จำกัด",
    Value = "50",
    Type = "Input",
    Placeholder = "พิมพ์ตัวเลขความเร็ว",
    Callback = function(text)
        local n = tonumber(text)
        if n and n == n and n ~= math.huge and n >= 0 then
            Speed.Value = n
        end
    end,
})

MainTab:Toggle({
    Title = "วิ่งเร็ว",
    Value = false,
    Callback = function(v)
        Speed.Enabled = v
        if v then
            local hum = getHum()
            if hum and not Speed.Original then Speed.Original = hum.WalkSpeed end
        else
            restoreSpeed()
        end
    end,
})

-- จัดเลย์เอาต์ 2 คอลัมน์: ฟังก์ชันวิ่งเร็วอยู่ฝั่งซ้ายของเส้นแบ่งกลาง (ฝั่งขวาเว้นไว้ใส่ฟังก์ชันถัดไป)
task.spawn(function()
    local want = {
        ["วิ่งเร็ว"] = true,
        ["?  วิ่งเร็วคืออะไร"] = true,
        ["ความเร็ว"] = true,
    }
    local roots = {}
    pcall(function() if gethui then table.insert(roots, gethui()) end end)
    table.insert(roots, game:GetService("CoreGui"))
    pcall(function() table.insert(roots, LocalPlayer:WaitForChild("PlayerGui", 3)) end)

    local done = {}
    for _ = 1, 8 do
        task.wait(0.4)
        local found = 0
        for _, root in ipairs(roots) do
            local okList, kids = pcall(function() return root:GetChildren() end)
            if okList then
                for _, gui in ipairs(kids) do
                    if gui:IsA("ScreenGui") then
                        local okD, desc = pcall(function() return gui:GetDescendants() end)
                        if okD then
                            for _, o in ipairs(desc) do
                                if o:IsA("TextLabel") and want[o.Text] then
                                    -- ไต่ขึ้นไปหาเฟรมของแถว (ลูกตรงของกรอบเลื่อนในแท็บ)
                                    local fr = o.Parent
                                    while fr and not (fr.Parent and fr.Parent:IsA("ScrollingFrame")
                                        and fr.Parent:FindFirstChildOfClass("UIListLayout")) do
                                        fr = fr.Parent
                                    end
                                    if fr and not done[fr] then
                                        done[fr] = true
                                        found += 1
                                        local list = fr.Parent:FindFirstChildOfClass("UIListLayout")
                                        list.HorizontalAlignment = Enum.HorizontalAlignment.Left
                                        fr.Size = UDim2.new(0.5, -4, fr.Size.Y.Scale, fr.Size.Y.Offset)
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        if found > 0 or next(done) then break end
    end
end)

pcall(function()
    Window:SelectTab(1)
end)
