--[[ 
    PROJECT: HOHO HUB REMAKE - ANYA BLOX TRÁI CÂY EDITION
    VERSION: 3.0 PREMIUM - 1 KEY = 3 IP + AUTO SAVE KEY
    
    KEY FLOW (lần đầu):
    1. Tắt VPN
    2. Vào: https://clientclone.ayabloxtraicay.site/key.php
    3. Nhấn TẠO LINK → vượt link4m → nhận key
    4. Paste key → VERIFY → key được lưu tự động vào file
    
    KEY FLOW (lần sau):
    - Script tự đọc key đã lưu → tự verify → tự kích hoạt
    - Key hết hạn 24h → tự xóa file → hiện lại UI nhập key mới

    ĐỔI KEY BANANA: Chỉ cần sửa file getscriptkey.php trên server
]]

local CoreGui          = game:GetService("CoreGui")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players          = game:GetService("Players")
local HttpService      = game:GetService("HttpService")
local LocalPlayer      = Players.LocalPlayer

-- ============================================================
-- 1. THEME
-- ============================================================
local Theme = {
    Background = Color3.fromRGB(15, 20, 35),
    CardBG     = Color3.fromRGB(25, 35, 60),
    Stroke     = Color3.fromRGB(0, 255, 255),
    TextWhite  = Color3.fromRGB(255, 255, 255),
    TextGray   = Color3.fromRGB(180, 210, 230),
    TextGold   = Color3.fromRGB(255, 220, 100),
    TextPurple = Color3.fromRGB(192, 132, 252),
    Success    = Color3.fromRGB(0, 255, 150),
    Error      = Color3.fromRGB(255, 80, 80),
    VPN        = Color3.fromRGB(168, 85, 247),
    Discord    = Color3.fromRGB(88, 101, 242),
    Gradient   = ColorSequence.new{
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 215, 80)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 255, 255))
    }
}

-- ============================================================
-- 2. CẤU HÌNH
-- ============================================================
local GET_KEY_URL    = "https://clientclone.ayabloxtraicay.site/key.php"
local VERIFY_URL     = "https://clientclone.ayabloxtraicay.site/verify.php"
local SCRIPT_KEY_URL = "https://clientclone.ayabloxtraicay.site/getscriptkey.php"
local WEBHOOK_URL    = "https://clientclone.ayabloxtraicay.site/getwebhook.php"
local DISCORD_URL    = "https://discord.gg/THAY_DISCORD_VAO_DAY"
local SAVED_KEY_FILE = "AnyaHub_SavedKey.txt"
local AUTO_FILE      = "AnyaHub_AutoLaunch.txt"

-- ============================================================
-- 3. KEY SAVE / LOAD / DELETE
-- ============================================================
local function SaveKey(key)
    pcall(function() writefile(SAVED_KEY_FILE, key) end)
end

local function LoadSavedKey()
    local ok, result = pcall(function()
        if isfile(SAVED_KEY_FILE) then
            return string.gsub(readfile(SAVED_KEY_FILE) or "", "%s+", "")
        end
        return nil
    end)
    if ok and result and #result > 5 then return result end
    return nil
end

local function DeleteSavedKey()
    pcall(function()
        if isfile(SAVED_KEY_FILE) then delfile(SAVED_KEY_FILE) end
    end)
end

-- ============================================================
-- 4. FETCH KEY BANANA TỪ SERVER (cần userkey hợp lệ)
-- ============================================================
local function FetchBananaKey(userkey)
    local ok, result = pcall(function()
        return game:HttpGet(SCRIPT_KEY_URL .. "?userkey=" .. (userkey or ""))
    end)
    if ok and result and #result > 5 and not result:find("Not Found") then
        return string.gsub(result, "%s+", "")
    end
    return ""
end

-- ============================================================
-- 4b. FETCH WEBHOOK URL TỪ SERVER (cần userkey hợp lệ)
-- ============================================================
local function FetchWebhook(userkey)
    local ok, result = pcall(function()
        return game:HttpGet(WEBHOOK_URL .. "?userkey=" .. (userkey or ""))
    end)
    if ok and result and #result > 20 and not result:find("Not Found") then
        return string.gsub(result, "%s+", "")
    end
    return ""
end

-- ============================================================
-- 5. AUTO LAUNCH SETTINGS
-- ============================================================
local AutoLaunchSettings = { MainBanana = false, KaitunBanana = false }

local function SaveAutoLaunch()
    pcall(function() writefile(AUTO_FILE, HttpService:JSONEncode(AutoLaunchSettings)) end)
end

local function LoadAutoLaunch()
    local ok, result = pcall(function()
        if isfile(AUTO_FILE) then return HttpService:JSONDecode(readfile(AUTO_FILE)) end
        return nil
    end)
    if ok and result then AutoLaunchSettings = result; return true end
    return false
end

-- ============================================================
-- 6. XÓA UI CŨ
-- ============================================================
do
    local old = CoreGui:FindFirstChild("HoHo_Anya_TraiCay_NoLag")
    if old then old:Destroy() end
end

-- ============================================================
-- 7. SCREEN GUI
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name           = "HoHo_Anya_TraiCay_NoLag"
ScreenGui.ResetOnSpawn   = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent         = CoreGui

-- ============================================================
-- 8. DRAGGABLE
-- ============================================================
local function MakeDraggable(obj)
    local drag, dragInput, dragStart, startPos = false
    obj.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
            drag = true; dragStart = i.Position; startPos = obj.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then drag = false end
            end)
        end
    end)
    obj.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch then dragInput = i end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if i == dragInput and drag then
            local d = i.Position - dragStart
            obj.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

-- ============================================================
-- 9. NOTIFICATION
-- ============================================================
local NotiContainer = Instance.new("Frame")
NotiContainer.BackgroundTransparency = 1
NotiContainer.Position = UDim2.new(1,-320,0,10)
NotiContainer.Size     = UDim2.new(0,310,1,-20)
NotiContainer.ZIndex   = 999
NotiContainer.Parent   = ScreenGui
local NotiLayout = Instance.new("UIListLayout")
NotiLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotiLayout.Padding   = UDim.new(0,10)
NotiLayout.Parent    = NotiContainer

local function Notify(title, msg, dur, t)
    local c = (t=="success") and Theme.Success or (t=="error") and Theme.Error
           or (t=="vpn") and Theme.VPN or Theme.Stroke
    local F = Instance.new("Frame"); F.BackgroundColor3 = Theme.CardBG
    F.Size = UDim2.new(1,0,0,0); F.ClipsDescendants = true
    F.BackgroundTransparency = 1; F.Parent = NotiContainer
    local FC = Instance.new("UICorner"); FC.CornerRadius = UDim.new(0,8); FC.Parent = F
    local FS = Instance.new("UIStroke"); FS.Color = c; FS.Thickness = 2; FS.Parent = F
    local FT = Instance.new("TextLabel"); FT.BackgroundTransparency = 1
    FT.Position = UDim2.new(0,15,0,8); FT.Size = UDim2.new(1,-30,0,20)
    FT.Font = Enum.Font.GothamBold; FT.Text = title; FT.TextColor3 = c
    FT.TextSize = 14; FT.TextXAlignment = Enum.TextXAlignment.Left; FT.Parent = F
    local FM = Instance.new("TextLabel"); FM.BackgroundTransparency = 1
    FM.Position = UDim2.new(0,15,0,30); FM.Size = UDim2.new(1,-30,1,-38)
    FM.Font = Enum.Font.Gotham; FM.Text = msg; FM.TextColor3 = Theme.TextWhite
    FM.TextSize = 12; FM.TextXAlignment = Enum.TextXAlignment.Left
    FM.TextYAlignment = Enum.TextYAlignment.Top; FM.TextWrapped = true; FM.Parent = F
    TweenService:Create(F,TweenInfo.new(0.3),{BackgroundTransparency=0}):Play()
    TweenService:Create(F,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.new(1,0,0,80)}):Play()
    task.delay(dur or 3, function()
        TweenService:Create(F,TweenInfo.new(0.3),{BackgroundTransparency=1,Size=UDim2.new(1,0,0,0)}):Play()
        task.wait(0.31); if F and F.Parent then F:Destroy() end
    end)
end

-- ============================================================
-- 10. LOADING SCREEN
-- ============================================================
local LoadingFrame = Instance.new("Frame")
LoadingFrame.BackgroundColor3 = Color3.fromRGB(10,15,25)
LoadingFrame.BorderSizePixel  = 0
LoadingFrame.Size             = UDim2.new(1,0,1,0)
LoadingFrame.ZIndex           = 100
LoadingFrame.Visible          = false
LoadingFrame.Parent           = ScreenGui

local function MkLbl(parent, pos, size, text, sz, bold, zidx)
    local L = Instance.new("TextLabel"); L.Parent = parent
    L.BackgroundTransparency = 1; L.Position = pos; L.Size = size
    L.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    L.Text = text; L.TextColor3 = Theme.TextWhite; L.TextSize = sz; L.TextTransparency = 1
    if zidx then L.ZIndex = zidx end; return L
end

local LogoImg = Instance.new("ImageLabel")
LogoImg.BackgroundTransparency = 1; LogoImg.AnchorPoint = Vector2.new(0.5,0.5)
LogoImg.Position = UDim2.new(0.5,0,0.38,0); LogoImg.Size = UDim2.new(0,80,0,80)
LogoImg.Image = "rbxthumb://type=Asset&id=93807043600962&w=420&h=420"
LogoImg.ImageTransparency = 1; LogoImg.Parent = LoadingFrame
local LIC = Instance.new("UICorner"); LIC.CornerRadius = UDim.new(1,0); LIC.Parent = LogoImg

local LoadingText = MkLbl(LoadingFrame,UDim2.new(0.5,0,0.55,0),UDim2.new(0,400,0,30),"ĐANG TẢI ANYA SYSTEM...",18,true)
LoadingText.AnchorPoint = Vector2.new(0.5,0)
local LTG = Instance.new("UIGradient"); LTG.Color = Theme.Gradient; LTG.Parent = LoadingText

local ProgressBG = Instance.new("Frame"); ProgressBG.BackgroundColor3 = Theme.CardBG
ProgressBG.AnchorPoint = Vector2.new(0.5,0); ProgressBG.Position = UDim2.new(0.5,0,0.62,0)
ProgressBG.Size = UDim2.new(0,400,0,8); ProgressBG.Parent = LoadingFrame
local PBC = Instance.new("UICorner"); PBC.CornerRadius = UDim.new(1,0); PBC.Parent = ProgressBG
local PBS = Instance.new("UIStroke"); PBS.Color = Theme.Stroke; PBS.Thickness = 1; PBS.Transparency = 0.5; PBS.Parent = ProgressBG

local ProgressFill = Instance.new("Frame"); ProgressFill.BackgroundColor3 = Theme.Stroke
ProgressFill.BorderSizePixel = 0; ProgressFill.Size = UDim2.new(0,0,1,0); ProgressFill.Parent = ProgressBG
local PFC = Instance.new("UICorner"); PFC.CornerRadius = UDim.new(1,0); PFC.Parent = ProgressFill
local PFG = Instance.new("UIGradient"); PFG.Color = Theme.Gradient; PFG.Parent = ProgressFill

local ProgressPct = MkLbl(LoadingFrame,UDim2.new(0.5,0,0.66,0),UDim2.new(0,400,0,25),"0%",14,false)
ProgressPct.AnchorPoint = Vector2.new(0.5,0); ProgressPct.TextColor3 = Theme.TextGray
local StatusLbl = MkLbl(LoadingFrame,UDim2.new(0.5,0,0.72,0),UDim2.new(0,400,0,20),"Khởi tạo...",12,false)
StatusLbl.AnchorPoint = Vector2.new(0.5,0); StatusLbl.TextColor3 = Theme.TextGray

-- ============================================================
-- 11. WELCOME POPUP
-- ============================================================
local function ShowWelcome()
    local WF = Instance.new("Frame"); WF.BackgroundColor3 = Theme.Background
    WF.AnchorPoint = Vector2.new(0.5,0.5); WF.Position = UDim2.new(0.5,0,0.5,0)
    WF.Size = UDim2.new(0,0,0,0); WF.ZIndex = 150; WF.Parent = ScreenGui
    local WFC = Instance.new("UICorner"); WFC.CornerRadius = UDim.new(0,15); WFC.Parent = WF
    local WFS = Instance.new("UIStroke"); WFS.Color = Theme.Stroke; WFS.Thickness = 3; WFS.Parent = WF
    local WFG = Instance.new("UIGradient"); WFG.Color = Theme.Gradient; WFG.Rotation = 90; WFG.Parent = WFS
    local WIcon = Instance.new("ImageLabel"); WIcon.BackgroundTransparency = 1
    WIcon.AnchorPoint = Vector2.new(0.5,0); WIcon.Position = UDim2.new(0.5,0,0,20)
    WIcon.Size = UDim2.new(0,80,0,80); WIcon.Image = "rbxthumb://type=Asset&id=93807043600962&w=420&h=420"
    WIcon.Parent = WF
    local IC = Instance.new("UICorner"); IC.CornerRadius = UDim.new(1,0); IC.Parent = WIcon
    local function WL(pos,text,size,bold,color)
        local L = Instance.new("TextLabel"); L.Parent = WF; L.BackgroundTransparency = 1
        L.Position = pos; L.Size = UDim2.new(1,0,0,30)
        L.Font = bold and Enum.Font.GothamBlack or Enum.Font.Gotham
        L.Text = text; L.TextColor3 = color or Theme.TextWhite; L.TextSize = size; return L
    end
    local T1 = WL(UDim2.new(0,0,0,110),"CHÀO MỪNG ĐẾN VỚI",20,true)
    local TG = Instance.new("UIGradient"); TG.Color = Theme.Gradient; TG.Parent = T1
    WL(UDim2.new(0,0,0,145),"ANYA BLOX TRÁI CÂY",24,true,Theme.Stroke)
    WL(UDim2.new(0,0,0,185),"Người dùng: "..LocalPlayer.Name,14,false,Theme.TextGray)
    local WM = Instance.new("TextLabel"); WM.Parent = WF; WM.BackgroundTransparency = 1
    WM.Position = UDim2.new(0,20,0,220); WM.Size = UDim2.new(1,-40,0,50)
    WM.Font = Enum.Font.Gotham; WM.TextWrapped = true
    WM.TextColor3 = Theme.TextWhite; WM.TextSize = 13
    WM.Text = "🎉 Cảm ơn bạn đã sử dụng!\nChúc bạn có trải nghiệm tuyệt vời! 🚀"
    TweenService:Create(WF,TweenInfo.new(0.5,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.new(0,450,0,300)}):Play()
    task.delay(3.5, function()
        TweenService:Create(WF,TweenInfo.new(0.4),{Size=UDim2.new(0,0,0,0)}):Play()
        task.wait(0.4); if WF and WF.Parent then WF:Destroy() end
    end)
end

-- ============================================================
-- 12. LOADING SEQUENCE
-- ============================================================
local function RunLoadingSequence()
    LoadingFrame.Visible = true
    local steps = {
        {p=0.15,s="Đang kết nối server...",t=0.3},
        {p=0.35,s="Đang tải UI components...",t=0.4},
        {p=0.55,s="Đang khởi tạo hệ thống...",t=0.3},
        {p=0.75,s="Đang load script engine...",t=0.4},
        {p=0.90,s="Hoàn tất khởi tạo...",t=0.3},
        {p=1.00,s="Sẵn sàng! ✅",t=0.2},
    }
    for _, obj in ipairs({LogoImg,LoadingText,ProgressPct,StatusLbl}) do
        TweenService:Create(obj,TweenInfo.new(0.5),{
            [obj:IsA("ImageLabel") and "ImageTransparency" or "TextTransparency"]=0}):Play()
    end
    task.wait(0.6)
    for _, step in ipairs(steps) do
        StatusLbl.Text = step.s; ProgressPct.Text = math.floor(step.p*100).."%"
        TweenService:Create(ProgressFill,TweenInfo.new(step.t,Enum.EasingStyle.Quad),{Size=UDim2.new(step.p,0,1,0)}):Play()
        task.wait(step.t)
    end
    task.wait(0.3)
    for _, obj in ipairs({LoadingFrame,LogoImg,LoadingText,ProgressBG,PBS,ProgressFill,ProgressPct,StatusLbl}) do
        local prop = obj:IsA("Frame") and "BackgroundTransparency"
                  or obj:IsA("UIStroke") and "Transparency"
                  or obj:IsA("ImageLabel") and "ImageTransparency" or "TextTransparency"
        TweenService:Create(obj,TweenInfo.new(0.5),{[prop]=1}):Play()
    end
    task.wait(0.5); LoadingFrame:Destroy(); ShowWelcome()
    task.wait(0.5); Notify("Anya System","UI đã sẵn sàng! Nhấn logo để mở.",3,"success")
end

-- ============================================================
-- 13. TOGGLE BTN
-- ============================================================
local ToggleBtn = Instance.new("ImageButton")
ToggleBtn.BackgroundColor3 = Theme.CardBG; ToggleBtn.BorderSizePixel = 0
ToggleBtn.AutoButtonColor = false; ToggleBtn.ClipsDescendants = true
ToggleBtn.Position = UDim2.new(0.02,0,0.2,0); ToggleBtn.Size = UDim2.new(0,50,0,50)
ToggleBtn.Image = "rbxthumb://type=Asset&id=93807043600962&w=420&h=420"
ToggleBtn.ScaleType = Enum.ScaleType.Fit; ToggleBtn.Visible = false; ToggleBtn.Parent = ScreenGui
local TBC = Instance.new("UICorner"); TBC.CornerRadius = UDim.new(1,0); TBC.Parent = ToggleBtn
local TBS = Instance.new("UIStroke"); TBS.Color = Theme.Stroke; TBS.Thickness = 2; TBS.Parent = ToggleBtn
MakeDraggable(ToggleBtn)

-- ============================================================
-- 14. MAIN FRAME
-- ============================================================
local MainFrame = Instance.new("Frame")
MainFrame.BackgroundColor3 = Theme.Background; MainFrame.AnchorPoint = Vector2.new(0.5,0.5)
MainFrame.Position = UDim2.new(0.5,0,0.5,0); MainFrame.Size = UDim2.new(0,420,0,320)
MainFrame.ClipsDescendants = true; MainFrame.Visible = false; MainFrame.Parent = ScreenGui
local MFC = Instance.new("UICorner"); MFC.CornerRadius = UDim.new(0,12); MFC.Parent = MainFrame
local MFS = Instance.new("UIStroke"); MFS.Color = Theme.Stroke; MFS.Thickness = 2; MFS.Parent = MainFrame
MakeDraggable(MainFrame)

local Header = Instance.new("Frame")
Header.BackgroundTransparency = 1; Header.Size = UDim2.new(1,0,0,45); Header.Parent = MainFrame
local LogoText = Instance.new("TextLabel")
LogoText.BackgroundTransparency = 1; LogoText.Position = UDim2.new(0,15,0,0)
LogoText.Size = UDim2.new(0,280,1,0); LogoText.Font = Enum.Font.GothamBlack
LogoText.Text = "ANYA BLOX TRÁI CÂY"; LogoText.TextColor3 = Theme.TextWhite
LogoText.TextSize = 18; LogoText.TextXAlignment = Enum.TextXAlignment.Left; LogoText.Parent = Header
local GLG = Instance.new("UIGradient"); GLG.Color = Theme.Gradient; GLG.Parent = LogoText
local PremLabel = Instance.new("TextLabel")
PremLabel.BackgroundTransparency = 1; PremLabel.Position = UDim2.new(1,-110,0,0)
PremLabel.Size = UDim2.new(0,60,1,0); PremLabel.Font = Enum.Font.GothamBold
PremLabel.Text = "PREMIUM"; PremLabel.TextColor3 = Theme.Stroke; PremLabel.TextSize = 14; PremLabel.Parent = Header
local CloseBtn = Instance.new("TextButton")
CloseBtn.BackgroundColor3 = Theme.CardBG; CloseBtn.BorderSizePixel = 0
CloseBtn.Position = UDim2.new(1,-40,0,7.5); CloseBtn.Size = UDim2.new(0,30,0,30)
CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.Text = "X"; CloseBtn.TextColor3 = Theme.Error
CloseBtn.TextSize = 16; CloseBtn.AutoButtonColor = false; CloseBtn.Parent = Header
local CBC = Instance.new("UICorner"); CBC.CornerRadius = UDim.new(0,6); CBC.Parent = CloseBtn
local CBS = Instance.new("UIStroke"); CBS.Color = Theme.Error; CBS.Thickness = 1; CBS.Transparency = 0.5; CBS.Parent = CloseBtn

local TabContainer = Instance.new("Frame")
TabContainer.BackgroundTransparency = 1; TabContainer.Position = UDim2.new(0,15,0,50)
TabContainer.Size = UDim2.new(1,-30,0,35); TabContainer.Parent = MainFrame
local TL = Instance.new("UIListLayout"); TL.FillDirection = Enum.FillDirection.Horizontal
TL.HorizontalAlignment = Enum.HorizontalAlignment.Left
TL.SortOrder = Enum.SortOrder.LayoutOrder; TL.Padding = UDim.new(0,8); TL.Parent = TabContainer

local function MakeTab(text, active)
    local T = Instance.new("TextButton"); T.Parent = TabContainer
    T.BackgroundColor3 = active and Theme.Stroke or Theme.CardBG
    T.Size = UDim2.new(0,120,1,0); T.Font = Enum.Font.GothamBold; T.Text = text
    T.TextColor3 = active and Theme.Background or Theme.TextGray; T.TextSize = 13; T.AutoButtonColor = false
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,6); c.Parent = T
    if not active then local s = Instance.new("UIStroke"); s.Color = Theme.Stroke; s.Thickness = 1; s.Transparency = 0.5; s.Parent = T end
    return T
end
local Tab1 = MakeTab("📜 SCRIPTS",true); local Tab2 = MakeTab("⚙️ SETTINGS",false); local Tab3 = MakeTab("ℹ️ INFO",false)

local Tab1Content = Instance.new("Frame")
Tab1Content.BackgroundTransparency = 1; Tab1Content.Position = UDim2.new(0,15,0,95)
Tab1Content.Size = UDim2.new(1,-30,1,-105); Tab1Content.Visible = true; Tab1Content.Parent = MainFrame
local StatusLabel = Instance.new("TextLabel")
StatusLabel.BackgroundTransparency = 1; StatusLabel.Size = UDim2.new(1,0,0,20)
StatusLabel.Font = Enum.Font.Gotham; StatusLabel.Text = "⚡ Status: Ready"
StatusLabel.TextColor3 = Theme.Success; StatusLabel.TextSize = 12
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left; StatusLabel.Parent = Tab1Content

local BananaBtn = Instance.new("TextButton")
BananaBtn.BackgroundColor3 = Theme.CardBG; BananaBtn.BorderSizePixel = 0
BananaBtn.Position = UDim2.new(0,0,0,25); BananaBtn.Size = UDim2.new(1,0,0,40)
BananaBtn.AutoButtonColor = false; BananaBtn.Font = Enum.Font.GothamBold
BananaBtn.Text = "🍌 BANANA PREMIUM + KEY"; BananaBtn.TextSize = 14
BananaBtn.TextColor3 = Theme.TextGold; BananaBtn.Parent = Tab1Content
local BBC = Instance.new("UICorner"); BBC.CornerRadius = UDim.new(0,8); BBC.Parent = BananaBtn
local BBS = Instance.new("UIStroke"); BBS.Color = Theme.Stroke; BBS.Transparency = 0.3; BBS.Parent = BananaBtn
local ArrowLabel = Instance.new("TextLabel"); ArrowLabel.BackgroundTransparency = 1
ArrowLabel.Position = UDim2.new(1,-30,0,0); ArrowLabel.Size = UDim2.new(0,25,1,0)
ArrowLabel.Font = Enum.Font.GothamBold; ArrowLabel.Text = "▼"
ArrowLabel.TextColor3 = Theme.TextGold; ArrowLabel.TextSize = 14; ArrowLabel.Parent = BananaBtn

local BananaPanel = Instance.new("ImageLabel")
BananaPanel.BackgroundTransparency = 1; BananaPanel.BorderSizePixel = 0
BananaPanel.Position = UDim2.new(0,0,0,70); BananaPanel.Size = UDim2.new(1,0,0,0)
BananaPanel.Visible = false; BananaPanel.ClipsDescendants = true
BananaPanel.Image = "rbxthumb://type=Asset&id=122099734810784&w=420&h=420"
BananaPanel.ScaleType = Enum.ScaleType.Stretch; BananaPanel.Parent = Tab1Content
local BPC = Instance.new("UICorner"); BPC.CornerRadius = UDim.new(0,8); BPC.Parent = BananaPanel
local BPS2 = Instance.new("UIStroke"); BPS2.Color = Theme.Stroke; BPS2.Transparency = 0.6; BPS2.Parent = BananaPanel

local function MakePanelBtn(text)
    local B = Instance.new("TextButton"); B.BackgroundColor3 = Theme.CardBG
    B.BackgroundTransparency = 0.3; B.BorderSizePixel = 0
    B.Size = UDim2.new(0.48,-6,0,36); B.Font = Enum.Font.GothamBold; B.Text = text
    B.TextSize = 13; B.TextColor3 = Theme.TextWhite; B.AutoButtonColor = false; B.Parent = BananaPanel
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,6); c.Parent = B
    local s = Instance.new("UIStroke"); s.Color = Theme.Stroke; s.Transparency = 0.5; s.Parent = B
    return B, s
end
local MainBananaBtn, MainBananaStroke = MakePanelBtn("Main Banana")
local KaitunBananaBtn, KaitunBananaStroke = MakePanelBtn("Kaitun Banana")
MainBananaBtn.Position = UDim2.new(0,8,0.5,-18); KaitunBananaBtn.Position = UDim2.new(0.52,0,0.5,-18)

local Tab2Content = Instance.new("Frame")
Tab2Content.BackgroundTransparency = 1; Tab2Content.Position = UDim2.new(0,15,0,95)
Tab2Content.Size = UDim2.new(1,-30,1,-105); Tab2Content.Visible = false; Tab2Content.Parent = MainFrame

local function MakeLbl(parent, pos, size, text, sz, bold, color)
    local L = Instance.new("TextLabel"); L.Parent = parent; L.BackgroundTransparency = 1
    L.Position = pos; L.Size = size; L.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    L.Text = text; L.TextColor3 = color or Theme.TextWhite; L.TextSize = sz
    L.TextXAlignment = Enum.TextXAlignment.Left; return L
end
MakeLbl(Tab2Content,UDim2.new(0,0,0,0),UDim2.new(1,0,0,25),"⚡ TỰ KHỞI CHẠY SCRIPT",14,true,Theme.TextGold)
local SD = MakeLbl(Tab2Content,UDim2.new(0,0,0,28),UDim2.new(1,0,0,30),
    "Khi bật, script sẽ tự động chạy sau 10 giây\nmỗi lần khởi động lại.",11,false,Theme.TextGray)
SD.TextWrapped = true

local function MakeToggle(yPos, icon, label)
    local F = Instance.new("Frame"); F.Parent = Tab2Content; F.BackgroundColor3 = Theme.CardBG
    F.Position = UDim2.new(0,0,0,yPos); F.Size = UDim2.new(1,0,0,50)
    local FC = Instance.new("UICorner"); FC.CornerRadius = UDim.new(0,8); FC.Parent = F
    local FS = Instance.new("UIStroke"); FS.Color = Theme.Stroke; FS.Transparency = 0.5; FS.Parent = F
    MakeLbl(F,UDim2.new(0,15,0,0),UDim2.new(0,200,1,0),icon.." "..label,13,true)
    local BG = Instance.new("Frame"); BG.Parent = F; BG.BackgroundColor3 = Color3.fromRGB(40,40,50)
    BG.Position = UDim2.new(1,-65,0.5,-12); BG.Size = UDim2.new(0,50,0,24)
    local BGC = Instance.new("UICorner"); BGC.CornerRadius = UDim.new(1,0); BGC.Parent = BG
    local Btn = Instance.new("TextButton"); Btn.Parent = BG; Btn.BackgroundColor3 = Theme.Error
    Btn.Position = UDim2.new(0,2,0.5,-10); Btn.Size = UDim2.new(0,20,0,20)
    Btn.Text = ""; Btn.AutoButtonColor = false
    local BC = Instance.new("UICorner"); BC.CornerRadius = UDim.new(1,0); BC.Parent = Btn
    return BG, Btn
end
local Toggle1BG, Toggle1Btn = MakeToggle(65,"🍌","Main Banana")
local Toggle2BG, Toggle2Btn = MakeToggle(125,"🤖","Kaitun Banana")

local function VisToggle1(on)
    TweenService:Create(Toggle1Btn,TweenInfo.new(0.2),{BackgroundColor3=on and Theme.Success or Theme.Error,Position=on and UDim2.new(1,-22,0.5,-10) or UDim2.new(0,2,0.5,-10)}):Play()
    TweenService:Create(Toggle1BG,TweenInfo.new(0.2),{BackgroundColor3=on and Color3.fromRGB(0,100,80) or Color3.fromRGB(40,40,50)}):Play()
end
local function VisToggle2(on)
    TweenService:Create(Toggle2Btn,TweenInfo.new(0.2),{BackgroundColor3=on and Theme.Success or Theme.Error,Position=on and UDim2.new(1,-22,0.5,-10) or UDim2.new(0,2,0.5,-10)}):Play()
    TweenService:Create(Toggle2BG,TweenInfo.new(0.2),{BackgroundColor3=on and Color3.fromRGB(0,100,80) or Color3.fromRGB(40,40,50)}):Play()
end

Toggle1Btn.MouseButton1Click:Connect(function()
    AutoLaunchSettings.MainBanana = not AutoLaunchSettings.MainBanana
    if AutoLaunchSettings.MainBanana then AutoLaunchSettings.KaitunBanana=false; VisToggle2(false)
        Notify("Auto Launch","Main Banana sẽ tự động chạy sau 10s!",3,"success")
    else Notify("Auto Launch","Đã tắt tự động chạy Main Banana",2,"info") end
    VisToggle1(AutoLaunchSettings.MainBanana); SaveAutoLaunch()
end)
Toggle2Btn.MouseButton1Click:Connect(function()
    AutoLaunchSettings.KaitunBanana = not AutoLaunchSettings.KaitunBanana
    if AutoLaunchSettings.KaitunBanana then AutoLaunchSettings.MainBanana=false; VisToggle1(false)
        Notify("Auto Launch","Kaitun sẽ tự động chạy sau 10s!",3,"success")
    else Notify("Auto Launch","Đã tắt tự động chạy Kaitun",2,"info") end
    VisToggle2(AutoLaunchSettings.KaitunBanana); SaveAutoLaunch()
end)

local Tab3Content = Instance.new("Frame")
Tab3Content.BackgroundTransparency = 1; Tab3Content.Position = UDim2.new(0,15,0,95)
Tab3Content.Size = UDim2.new(1,-30,1,-105); Tab3Content.Visible = false; Tab3Content.Parent = MainFrame
local InfoText = Instance.new("TextLabel"); InfoText.Parent = Tab3Content
InfoText.BackgroundTransparency = 1; InfoText.Size = UDim2.new(1,0,1,0)
InfoText.Font = Enum.Font.Gotham; InfoText.TextColor3 = Theme.TextWhite; InfoText.TextSize = 12
InfoText.TextXAlignment = Enum.TextXAlignment.Left; InfoText.TextYAlignment = Enum.TextYAlignment.Top
InfoText.TextWrapped = true
InfoText.Text = string.format([[
📌 ANYA BLOX TRÁI CÂY  v3.0 (1 Key = 3 IP)

👤 Người dùng: %s
💎 Trạng thái: Premium Active ✅
🔑 Key site: clientclone.ayabloxtraicay.site/key.php
⏳ Key hết hạn sau 24 giờ

🔄 Đã verify → lần sau TỰ KÍCH HOẠT không cần paste lại
❌ Hết hạn → tự xóa → yêu cầu nhập key mới
🚫 VPN / Proxy / Datacenter IP bị chặn
]], LocalPlayer.Name)

local curTab = 1
local function SwitchTab(n)
    if curTab==n then return end; curTab=n
    local tabs={{Tab1,Tab1Content},{Tab2,Tab2Content},{Tab3,Tab3Content}}
    for i,t in ipairs(tabs) do
        if i==n then TweenService:Create(t[1],TweenInfo.new(0.2),{BackgroundColor3=Theme.Stroke,TextColor3=Theme.Background}):Play(); t[2].Visible=true
        else TweenService:Create(t[1],TweenInfo.new(0.2),{BackgroundColor3=Theme.CardBG,TextColor3=Theme.TextGray}):Play(); t[2].Visible=false end
    end
end
Tab1.MouseButton1Click:Connect(function() SwitchTab(1) end)
Tab2.MouseButton1Click:Connect(function() SwitchTab(2) end)
Tab3.MouseButton1Click:Connect(function() SwitchTab(3) end)

local pOpen,pAnim = false,false
BananaBtn.MouseButton1Click:Connect(function()
    if pAnim then return end; pAnim=true; pOpen=not pOpen
    if pOpen then BananaPanel.Visible=true; ArrowLabel.Text="▲"
        TweenService:Create(BananaPanel,TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(1,0,0,90)}):Play()
    else ArrowLabel.Text="▼"
        local t=TweenService:Create(BananaPanel,TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Size=UDim2.new(1,0,0,0)})
        t:Play(); t.Completed:Wait(); BananaPanel.Visible=false
    end
    task.wait(0.3); pAnim=false
end)

local function Hover(btn,bg1,bg2,t1,t2,stroke)
    btn.MouseEnter:Connect(function() TweenService:Create(btn,TweenInfo.new(0.2),{BackgroundColor3=bg2,TextColor3=t2}):Play(); if stroke then TweenService:Create(stroke,TweenInfo.new(0.2),{Transparency=0,Color=Theme.TextGold}):Play() end end)
    btn.MouseLeave:Connect(function() TweenService:Create(btn,TweenInfo.new(0.2),{BackgroundColor3=bg1,TextColor3=t1}):Play(); if stroke then TweenService:Create(stroke,TweenInfo.new(0.2),{Transparency=0.5,Color=Theme.Stroke}):Play() end end)
end
Hover(MainBananaBtn,Color3.fromRGB(25,35,60),Theme.Stroke,Theme.TextWhite,Theme.Background,MainBananaStroke)
Hover(KaitunBananaBtn,Color3.fromRGB(25,35,60),Theme.Stroke,Theme.TextWhite,Theme.Background,KaitunBananaStroke)
Hover(CloseBtn,Theme.CardBG,Theme.Error,Theme.Error,Theme.TextWhite,CBS)

-- ============================================================
-- 15. SCRIPT LAUNCH
-- ============================================================
local function LaunchMainBanana(savedKey)
    if ScreenGui then ScreenGui:Destroy() end
    task.spawn(function()
        repeat wait() until game:IsLoaded() and game.Players.LocalPlayer
        local k = FetchBananaKey(savedKey)
        if k=="" then warn("[Anya] Không lấy được script key!"); return end
        getgenv().Key = k
        loadstring(game:HttpGet("https://raw.githubusercontent.com/obiiyeuem/vthangsitink/main/BananaHub.lua"))()
    end)
end

local function LaunchKaitunBanana(savedKey)
    if ScreenGui then ScreenGui:Destroy() end
    task.spawn(function()
        repeat wait() until game:IsLoaded() and game.Players.LocalPlayer
        local k = FetchBananaKey(savedKey)
        if k=="" then warn("[Anya] Không lấy được script key!"); return end
        local wh = FetchWebhook(savedKey)
        if wh=="" then warn("[Anya] Không lấy được webhook!"); return end
        getgenv().Key = k
        getgenv().SettingFarm = {
            ["Hide UI"]=false,["White Screen"]=false,
            ["Lock Fps"]={["Enabled"]=true,["FPS"]=15},
            ["Get Items"]={["Saber"]=true,["Godhuman"]=true,["Skull Guitar"]=true,["Mirror Fractal"]=true,["Cursed Dual Katana"]=true,["Upgrade Race V2-V3"]=true,["Auto Pull Lever"]=true,["Shark Anchor"]=true},
            ["Get Rare Items"]={["Rengoku"]=false,["Dragon Trident"]=false,["Pole (1st Form)"]=false,["Gravity Blade"]=false},
            ["Farm Fragments"]={["Enabled"]=false,["Fragment"]=50000},
            ["Auto Chat"]={["Enabled"]=false,["Text"]=""},
            ["Auto Summon Rip Indra"]=true,
            ["Select Hop"]={["Hop Server If Have Player Near"]=false,["Hop Find Rip Indra Get Valkyrie Helm or Get Tushita"]=true,["Hop Find Dough King Get Mirror Fractal"]=true,["Hop Find Raids Castle [CDK]"]=true,["Hop Find Cake Queen [CDK]"]=true,["Hop Find Soul Reaper [CDK]"]=true,["Hop Find Darkbeard [SG]"]=true,["Hop Find Mirage [ Pull Lever ]"]=true},
            ["Farm Mastery"]={["Melee"]=false,["Sword"]=true},
            ["Buy Haki"]={["Enhancement"]=true,["Skyjump"]=true,["Flash Step"]=true,["Observation"]=true},
            ["Sniper Fruit Shop"]={["Enabled"]=true,["Fruit"]={"Leopard-Leopard","Kitsune-Kitsune","Dragon-Dragon","Yeti-Yeti","Gas-Gas"}},
            ["Lock Fruit"]={},
            ["Webhook"]={["Enabled"]=true,["WebhookUrl"]=wh},
            ["Reset Teleport"]={["Enabled"]=false,["Delay Reset"]=3,["Item Dont Reset"]={["Fruit"]={["Enabled"]=true,["All Fruit"]=true,["Select Fruit"]={["Enabled"]=false,["Fruit"]={}}}}},
        }
        loadstring(game:HttpGet("https://raw.githubusercontent.com/obiiyeuem/vthangsitink/main/BananaCat-kaitunBF.lua"))()
    end)
end

local opened,toggling = false,false
local function OpenUI()
    MainFrame.Visible=true; MainFrame.BackgroundTransparency=1; MainFrame.Size=UDim2.new(0,0,0,0)
    TweenService:Create(MainFrame,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.new(0,420,0,320)}):Play()
    TweenService:Create(MainFrame,TweenInfo.new(0.3),{BackgroundTransparency=0}):Play()
end
local function CloseUI()
    TweenService:Create(MainFrame,TweenInfo.new(0.2),{BackgroundTransparency=1}):Play()
    local t=TweenService:Create(MainFrame,TweenInfo.new(0.3,Enum.EasingStyle.Back,Enum.EasingDirection.In),{Size=UDim2.new(0,0,0,0)})
    t:Play(); t.Completed:Wait(); MainFrame.Visible=false
end
ToggleBtn.MouseButton1Click:Connect(function()
    if toggling then return end; toggling=true; opened=not opened
    if opened then OpenUI(); Notify("Anya UI","UI đã được mở!",2,"success")
    else CloseUI(); Notify("Anya UI","UI đã được đóng!",2,"info") end
    task.wait(0.4); toggling=false
end)
CloseBtn.MouseButton1Click:Connect(function()
    if toggling then return end; toggling=true; opened=false; CloseUI()
    Notify("Anya UI","UI đã đóng! Nhấn logo để mở lại.",2,"info"); task.wait(0.4); toggling=false
end)

-- Key đã verify, lưu tạm để truyền vào LaunchMainBanana/LaunchKaitunBanana
local _verifiedKey = ""

local busy = false
MainBananaBtn.MouseButton1Click:Connect(function()
    if busy then Notify("Anya","Vui lòng đợi...",2,"error"); return end
    if _verifiedKey == "" then Notify("Anya","❌ Chưa verify key!",2,"error"); return end
    busy=true
    StatusLabel.Text="⏳ Status: Launching Main Banana..."; StatusLabel.TextColor3=Theme.TextGold
    Notify("Anya","Đang khởi động Main Banana...",2,"info"); task.wait(0.5)
    Notify("Anya","Đóng UI & load script...",2,"success"); task.wait(1); LaunchMainBanana(_verifiedKey)
end)
KaitunBananaBtn.MouseButton1Click:Connect(function()
    if busy then Notify("Anya","Vui lòng đợi...",2,"error"); return end
    if _verifiedKey == "" then Notify("Anya","❌ Chưa verify key!",2,"error"); return end
    busy=true
    StatusLabel.Text="⏳ Status: Launching Kaitun..."; StatusLabel.TextColor3=Theme.TextGold
    Notify("Anya","Đang khởi động Kaitun Banana...",2,"info"); task.wait(0.5)
    Notify("Anya","Đóng UI & load kaitun...",2,"success"); task.wait(1); LaunchKaitunBanana(_verifiedKey)
end)

local function CheckAutoLaunch()
    if LoadAutoLaunch() then
        VisToggle1(AutoLaunchSettings.MainBanana); VisToggle2(AutoLaunchSettings.KaitunBanana)
        if AutoLaunchSettings.MainBanana or AutoLaunchSettings.KaitunBanana then
            Notify("Auto Launch","Tự động khởi chạy sau 10 giây...",10,"info")
            for i=10,1,-1 do print("⏳ Auto Launch trong "..i.."s"); task.wait(1) end
            if AutoLaunchSettings.MainBanana then
                Notify("Auto Launch","Đang khởi chạy Main...",2,"success"); task.wait(1); LaunchMainBanana(_verifiedKey)
            else Notify("Auto Launch","Đang khởi chạy Kaitun...",2,"success"); task.wait(1); LaunchKaitunBanana(_verifiedKey) end
        end
    else VisToggle1(false); VisToggle2(false) end
end

-- ============================================================
-- 16. KEY UI
-- ============================================================
local KeyOverlay = Instance.new("Frame")
KeyOverlay.BackgroundColor3 = Color3.fromRGB(0,0,0); KeyOverlay.BackgroundTransparency = 0.3
KeyOverlay.Size = UDim2.new(1,0,1,0); KeyOverlay.ZIndex = 600; KeyOverlay.Parent = ScreenGui

local BorderFrame = Instance.new("Frame")
BorderFrame.BackgroundTransparency = 1; BorderFrame.AnchorPoint = Vector2.new(0.5,0.5)
BorderFrame.Position = UDim2.new(0.5,0,0.5,0); BorderFrame.Size = UDim2.new(0,458,0,308)
BorderFrame.ZIndex = 601; BorderFrame.Parent = KeyOverlay
local BFC = Instance.new("UICorner"); BFC.CornerRadius = UDim.new(0,17); BFC.Parent = BorderFrame
local BFStroke = Instance.new("UIStroke"); BFStroke.Color = Theme.Stroke; BFStroke.Thickness = 3; BFStroke.Parent = BorderFrame
local BFGradient = Instance.new("UIGradient"); BFGradient.Color = Theme.Gradient; BFGradient.Rotation = 0; BFGradient.Parent = BFStroke
task.spawn(function()
    local r = 0
    while KeyOverlay and KeyOverlay.Parent do r=(r+2)%360; BFGradient.Rotation=r; task.wait(0.03) end
end)

local KeyFrame = Instance.new("Frame")
KeyFrame.BackgroundColor3 = Color3.fromRGB(20,28,45); KeyFrame.BackgroundTransparency = 0.15
KeyFrame.AnchorPoint = Vector2.new(0.5,0.5); KeyFrame.Position = UDim2.new(0.5,0,0.5,0)
KeyFrame.Size = UDim2.new(0,450,0,300); KeyFrame.ZIndex = 602; KeyFrame.Parent = KeyOverlay
local KFC = Instance.new("UICorner"); KFC.CornerRadius = UDim.new(0,15); KFC.Parent = KeyFrame
local KFS = Instance.new("UIStroke"); KFS.Color = Color3.fromRGB(0,255,255); KFS.Thickness = 2; KFS.Transparency = 0.3; KFS.Parent = KeyFrame

local HeaderBar = Instance.new("Frame")
HeaderBar.BackgroundTransparency = 1; HeaderBar.Position = UDim2.new(0,0,0,0)
HeaderBar.Size = UDim2.new(1,0,0,40); HeaderBar.ZIndex = 603; HeaderBar.Parent = KeyFrame

local CloseKeyBtn = Instance.new("TextButton")
CloseKeyBtn.BackgroundColor3 = Color3.fromRGB(255,80,80); CloseKeyBtn.BackgroundTransparency = 0.2
CloseKeyBtn.Position = UDim2.new(1,-35,0,5); CloseKeyBtn.Size = UDim2.new(0,30,0,30)
CloseKeyBtn.Font = Enum.Font.GothamBold; CloseKeyBtn.Text = "✕"; CloseKeyBtn.TextColor3 = Color3.fromRGB(255,255,255)
CloseKeyBtn.TextSize = 18; CloseKeyBtn.AutoButtonColor = false; CloseKeyBtn.ZIndex = 604; CloseKeyBtn.Parent = HeaderBar
local CKBC = Instance.new("UICorner"); CKBC.CornerRadius = UDim.new(0,8); CKBC.Parent = CloseKeyBtn

local MinimizeKeyBtn = Instance.new("TextButton")
MinimizeKeyBtn.BackgroundColor3 = Color3.fromRGB(255,201,77); MinimizeKeyBtn.BackgroundTransparency = 0.2
MinimizeKeyBtn.Position = UDim2.new(1,-70,0,5); MinimizeKeyBtn.Size = UDim2.new(0,30,0,30)
MinimizeKeyBtn.Font = Enum.Font.GothamBold; MinimizeKeyBtn.Text = "−"; MinimizeKeyBtn.TextColor3 = Color3.fromRGB(0,0,0)
MinimizeKeyBtn.TextSize = 20; MinimizeKeyBtn.AutoButtonColor = false; MinimizeKeyBtn.ZIndex = 604; MinimizeKeyBtn.Parent = HeaderBar
local MKBC = Instance.new("UICorner"); MKBC.CornerRadius = UDim.new(0,8); MKBC.Parent = MinimizeKeyBtn

local MinimizedBar = Instance.new("Frame")
MinimizedBar.BackgroundColor3 = Color3.fromRGB(20,28,45); MinimizedBar.BackgroundTransparency = 0.15
MinimizedBar.AnchorPoint = Vector2.new(0.5,0); MinimizedBar.Position = UDim2.new(0.5,0,0,-50)
MinimizedBar.Size = UDim2.new(0,350,0,45); MinimizedBar.ZIndex = 605; MinimizedBar.Visible = false; MinimizedBar.Parent = ScreenGui
local MBC2 = Instance.new("UICorner"); MBC2.CornerRadius = UDim.new(0,12); MBC2.Parent = MinimizedBar
local MBS2 = Instance.new("UIStroke"); MBS2.Color = Theme.Stroke; MBS2.Thickness = 2; MBS2.Transparency = 0.3; MBS2.Parent = MinimizedBar
local MinBarText = Instance.new("TextLabel")
MinBarText.BackgroundTransparency = 1; MinBarText.Position = UDim2.new(0,15,0,0)
MinBarText.Size = UDim2.new(1,-80,1,0); MinBarText.Font = Enum.Font.GothamBold
MinBarText.Text = "🔑 ANYA KEY SYSTEM"; MinBarText.TextColor3 = Theme.Stroke
MinBarText.TextSize = 13; MinBarText.TextXAlignment = Enum.TextXAlignment.Left; MinBarText.ZIndex = 606; MinBarText.Parent = MinimizedBar
local MinBarExpand = Instance.new("TextButton")
MinBarExpand.BackgroundColor3 = Theme.Stroke; MinBarExpand.BackgroundTransparency = 0.2
MinBarExpand.Position = UDim2.new(1,-40,0.5,-15); MinBarExpand.Size = UDim2.new(0,30,0,30)
MinBarExpand.Font = Enum.Font.GothamBold; MinBarExpand.Text = "▼"; MinBarExpand.TextColor3 = Color3.fromRGB(0,0,0)
MinBarExpand.TextSize = 14; MinBarExpand.AutoButtonColor = false; MinBarExpand.ZIndex = 606; MinBarExpand.Parent = MinimizedBar
local MBEC = Instance.new("UICorner"); MBEC.CornerRadius = UDim.new(0,8); MBEC.Parent = MinBarExpand

local isMinimized,isAnimating = false,false
local function MinimizeKeyUI()
    if isAnimating or isMinimized then return end
    isAnimating=true; isMinimized=true; MinimizeKeyBtn.Text="□"
    TweenService:Create(KeyOverlay,TweenInfo.new(0.3),{BackgroundTransparency=1}):Play()
    TweenService:Create(KeyFrame,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.In),{Size=UDim2.new(0,0,0,0),BackgroundTransparency=1}):Play()
    TweenService:Create(BorderFrame,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.In),{Size=UDim2.new(0,0,0,0)}):Play()
    TweenService:Create(KFS,TweenInfo.new(0.3),{Transparency=1}):Play()
    TweenService:Create(BFStroke,TweenInfo.new(0.3),{Transparency=1}):Play()
    task.wait(0.4); KeyFrame.Visible=false; BorderFrame.Visible=false
    MinimizedBar.Visible=true; MinimizedBar.Position=UDim2.new(0.5,0,0,-50)
    TweenService:Create(MinimizedBar,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.new(0.5,0,0,10)}):Play()
    task.wait(0.4); isAnimating=false
end
local function ExpandKeyUI()
    if isAnimating or not isMinimized then return end
    isAnimating=true; isMinimized=false; MinimizeKeyBtn.Text="−"
    TweenService:Create(MinimizedBar,TweenInfo.new(0.3,Enum.EasingStyle.Back,Enum.EasingDirection.In),{Position=UDim2.new(0.5,0,0,-50)}):Play()
    task.wait(0.3); MinimizedBar.Visible=false; KeyFrame.Visible=true; BorderFrame.Visible=true
    KeyFrame.Size=UDim2.new(0,0,0,0); KeyFrame.BackgroundTransparency=1; BorderFrame.Size=UDim2.new(0,0,0,0)
    KFS.Transparency=1; BFStroke.Transparency=1
    TweenService:Create(KeyOverlay,TweenInfo.new(0.3),{BackgroundTransparency=0.3}):Play()
    TweenService:Create(KeyFrame,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.new(0,450,0,300),BackgroundTransparency=0.15}):Play()
    TweenService:Create(BorderFrame,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.new(0,458,0,308)}):Play()
    TweenService:Create(KFS,TweenInfo.new(0.3),{Transparency=0.3}):Play()
    TweenService:Create(BFStroke,TweenInfo.new(0.3),{Transparency=0}):Play()
    task.wait(0.4); isAnimating=false
end

MinimizeKeyBtn.MouseButton1Click:Connect(MinimizeKeyUI)
MinBarExpand.MouseButton1Click:Connect(ExpandKeyUI)
MinimizedBar.InputBegan:Connect(function(i)
    if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then ExpandKeyUI() end
end)
CloseKeyBtn.MouseButton1Click:Connect(function()
    if isAnimating then return end
    TweenService:Create(KeyOverlay,TweenInfo.new(0.3),{BackgroundTransparency=1}):Play()
    TweenService:Create(KeyFrame,TweenInfo.new(0.3),{Size=UDim2.new(0,0,0,0),BackgroundTransparency=1}):Play()
    TweenService:Create(BorderFrame,TweenInfo.new(0.3),{Size=UDim2.new(0,0,0,0)}):Play()
    if MinimizedBar.Visible then TweenService:Create(MinimizedBar,TweenInfo.new(0.3),{Position=UDim2.new(0.5,0,0,-50)}):Play() end
    task.wait(0.3)
    if KeyOverlay and KeyOverlay.Parent then KeyOverlay:Destroy() end
    if MinimizedBar and MinimizedBar.Parent then MinimizedBar:Destroy() end
    Notify("Key System 🔑","UI đã đóng! Chưa verify key sẽ không dùng được.",5,"error")
end)

-- Avatar
local AvatarRing = Instance.new("Frame")
AvatarRing.BackgroundColor3=Color3.fromRGB(20,28,45); AvatarRing.AnchorPoint=Vector2.new(0.5,0)
AvatarRing.Position=UDim2.new(0.5,0,0,45); AvatarRing.Size=UDim2.new(0,80,0,80); AvatarRing.ZIndex=603; AvatarRing.Parent=KeyFrame
local ARC=Instance.new("UICorner"); ARC.CornerRadius=UDim.new(1,0); ARC.Parent=AvatarRing
local ARS=Instance.new("UIStroke"); ARS.Color=Theme.Stroke; ARS.Thickness=3; ARS.Parent=AvatarRing
local ARG=Instance.new("UIGradient"); ARG.Color=Theme.Gradient; ARG.Rotation=180; ARG.Parent=ARS
local AvatarImg=Instance.new("ImageLabel"); AvatarImg.BackgroundTransparency=1; AvatarImg.AnchorPoint=Vector2.new(0.5,0.5)
AvatarImg.Position=UDim2.new(0.5,0,0.5,0); AvatarImg.Size=UDim2.new(0,72,0,72)
AvatarImg.Image="rbxthumb://type=Asset&id=93807043600962&w=420&h=420"; AvatarImg.ZIndex=604; AvatarImg.Parent=AvatarRing
local AIC2=Instance.new("UICorner"); AIC2.CornerRadius=UDim.new(1,0); AIC2.Parent=AvatarImg

local KeyTitle=Instance.new("TextLabel"); KeyTitle.BackgroundTransparency=1; KeyTitle.AnchorPoint=Vector2.new(0.5,0)
KeyTitle.Position=UDim2.new(0.5,0,0,132); KeyTitle.Size=UDim2.new(1,-20,0,26)
KeyTitle.Font=Enum.Font.GothamBlack; KeyTitle.RichText=true
KeyTitle.Text='ANYA  <font color="rgb(0,255,255)">SECURITY</font>'
KeyTitle.TextColor3=Color3.fromRGB(255,255,255); KeyTitle.TextSize=20; KeyTitle.ZIndex=603; KeyTitle.Parent=KeyFrame

-- subtitle (sẽ thay đổi khi auto verify)
local KeySub=Instance.new("TextLabel"); KeySub.BackgroundTransparency=1; KeySub.AnchorPoint=Vector2.new(0.5,0)
KeySub.Position=UDim2.new(0.5,0,0,161); KeySub.Size=UDim2.new(1,-20,0,18)
KeySub.Font=Enum.Font.GothamBold; KeySub.Text="PREMIUM KEY SYSTEM  •  NO VPN"
KeySub.TextColor3=Theme.TextGold; KeySub.TextSize=11; KeySub.ZIndex=603; KeySub.Parent=KeyFrame

local InputBG=Instance.new("Frame"); InputBG.BackgroundColor3=Color3.fromRGB(10,14,24); InputBG.BackgroundTransparency=0.2
InputBG.Position=UDim2.new(0,20,0,185); InputBG.Size=UDim2.new(1,-40,0,42); InputBG.ZIndex=603; InputBG.Parent=KeyFrame
local IBC2=Instance.new("UICorner"); IBC2.CornerRadius=UDim.new(0,8); IBC2.Parent=InputBG
local InputStroke=Instance.new("UIStroke"); InputStroke.Color=Color3.fromRGB(45,59,85); InputStroke.Thickness=2; InputStroke.Parent=InputBG

local KeyInput=Instance.new("TextBox"); KeyInput.BackgroundTransparency=1; KeyInput.Position=UDim2.new(0,15,0,0)
KeyInput.Size=UDim2.new(1,-50,1,0); KeyInput.Font=Enum.Font.Gotham
KeyInput.PlaceholderText="Paste your Key here..."; KeyInput.PlaceholderColor3=Color3.fromRGB(80,80,80)
KeyInput.Text=""; KeyInput.TextColor3=Color3.fromRGB(255,255,255); KeyInput.TextSize=13
KeyInput.TextXAlignment=Enum.TextXAlignment.Left; KeyInput.ClearTextOnFocus=false; KeyInput.ZIndex=604; KeyInput.Parent=InputBG

local KeyIcon=Instance.new("TextLabel"); KeyIcon.BackgroundTransparency=1; KeyIcon.Position=UDim2.new(1,-40,0,0)
KeyIcon.Size=UDim2.new(0,35,1,0); KeyIcon.Font=Enum.Font.GothamBold
KeyIcon.Text="🔑"; KeyIcon.TextColor3=Theme.Stroke; KeyIcon.TextSize=16; KeyIcon.ZIndex=604; KeyIcon.Parent=InputBG

KeyInput.Focused:Connect(function()
    TweenService:Create(InputStroke,TweenInfo.new(0.3),{Color=Theme.Stroke,Transparency=0}):Play()
    TweenService:Create(InputBG,TweenInfo.new(0.3),{BackgroundColor3=Color3.fromRGB(15,22,38)}):Play()
end)
KeyInput.FocusLost:Connect(function()
    TweenService:Create(InputStroke,TweenInfo.new(0.3),{Color=Color3.fromRGB(45,59,85),Transparency=0}):Play()
    TweenService:Create(InputBG,TweenInfo.new(0.3),{BackgroundColor3=Color3.fromRGB(10,14,24)}):Play()
end)

local BtnRow=Instance.new("Frame"); BtnRow.BackgroundTransparency=1; BtnRow.Position=UDim2.new(0,20,0,238)
BtnRow.Size=UDim2.new(1,-40,0,38); BtnRow.ZIndex=603; BtnRow.Parent=KeyFrame

local function MakeKeyBtn(pos,size,text,bg,textColor)
    local B=Instance.new("TextButton"); B.Parent=BtnRow; B.BackgroundColor3=bg; B.Position=pos; B.Size=size
    B.Font=Enum.Font.GothamBold; B.Text=text; B.TextColor3=textColor; B.TextSize=12; B.AutoButtonColor=false; B.ZIndex=604
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,6); c.Parent=B; return B
end
local GetKeyBtn=MakeKeyBtn(UDim2.new(0,0,0,0),UDim2.new(0.38,-4,1,0),"🔗 GET KEY",Color3.fromRGB(255,215,80),Color3.fromRGB(15,20,35))
local GKG=Instance.new("UIGradient"); GKG.Color=ColorSequence.new{ColorSequenceKeypoint.new(0,Color3.fromRGB(255,215,80)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,160,0))}; GKG.Rotation=90; GKG.Parent=GetKeyBtn
local VerifyBtn=MakeKeyBtn(UDim2.new(0.38,4,0,0),UDim2.new(0.38,-4,1,0),"✅ VERIFY",Color3.fromRGB(25,35,60),Theme.Stroke)
local VBS=Instance.new("UIStroke"); VBS.Color=Theme.Stroke; VBS.Thickness=2; VBS.Parent=VerifyBtn
local DiscordBtn=MakeKeyBtn(UDim2.new(0.76,4,0,0),UDim2.new(0.24,-4,1,0),"💬",Color3.fromRGB(88,101,242),Color3.fromRGB(255,255,255))
DiscordBtn.TextSize=18

local KeyFooter=Instance.new("TextLabel"); KeyFooter.BackgroundTransparency=1; KeyFooter.AnchorPoint=Vector2.new(0.5,1)
KeyFooter.Position=UDim2.new(0.5,0,1,-8); KeyFooter.Size=UDim2.new(1,-20,0,18)
KeyFooter.Font=Enum.Font.Gotham; KeyFooter.Text="Powered by Anya Hub Team © 2025  •  No VPN/Proxy"
KeyFooter.TextColor3=Theme.TextGray; KeyFooter.TextSize=10; KeyFooter.ZIndex=603; KeyFooter.Parent=KeyFrame

-- Hover
CloseKeyBtn.MouseEnter:Connect(function() TweenService:Create(CloseKeyBtn,TweenInfo.new(0.2),{BackgroundTransparency=0,BackgroundColor3=Color3.fromRGB(255,50,50)}):Play() end)
CloseKeyBtn.MouseLeave:Connect(function() TweenService:Create(CloseKeyBtn,TweenInfo.new(0.2),{BackgroundTransparency=0.2,BackgroundColor3=Color3.fromRGB(255,80,80)}):Play() end)
MinimizeKeyBtn.MouseEnter:Connect(function() TweenService:Create(MinimizeKeyBtn,TweenInfo.new(0.2),{BackgroundTransparency=0,BackgroundColor3=Color3.fromRGB(255,220,100)}):Play() end)
MinimizeKeyBtn.MouseLeave:Connect(function() TweenService:Create(MinimizeKeyBtn,TweenInfo.new(0.2),{BackgroundTransparency=0.2,BackgroundColor3=Color3.fromRGB(255,201,77)}):Play() end)
MinBarExpand.MouseEnter:Connect(function() TweenService:Create(MinBarExpand,TweenInfo.new(0.2),{BackgroundTransparency=0}):Play() end)
MinBarExpand.MouseLeave:Connect(function() TweenService:Create(MinBarExpand,TweenInfo.new(0.2),{BackgroundTransparency=0.2}):Play() end)
GetKeyBtn.MouseEnter:Connect(function() TweenService:Create(GetKeyBtn,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(255,235,100)}):Play() end)
GetKeyBtn.MouseLeave:Connect(function() TweenService:Create(GetKeyBtn,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(255,215,80)}):Play() end)
VerifyBtn.MouseEnter:Connect(function() TweenService:Create(VerifyBtn,TweenInfo.new(0.2),{BackgroundColor3=Theme.Stroke,TextColor3=Color3.fromRGB(0,0,0)}):Play() end)
VerifyBtn.MouseLeave:Connect(function() TweenService:Create(VerifyBtn,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(25,35,60),TextColor3=Theme.Stroke}):Play() end)
DiscordBtn.MouseEnter:Connect(function() TweenService:Create(DiscordBtn,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(71,82,196)}):Play() end)
DiscordBtn.MouseLeave:Connect(function() TweenService:Create(DiscordBtn,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(88,101,242)}):Play() end)

local function Shake()
    local orig=KeyFrame.Position
    for _,ox in ipairs({12,-12,9,-9,6,-6,3,-3,0}) do
        TweenService:Create(KeyFrame,TweenInfo.new(0.04,Enum.EasingStyle.Linear),{Position=UDim2.new(0.5,ox,0.5,0)}):Play()
        task.wait(0.04)
    end; KeyFrame.Position=orig
end

GetKeyBtn.MouseButton1Click:Connect(function()
    pcall(function() setclipboard(GET_KEY_URL) end)
    Notify("Get Key 🔑","Link đã copy!\n⚠️ Nhớ tắt VPN trước khi tạo key!",5,"info")
end)
DiscordBtn.MouseButton1Click:Connect(function()
    pcall(function() setclipboard(DISCORD_URL) end)
    Notify("Discord 💬","Link Discord đã copy!",3,"info")
end)

-- ============================================================
-- 17. HÀM KÍCH HOẠT SAU KHI VERIFY THÀNH CÔNG
-- ============================================================
local function ActivateAfterVerify()
    TweenService:Create(KeyFrame,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.In),{Size=UDim2.new(0,0,0,0)}):Play()
    TweenService:Create(BorderFrame,TweenInfo.new(0.3),{Size=UDim2.new(0,0,0,0)}):Play()
    task.wait(0.45)
    if KeyOverlay and KeyOverlay.Parent then KeyOverlay:Destroy() end
    if MinimizedBar and MinimizedBar.Parent then MinimizedBar:Destroy() end
    RunLoadingSequence()
    task.wait(4); ToggleBtn.Visible=true; CheckAutoLaunch()
end

-- ============================================================
-- 18. VERIFY LOGIC (dùng chung cho manual và auto)
-- ============================================================
local verifying = false

local function DoVerify(keyToCheck, isAuto)
    -- Validate format
    if not keyToCheck or not keyToCheck:match("^KEY_PRE[A-Z0-9]+$")
    or #keyToCheck < 17 or #keyToCheck > 23 then
        if isAuto then
            -- File lưu key bị hỏng/rỗng → xóa đi
            DeleteSavedKey()
        else
            TweenService:Create(InputStroke,TweenInfo.new(0.15),{Color=Theme.Error}):Play()
            TweenService:Create(VerifyBtn,TweenInfo.new(0.15),{BackgroundColor3=Theme.Error,TextColor3=Color3.fromRGB(255,255,255)}):Play()
            VerifyBtn.Text="❌ SAI FORMAT!"; Shake()
            Notify("Key System 🔑","❌ Key sai format!\nLấy key tại: "..GET_KEY_URL,4,"error")
            task.wait(1.8)
            TweenService:Create(InputStroke,TweenInfo.new(0.3),{Color=Color3.fromRGB(45,59,85)}):Play()
            TweenService:Create(VerifyBtn,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(25,35,60),TextColor3=Theme.Stroke}):Play()
            VBS.Color=Theme.Stroke; VerifyBtn.Text="✅ VERIFY"
        end
        verifying=false; return
    end

    if not isAuto then
        VerifyBtn.Text="⏳ ĐANG KIỂM TRA..."
        TweenService:Create(VerifyBtn,TweenInfo.new(0.2),{BackgroundColor3=Theme.CardBG,TextColor3=Theme.TextGold}):Play()
        Notify("Key System 🔑","Đang kiểm tra key với server...",2,"info")
    end

    task.spawn(function()
        local ok,response = pcall(function()
            return game:HttpGet(VERIFY_URL.."?key="..keyToCheck)
        end)
        local result = ok and string.lower(string.gsub(response or "", "%s+", "")) or "error"

        -- ✅ VALID → lưu key + kích hoạt
        if result=="valid" then
            SaveKey(keyToCheck)
            _verifiedKey = keyToCheck -- lưu vào bộ nhớ để truyền cho Launch functions
            if not isAuto then
                TweenService:Create(VBS,TweenInfo.new(0.2),{Color=Theme.Success}):Play()
                TweenService:Create(VerifyBtn,TweenInfo.new(0.2),{BackgroundColor3=Theme.Success,TextColor3=Color3.fromRGB(0,0,0)}):Play()
                VerifyBtn.Text="✅ THÀNH CÔNG!"
                Notify("Key System 🔑","✅ Key hợp lệ! Đã lưu – lần sau tự kích hoạt.",4,"success")
                task.wait(1.2)
            else
                Notify("Key System 🔑","🔑 Tự kích hoạt thành công!",3,"success")
                task.wait(0.5)
            end
            ActivateAfterVerify()

        -- ⏳ EXPIRED → xóa key lưu → bắt nhập lại
        elseif result=="expired" then
            DeleteSavedKey()
            if not isAuto then
                TweenService:Create(VerifyBtn,TweenInfo.new(0.15),{BackgroundColor3=Theme.TextGold,TextColor3=Color3.fromRGB(0,0,0)}):Play()
                VerifyBtn.Text="⏳ KEY HẾT HẠN!"; Shake()
                Notify("Key System 🔑","⏳ Key hết hạn 24h!\nTạo key mới tại: "..GET_KEY_URL,5,"error")
                task.wait(2)
                TweenService:Create(VerifyBtn,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(25,35,60),TextColor3=Theme.Stroke}):Play()
                VerifyBtn.Text="✅ VERIFY"
            else
                -- Auto verify thấy hết hạn → reset subtitle, thông báo nhập key mới
                KeySub.Text="⏳ Key hết hạn! Vui lòng nhập key mới."
                KeySub.TextColor3=Theme.Error
                Notify("Key System 🔑","⏳ Key đã hết hạn 24h!\nVào web lấy key mới rồi nhập vào.",6,"error")
            end
            verifying=false

        -- 🚫 IP LIMIT → xóa key lưu → bắt nhập lại
        elseif result=="ip_limit_reached" then
            DeleteSavedKey()
            if not isAuto then
                TweenService:Create(VerifyBtn,TweenInfo.new(0.15),{BackgroundColor3=Color3.fromRGB(180,80,0),TextColor3=Color3.fromRGB(255,255,255)}):Play()
                VerifyBtn.Text="🚫 ĐÃ ĐỦ 3 IP!"; Shake()
                Notify("Key System 🔑","🚫 Key đã dùng 3 IP!\nTạo key mới tại:\n"..GET_KEY_URL,6,"error")
                task.wait(2)
                TweenService:Create(VerifyBtn,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(25,35,60),TextColor3=Theme.Stroke}):Play()
                TweenService:Create(VBS,TweenInfo.new(0.2),{Color=Theme.Stroke}):Play()
                VerifyBtn.Text="✅ VERIFY"
            else
                KeySub.Text="🚫 Key đã đủ 3 IP! Nhập key mới."
                KeySub.TextColor3=Theme.Error
                Notify("Key System 🔑","🚫 Key đã dùng 3 IP!\nVào web lấy key mới.",6,"error")
            end
            verifying=false

        -- 🚫 VPN → KHÔNG xóa key lưu (lỗi do VPN, không phải key)
        elseif result=="vpn_detected" then
            if not isAuto then
                TweenService:Create(InputStroke,TweenInfo.new(0.15),{Color=Theme.VPN}):Play()
                TweenService:Create(VerifyBtn,TweenInfo.new(0.15),{BackgroundColor3=Theme.VPN,TextColor3=Color3.fromRGB(255,255,255)}):Play()
                VerifyBtn.Text="🚫 VPN BỊ CHẶN!"; Shake()
                Notify("Key System 🔑","🚫 Phát hiện VPN/Proxy!\nTắt VPN rồi thử lại.",6,"vpn")
                task.wait(2.5)
                TweenService:Create(InputStroke,TweenInfo.new(0.3),{Color=Color3.fromRGB(45,59,85)}):Play()
                TweenService:Create(VerifyBtn,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(25,35,60),TextColor3=Theme.Stroke}):Play()
                TweenService:Create(VBS,TweenInfo.new(0.2),{Color=Theme.Stroke}):Play()
                VerifyBtn.Text="✅ VERIFY"
            else
                Notify("Key System 🔑","🚫 VPN bị chặn! Tắt VPN rồi chạy lại.",5,"vpn")
            end
            verifying=false

        -- 🌐 LỖI MẠNG → KHÔNG xóa key lưu (có thể tạm thời)
        elseif result=="error" then
            if not isAuto then
                TweenService:Create(VerifyBtn,TweenInfo.new(0.15),{BackgroundColor3=Color3.fromRGB(100,60,0),TextColor3=Color3.fromRGB(255,200,50)}):Play()
                VerifyBtn.Text="🌐 LỖI KẾT NỐI!"
                Notify("Key System","❌ Không kết nối được server!\nKiểm tra lại mạng.",4,"error")
                task.wait(2)
                TweenService:Create(VerifyBtn,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(25,35,60),TextColor3=Theme.Stroke}):Play()
                VerifyBtn.Text="✅ VERIFY"
            else
                Notify("Key System","⚠️ Lỗi kết nối!\nNhập key thủ công nếu vẫn lỗi.",4,"error")
            end
            verifying=false

        -- ❌ INVALID → xóa key lưu
        else
            DeleteSavedKey()
            if not isAuto then
                TweenService:Create(InputStroke,TweenInfo.new(0.15),{Color=Theme.Error}):Play()
                TweenService:Create(VerifyBtn,TweenInfo.new(0.15),{BackgroundColor3=Theme.Error,TextColor3=Color3.fromRGB(255,255,255)}):Play()
                VerifyBtn.Text="❌ SAI KEY!"; Shake()
                Notify("Key System 🔑","❌ Key không hợp lệ!\nNhấn GET KEY để lấy key mới.",4,"error")
                task.wait(1.8)
                TweenService:Create(InputStroke,TweenInfo.new(0.3),{Color=Color3.fromRGB(45,59,85)}):Play()
                TweenService:Create(VerifyBtn,TweenInfo.new(0.2),{BackgroundColor3=Color3.fromRGB(25,35,60),TextColor3=Theme.Stroke}):Play()
                TweenService:Create(VBS,TweenInfo.new(0.2),{Color=Theme.Stroke}):Play()
                VerifyBtn.Text="✅ VERIFY"
            else
                KeySub.Text="❌ Key không hợp lệ! Nhập key mới."
                KeySub.TextColor3=Theme.Error
                Notify("Key System 🔑","❌ Key không hợp lệ!\nVào web lấy key mới.",4,"error")
            end
            verifying=false
        end
    end)
end

-- Manual verify khi nhấn nút
VerifyBtn.MouseButton1Click:Connect(function()
    if verifying then return end; verifying=true
    local enteredKey = string.gsub(KeyInput.Text, "%s+", "")
    DoVerify(enteredKey, false)
end)

-- ============================================================
-- 19. KHỞI ĐỘNG – TỰ VERIFY KEY ĐÃ LƯU
-- ============================================================
task.spawn(function()
    local savedKey = LoadSavedKey()
    if savedKey then
        -- Tìm thấy key đã lưu → tự verify ngầm
        KeySub.Text = "🔄 Đang tự xác thực key đã lưu..."
        KeySub.TextColor3 = Theme.TextGold
        Notify("Key System 🔑","🔄 Tìm thấy key đã lưu!\nĐang tự xác thực...",3,"info")
        task.wait(0.8)
        DoVerify(savedKey, true)
    end
    -- Không có key đã lưu → hiển thị UI bình thường, user nhập tay
end)

print("✅ Anya Blox Trái Cây v3.0 - Auto Save Key - Loaded!")
print("🔑 Verify: "..VERIFY_URL)
print("💾 Saved key file: "..SAVED_KEY_FILE)
print("🚫 VPN detection: ENABLED")
