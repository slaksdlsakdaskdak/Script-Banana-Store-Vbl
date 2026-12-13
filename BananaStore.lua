-- ============================================================
-- SISTEMA DE KEY - BANANA STORE
-- ============================================================
local URL_VALIDACAO = "https://nllbwffkhlotqpxsfa.supabase.co/functions/v1/quick-processor"

local function getHWID()
    local ok, hwid = pcall(function()
        if type(gethwid) == "function" then return gethwid() end
        if type(get_hwid) == "function" then return get_hwid() end
        if type(syn) == "table" and type(syn.get_hwid) == "function" then return syn.get_hwid() end
        return game:GetService("RbxAnalyticsService"):GetClientId()
    end)
    return ok and hwid or "HWID_DESCONHECIDO"
end

local function validarKey(userKey)
    local req = request or http_request
    if type(req) ~= "function" then return false, "Sem HTTP." end
    local hwid = getHWID()
    local userId = game:GetService("Players").LocalPlayer.UserId
    local ok, res = pcall(function()
        return req({
            Url = URL_VALIDACAO, Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = game:GetService("HttpService"):JSONEncode({ key = userKey, hwid = hwid, user_id = userId })
        })
    end)
    if not ok or not res or not res.Body then return false, "Erro de conexão." end
    local decodeOk, data = pcall(function() return game:GetService("HttpService"):JSONDecode(res.Body) end)
    if not decodeOk then return false, "Resposta inválida." end
    if data.ok then
        pcall(function() if type(writefile) == "function" then writefile("locopani_key.dat", userKey) end end)
        return true
    else
        return false, data.error or "Chave inválida."
    end
end

local function abrirTelaDeKey()
    local sg = Instance.new("ScreenGui")
    sg.Name = "BananaKeyUI"
    sg.ResetOnSpawn = false
    sg.Parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")

    local bg = Instance.new("Frame", sg)
    bg.Size = UDim2.fromScale(1, 1)
    bg.BackgroundColor3 = Color3.fromRGB(9, 9, 10)
    bg.BackgroundTransparency = 0.2

    local box = Instance.new("Frame", bg)
    box.Size = UDim2.fromOffset(340, 220)
    box.Position = UDim2.fromScale(0.5, 0.5)
    box.AnchorPoint = Vector2.new(0.5, 0.5)
    box.BackgroundColor3 = Color3.fromRGB(13, 13, 14)
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 16)

    local title = Instance.new("TextLabel", box)
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Position = UDim2.fromOffset(0, 20)
    title.BackgroundTransparency = 1
    title.Text = "BANANA STORE - Acesso"
    title.TextColor3 = Color3.fromRGB(255, 205, 30)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 20

    local input = Instance.new("TextBox", box)
    input.Size = UDim2.new(1, -40, 0, 40)
    input.Position = UDim2.fromOffset(20, 80)
    input.BackgroundColor3 = Color3.fromRGB(22, 22, 23)
    input.TextColor3 = Color3.new(1, 1, 1)
    input.PlaceholderText = "Cole sua key aqui..."
    input.Font = Enum.Font.Gotham
    input.TextSize = 14
    Instance.new("UICorner", input).CornerRadius = UDim.new(0, 8)

    local status = Instance.new("TextLabel", box)
    status.Size = UDim2.new(1, -40, 0, 20)
    status.Position = UDim2.fromOffset(20, 125)
    status.BackgroundTransparency = 1
    status.Text = ""
    status.TextColor3 = Color3.fromRGB(255, 80, 80)
    status.Font = Enum.Font.Gotham
    status.TextSize = 12

    local btn = Instance.new("TextButton", box)
    btn.Size = UDim2.new(1, -40, 0, 40)
    btn.Position = UDim2.fromOffset(20, 155)
    btn.BackgroundColor3 = Color3.fromRGB(255, 205, 30)
    btn.Text = "Validar Key"
    btn.TextColor3 = Color3.fromRGB(20, 18, 6)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 15
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    btn.MouseButton1Click:Connect(function()
        local key = input.Text
        if key == "" then return end
        status.Text = "Verificando..."
        status.TextColor3 = Color3.fromRGB(255, 205, 30)
        
        task.spawn(function()
            local sucesso, msg = validarKey(key)
            if sucesso then
                status.Text = "Chave validada!"
                status.TextColor3 = Color3.fromRGB(0, 255, 100)
                task.wait(0.5)
                sg:Destroy()
                local env = (type(getgenv) == "function" and getgenv()) or _G
                if type(env.LOCOPANI_LOAD_ARGON) == "function" then env.LOCOPANI_LOAD_ARGON() end
            else
                status.Text = msg
                status.TextColor3 = Color3.fromRGB(255, 80, 80)
            end
        end)
    end)
end

-- ============================================================
-- SEU SCRIPT ORIGINAL (BANANA STORE) COMEÇA AQUI
-- ============================================================
do
local okG, genv = pcall(function() return getgenv() end)
if not okG or type(genv) ~= "table" then genv = _G end
local fenv
pcall(function() fenv = getfenv(0) end)
local function get(name)
local v
pcall(function() v = genv[name] end)
if v == nil then pcall(function() v = _G[name] end) end
if v == nil and fenv then pcall(function() v = fenv[name] end) end
return v
end
local function put(name, value)
pcall(function() genv[name] = value end)
pcall(function() _G[name] = value end)
if fenv then pcall(function() fenv[name] = value end) end
end
local function alias(name, ...)
if type(get(name)) == "function" then return end
for _, other in ipairs({ ... }) do
local f = get(other)
if type(f) == "function" then put(name, f) return end
end
end
local function nested(tbl, field)
local t = get(tbl)
if type(t) == "table" and type(t[field]) == "function" then return t[field] end
end
if type(get("request")) ~= "function" then
local f = get("http_request") or get("httprequest")
or nested("syn", "request") or nested("http", "request") or nested("fluxus", "request")
if f then put("request", f) end
end
if type(get("http_request")) ~= "function" and type(get("request")) == "function" then
put("http_request", get("request"))
end
alias("getnamecallmethod", "get_namecall_method")
alias("getthreadidentity", "get_thread_identity", "getidentity", "get_thread_context", "getthreadcontext")
alias("getconnections", "get_signal_cons")
alias("firesignal", "fire_signal")
alias("getcustomasset", "getsynasset")
alias("gethui", "get_hidden_gui")
alias("setclipboard", "toclipboard", "set_clipboard")
alias("isfile", "is_file")
alias("readfile", "read_file")
alias("writefile", "write_file")
alias("makefolder", "make_folder")
alias("isfolder", "is_folder")
alias("listfiles", "list_files")
alias("delfile", "delete_file")
alias("getrawmetatable", "get_raw_metatable")
if type(get("getrawmetatable")) ~= "function" then
local dbg = get("debug")
if type(dbg) == "table" and type(dbg.getmetatable) == "function" then
put("getrawmetatable", dbg.getmetatable)
end
end
if type(get("newcclosure")) ~= "function" then put("newcclosure", function(f) return f end) end
if type(get("cloneref")) ~= "function" then put("cloneref", function(x) return x end) end
do
local sro, mkw, mkr = get("setreadonly"), get("make_writeable"), get("make_readonly")
local hasRaw = type(get("getrawmetatable")) == "function"
if hasRaw and (type(sro) == "function" or type(mkw) == "function") then
put("setreadonly", function(t, ro)
if type(sro) == "function" then
if pcall(sro, t, ro) then return end
end
if ro then
if type(mkr) == "function" then pcall(mkr, t) end
else
if type(mkw) == "function" then pcall(mkw, t) end
end
end)
end
end
if type(get("firesignal")) ~= "function" and type(get("getconnections")) == "function" then
local gc = get("getconnections")
put("firesignal", function(signal, ...)
local args = table.pack(...)
local ok, conns = pcall(gc, signal)
if not ok or type(conns) ~= "table" then return end
for _, c in ipairs(conns) do
pcall(function()
if type(c.Fire) == "function" then
c:Fire(table.unpack(args, 1, args.n))
elseif type(c.Function) == "function" then
c.Function(table.unpack(args, 1, args.n))
end
end)
end
end)
end
end
local env = (type(getgenv) == "function" and getgenv()) or _G

env.LOCOPANI_LOAD_ARGON = function()
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local C = {
bg = Color3.fromRGB(9, 9, 10),
bgSoft = Color3.fromRGB(13, 13, 14),
bar = Color3.fromRGB(17, 17, 18),
row = Color3.fromRGB(22, 22, 23),
rowHi = Color3.fromRGB(29, 29, 31),
text = Color3.fromRGB(246, 246, 246),
dim = Color3.fromRGB(152, 152, 155),
faint = Color3.fromRGB(104, 104, 108),
accent = Color3.fromRGB(255, 205, 30),
accentSoft = Color3.fromRGB(58, 47, 12),
line = Color3.fromRGB(38, 38, 41),
white = Color3.fromRGB(255, 255, 255),
selected = Color3.fromRGB(48, 41, 15),
}
local FONT = Enum.Font.Gotham
local FONTB = Enum.Font.GothamBold
local FONTM = Enum.Font.GothamMedium
local TS = 12
local ROW = 42
local LEFT = Enum.TextXAlignment.Left
local RIGHT = Enum.TextXAlignment.Right
local CENTER = Enum.TextXAlignment.Center
local Lib = { Flags = {}, SharedPreferences = {} }
local notifyHost = nil
local notifyOrder = 0
local function smooth(obj, seconds, goal, style, direction)
    if not obj or not obj.Parent then return nil end
    local t = TweenService:Create(obj, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad,
        direction or Enum.EasingDirection.Out), goal)
    t:Play()
    return t
end
local function new(class, props, parent)
local o = Instance.new(class)
for k, v in pairs(props) do o[k] = v end
if parent then o.Parent = parent end
if o:IsA("GuiObject") and props.BackgroundColor3 and props.BackgroundTransparency ~= 1 then
    local rounding = Instance.new("UICorner")
    rounding.CornerRadius = UDim.new(0, 12)
    rounding.Parent = o
end
return o
end
local function corner(obj, radius)
local c = obj:FindFirstChildOfClass("UICorner")
if not c then c = Instance.new("UICorner"); c.Parent = obj end
c.CornerRadius = UDim.new(0, radius or 10)
return c
end
local function label(parent, text, props)
local p = {
BackgroundTransparency = 1, BorderSizePixel = 0, Text = tostring(text or ""),
Font = FONT, TextSize = TS, TextColor3 = C.text, TextXAlignment = LEFT,
}
for k, v in pairs(props or {}) do p[k] = v end
return new("TextLabel", p, parent)
end
local function fire(cb, ...)
if type(cb) == "function" then task.spawn(cb, ...) end
end
local function isPress(i)
return i.UserInputType == Enum.UserInputType.MouseButton1
or i.UserInputType == Enum.UserInputType.Touch
end
local function setFlag(cfg, o, kind)
if not cfg or not cfg.Flag then return end
Lib.Flags[cfg.Flag] = o
local id = tostring(cfg.Flag)
local lower = string.lower(id)
local allowed = lower == "locopani_skychanger" or lower == "locopani_custom_skybox" or lower == "locopani_custom_maps"
    or lower == "locopani_ender_dragon" or lower == "locopani_character_aura"
    or lower == "locopani_uiscale" or lower == "locopani_showcharacter"
    or lower == "locopani_dynamicisland" or lower == "locopani_uifont"
    or lower == "locopani_uifontgame" or lower == "locopani_scorecolor_enabled"
    or lower == "locopani_scorecolor_color" or lower == "graphicsquality"
    or lower == "scoreeffectvisuals"
    or lower:match("^locopani_weather_") or lower:match("^locopani_companion_")
    or lower:match("^locopani_reze_") or lower:match("^locopani_custom_map_")
    or lower:match("^locopani_dragon_") or lower:match("^locopani_aura_")
    or lower:match("^locopani_sounds_")
if allowed and lower ~= "locopani_reze_test_event"
    and (kind == "toggle" or kind == "slider" or kind == "dropdown" or kind == "color") then
    Lib.SharedPreferences[id] = {control = o, cfg = cfg, kind = kind}
end
end
local function outline(target, alpha, width)
    local stroke = target:FindFirstChildOfClass("UIStroke")
    if not stroke then stroke = Instance.new("UIStroke"); stroke.Parent = target end
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Color = C.white
    stroke.Transparency = alpha or .90
    stroke.Thickness = width or 1
    return stroke
end
local function border(target, color, transparency, thickness)
    local stroke = target:FindFirstChildOfClass("UIStroke")
    if not stroke then stroke = Instance.new("UIStroke"); stroke.Parent = target end
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.LineJoinMode = Enum.LineJoinMode.Round
    stroke.Color = color or C.line
    stroke.Transparency = transparency or 1
    stroke.Thickness = thickness or 1
    return stroke
end
local function pad(obj, l, r, t, b)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, l or 0)
    p.PaddingRight = UDim.new(0, r or 0)
    p.PaddingTop = UDim.new(0, t or 0)
    p.PaddingBottom = UDim.new(0, b or 0)
    p.Parent = obj
    return p
end
local function interactive(target, hit, iconScale)
    local stroke = iconScale and outline(target, .92, 1) or nil
    local highlight
    local hovering, active, pressed = false, false, false
    local serial = 0
    local function paint(seconds)
        if not target.Parent then return end
        if stroke then
            smooth(stroke, seconds or .15, {Transparency = pressed and .30 or (hovering and .78 or (active and .86 or .92)),
                Thickness = pressed and 2.5 or (hovering and 1.5 or 1)}, Enum.EasingStyle.Sine)
        else
            if not highlight and (hovering or pressed) then
                highlight = new("Frame", {Name="HoverFill", BackgroundColor3=C.accent, BackgroundTransparency=1,
                    BorderSizePixel=0, Size=UDim2.fromScale(1,1), Active=false, ZIndex=hit.ZIndex+1},hit)
                corner(highlight, 10)
            end
            if highlight then
                smooth(highlight,seconds or .15,{BackgroundTransparency=pressed and .90 or (hovering and .94 or 1)},Enum.EasingStyle.Sine)
            end
        end
        if iconScale then
            smooth(iconScale, seconds or .15, {Scale = pressed and 1.14 or (active and 1.08 or (hovering and 1.05 or 1))}, Enum.EasingStyle.Sine)
        end
    end
    hit.MouseEnter:Connect(function() hovering = true; paint() end)
    hit.MouseLeave:Connect(function() hovering = false; pressed = false; serial = serial + 1; paint() end)
    hit.InputBegan:Connect(function(i)
        if not isPress(i) then return end
        serial = serial + 1
        local ticket = serial
        pressed = true; paint(.10)
        task.delay(.10, function()
            if target.Parent and serial == ticket then pressed = false; paint(.12) end
        end)
    end)
    return function(value) active = value == true; paint(.18) end
end
local function hitArea(parent)
    local hit = new("TextButton", {
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        Size = UDim2.fromScale(1, 1),
    }, parent)
    interactive(parent, hit)
    return hit
end
local function categoryIcon(parent, name, icon)
    local holder = new("Frame", {BackgroundTransparency=1, Size=UDim2.fromOffset(22,22),
        AnchorPoint=Vector2.new(.5,.5), Position=UDim2.fromScale(.5,.5)}, parent)
    local scale = new("UIScale", {Scale=1}, holder)
    local parts = {}
    local function segment(x1,y1,x2,y2,w)
        local dx,dy=x2-x1,y2-y1
        local f=Instance.new("Frame")
        f.AnchorPoint=Vector2.new(.5,.5); f.Position=UDim2.fromOffset((x1+x2)/2,(y1+y2)/2)
        f.Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy),w or 1.6)
        f.Rotation=math.deg(math.atan2(dy,dx)); f.BorderSizePixel=0; f.BackgroundColor3=C.faint
        f.Parent=holder
        corner(f,2)
        parts[#parts+1]={obj=f,prop="BackgroundColor3"}
    end
    local function shape(x,y,w,h,r,rotation)
        local f=new("Frame", {BackgroundTransparency=1, BorderSizePixel=0, AnchorPoint=Vector2.new(.5,.5),
            Position=UDim2.fromOffset(x+w/2,y+h/2), Size=UDim2.fromOffset(w,h), Rotation=rotation or 0},holder)
        corner(f,r or 2)
        local stroke=new("UIStroke",{Color=C.faint,Thickness=1.5,Transparency=0},f)
        parts[#parts+1]={obj=stroke,prop="Color"}
    end
    local function path(points)
        for i=1,#points-2,2 do segment(points[i],points[i+1],points[i+2],points[i+3]) end
    end
    local k=string.lower(tostring(icon or name or ""))
    local n=string.lower(tostring(name or ""))
    if k=="history" or n=="updates" then
        shape(4,4,16,16,8); path({12,7,12,12,16,14}); path({3,4,3,10,8,10})
    elseif k=="house" or n=="main" then
        path({3,11,12,3,21,11}); path({6,10,6,20,18,20,18,10}); path({10,20,10,14,14,14,14,20})
    elseif k=="sliders-horizontal" or n=="graphics" then
        for i=1,3 do local y=5+(i-1)*7; local x=({8,16,10})[i]; segment(3,y,x-3,y); segment(x+3,y,21,y); shape(x-3,y-3,6,6,3) end
    elseif k=="user-round" or n=="character" then
        shape(8,3,8,8,4); path({4,21,4,17,7,14,17,14,20,17,20,21})
    elseif k=="eye" or n=="visuals" then
        path({2,12,6,7,12,5,18,7,22,12,18,17,12,19,6,17,2,12}); shape(9,9,6,6,3)
    elseif k=="package" or string.find(n,"invent",1,true) then
        path({12,2,21,7,21,17,12,22,3,17,3,7,12,2}); path({3,7,12,12,21,7}); segment(12,12,12,22)
    elseif k=="volume-2" or n=="sounds" then
        path({3,9,7,9,12,4,12,20,7,15,3,15,3,9}); path({15,8,18,10,18,14,15,16}); path({18,4,21,7,22,12,21,17,18,20})
    elseif k=="gamepad-2" or n=="game join" then
        shape(2,6,20,12,5); segment(5,12,11,12); segment(8,9,8,15); shape(15,9,3,3,2); shape(18,12,3,3,2)
    elseif k=="settings-2" or n=="misc" then
        for i=1,3 do local x=5+(i-1)*7; local y=({8,15,10})[i]; segment(x,3,x,y-3); segment(x,y+3,x,21); shape(x-3,y-3,6,6,3) end
    elseif k=="palette" or n=="ui settings" then
        shape(5,5,14,14,7); shape(10,10,4,4,2)
        for i=0,7 do local r=i*math.pi/4; segment(12+7*math.cos(r),12+7*math.sin(r),12+10*math.cos(r),12+10*math.sin(r),2) end
    elseif k=="folder-cog" or n=="configs" then
        path({3,19,3,5,10,5,12,8,21,8,21,19,3,19}); segment(6,12,18,12)
    else
        for x=0,1 do for y=0,1 do shape(3+x*8,3+y*8,7,7,2) end end
    end
    local function colorActive(active)
        local color=active and C.accent or C.faint
        for _,p in ipairs(parts) do smooth(p.obj,.18,{[p.prop]=color}) end
    end
    return scale,colorActive
end
local function rowFrame(parent, order, height)
local f = new("Frame", {
BackgroundColor3 = C.row, BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, height or ROW), LayoutOrder = order,
}, parent)
corner(f, 11)
border(f, C.line, .88, 1)
return f
end
function Lib:Notify(cfg)
cfg = cfg or {}
if not notifyHost or not notifyHost.Parent then return end
local text = tostring(cfg.Content or cfg.Title or "")
notifyOrder = notifyOrder + 1
local toast = new("Frame", {
BackgroundColor3 = C.bar, BackgroundTransparency = 1, BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
LayoutOrder = notifyOrder,
}, notifyHost)
corner(toast, 12)
local toastStroke = border(toast, C.line, 1, 1)
local side = new("Frame", {
Name = "Accent", BackgroundColor3 = C.accent, BackgroundTransparency = 1, BorderSizePixel = 0,
Position = UDim2.fromOffset(0, 10), Size = UDim2.fromOffset(3, 22),
}, toast)
corner(side, 2)
local body = new("Frame", {
BackgroundTransparency = 1, BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
}, toast)
new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, body)
pad(body, 16, 12, 10, 10)
local brandLine = label(body, "BANANA STORE", {
Font = FONTB, TextSize = 9, TextColor3 = C.accent, TextTransparency = 1,
Size = UDim2.new(1, 0, 0, 12), LayoutOrder = 1,
})
local textLine = label(body, text, {
TextSize = 12, TextColor3 = C.text, TextTransparency = 1, TextWrapped = true,
TextYAlignment = Enum.TextYAlignment.Top,
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2,
})
local fadeItems = {
    {obj = toast, prop = "BackgroundTransparency", value = 0},
    {obj = toastStroke, prop = "Transparency", value = .35},
    {obj = side, prop = "BackgroundTransparency", value = 0},
    {obj = brandLine, prop = "TextTransparency", value = 0},
    {obj = textLine, prop = "TextTransparency", value = 0},
}
local function setFade(show, seconds)
    for _, item in ipairs(fadeItems) do
        smooth(item.obj, seconds, {[item.prop] = show and item.value or 1}, Enum.EasingStyle.Sine)
    end
end
local scale = new("UIScale", { Scale = .95 }, toast)
smooth(scale, .26, { Scale = 1 }, Enum.EasingStyle.Back)
setFade(true, .22)
task.delay(tonumber(cfg.Duration) or 4, function()
    if not toast.Parent then return end
    setFade(false, .22)
    task.delay(.24,function() if toast.Parent then toast:Destroy() end end)
end)
end
function Lib:CreateWindow(cfg)
cfg = cfg or {}
local W = { _visible = true, _conns = {} }
local dragFn = nil
local colorCommit = nil
local anyBinding = false
local sg = Instance.new("ScreenGui")
sg.Name = cfg.GuiName or "LOCOPANIMiniUI"
sg.ResetOnSpawn = false
sg.DisplayOrder = 999
sg.IgnoreGuiInset = true
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local host
pcall(function() if type(gethui) == "function" then host = gethui() end end)
if not host then
pcall(function()
sg.Parent = game:GetService("CoreGui")
if sg.Parent then host = sg.Parent end
end)
end
if not host then host = Players.LocalPlayer:WaitForChild("PlayerGui") end
pcall(function()
for _, old in ipairs(host:GetChildren()) do
if old.Name == sg.Name and old ~= sg then old:Destroy() end
end
end)
sg.Parent = host
W.ScreenGui = sg
local main = new("CanvasGroup", {
Name = "Main", BackgroundTransparency = 1, BorderSizePixel = 0, GroupTransparency = 1,
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(820, 560), ClipsDescendants = true,
}, sg)
W.Main = main
local userScale = new("UIScale", { Name = "LOCOPANI_UserScale", Scale = 1 }, main)
W._LOCOPANI_UserScale = userScale
local shell = new("Frame", {
Name = "MainPanel", BackgroundColor3 = C.bg, BorderSizePixel = 0,
Position = UDim2.fromOffset(0, 0), Size = UDim2.fromScale(1, 1),
}, main)
corner(shell, 16)
border(shell, C.line, .35, 1)
local modal = new("TextButton", {
BackgroundTransparency = 1, Text = "", Modal = true, Size = UDim2.fromOffset(0, 0),
}, main)
local title = new("Frame", {
Name = "TopBar", BackgroundColor3 = C.bar, BorderSizePixel = 0, Active = true,
Position = UDim2.fromOffset(10, 10), Size = UDim2.new(1, -20, 0, 58),
}, main)
corner(title, 14)
border(title, C.line, .55, 1)
local brandTile = new("Frame", {
Name = "BrandTile", BackgroundColor3 = C.accent, BorderSizePixel = 0,
Position = UDim2.fromOffset(12, 11), Size = UDim2.fromOffset(36, 36),
}, title)
corner(brandTile, 11)
label(brandTile, "🍌", {
Font = FONTB, TextSize = 19, TextColor3 = Color3.fromRGB(20, 18, 6),
Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextYAlignment = Enum.TextYAlignment.Center,
})
label(title, "BANANA STORE", {
Font = FONTB, TextSize = 15, TextColor3 = C.text,
Position = UDim2.fromOffset(58, 10), Size = UDim2.fromOffset(240, 18),
})
label(title, "PREMIUM HUB", {
Font = FONTM, TextSize = 9, TextColor3 = C.accent,
Position = UDim2.fromOffset(58, 30), Size = UDim2.fromOffset(240, 14),
})
local searchRow = new("Frame", {
Name = "SearchRow", BackgroundColor3 = C.bgSoft, BorderSizePixel = 0,
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -52, 0.5, 0),
Size = UDim2.new(0, 262, 0, 34),
}, title)
corner(searchRow, 10)
local searchStroke = border(searchRow, C.line, .25, 1)
label(searchRow,"⌕",{Size=UDim2.fromOffset(30,34),TextSize=19,TextXAlignment=CENTER,TextColor3=C.faint})
local searchBox = new("TextBox", {
BackgroundTransparency = 1, BorderSizePixel = 0, ClearTextOnFocus = false, Text = "",
PlaceholderText = "Pesquisar funções...", PlaceholderColor3 = C.faint,
Font = FONT, TextSize = TS, TextColor3 = C.text, TextXAlignment = LEFT,
Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -44, 1, 0),
ClipsDescendants = true,
}, searchRow)
searchBox.Focused:Connect(function() smooth(searchStroke,.15,{Color=C.accent,Transparency=.35}) end)
searchBox.FocusLost:Connect(function() smooth(searchStroke,.15,{Color=C.line,Transparency=.25}) end)
local closeBtn = new("TextButton", {
BackgroundColor3 = C.row, BorderSizePixel = 0, Text="×", Font=FONTB, TextSize=20, TextColor3=C.dim,
AutoButtonColor=false, AnchorPoint=Vector2.new(1,.5), Position=UDim2.new(1,-12,.5,0),
Size=UDim2.fromOffset(30,30),
}, title)
corner(closeBtn, 9)
border(closeBtn, C.line, .5, 1)
interactive(closeBtn,closeBtn)
closeBtn.MouseEnter:Connect(function() smooth(closeBtn,.15,{TextColor3=C.accent}) end)
closeBtn.MouseLeave:Connect(function() smooth(closeBtn,.15,{TextColor3=C.dim}) end)
local sidebar = new("ScrollingFrame", {
Name="CategoryDock", BackgroundColor3=C.bgSoft, BackgroundTransparency=0, BorderSizePixel=0,
Position = UDim2.fromOffset(10, 78), Size = UDim2.new(0, 56, 1, -92), CanvasSize=UDim2.new(),
AutomaticCanvasSize=Enum.AutomaticSize.Y, ScrollBarThickness=0,
ScrollingDirection=Enum.ScrollingDirection.Y,
}, main)
corner(sidebar, 14)
border(sidebar, C.line, .7, 1)
new("UIListLayout", {Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder,
FillDirection=Enum.FillDirection.Vertical, HorizontalAlignment=Enum.HorizontalAlignment.Center},sidebar)
new("UIPadding", {PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8),
PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4)},sidebar)
local content = new("Frame", {
Name = "Content", BackgroundTransparency=1, BorderSizePixel=0,
Position = UDim2.fromOffset(76, 78), Size = UDim2.new(1,-262,1,-92),
},main)
local currentTitle = new("TextLabel", {
BackgroundTransparency = 1, BorderSizePixel = 0, Text = "",
Font = FONTB, TextSize = 14, TextColor3 = C.text, TextXAlignment = LEFT,
Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -10, 0, 22),
}, content)
local titleMark = new("Frame", {
BackgroundColor3 = C.accent, BorderSizePixel = 0,
AnchorPoint = Vector2.new(1, .5), Position = UDim2.new(1, 0, .5, 0),
Size = UDim2.fromOffset(3, 12),
}, currentTitle)
corner(titleMark, 2)
local pagesHost = new("Frame", {
BackgroundTransparency=1, BorderSizePixel=0, ClipsDescendants=true,
Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1,0,1,-30),
},content)
local fadeCurtain = new("Frame", {Name="PageTransition",BackgroundColor3=C.bg,BackgroundTransparency=1,
    Size=UDim2.fromScale(1,1),BorderSizePixel=0,ZIndex=20,Visible=false,Active=false},pagesHost)
local fadeTicket=0
local function revealPage()
    fadeTicket=fadeTicket+1; local token=fadeTicket
    fadeCurtain.Visible=true; fadeCurtain.BackgroundTransparency=0
    smooth(fadeCurtain,.20,{BackgroundTransparency=1},Enum.EasingStyle.Sine)
    task.delay(.22,function() if fadeCurtain.Parent and token==fadeTicket then fadeCurtain.Visible=false end end)
end
local results = new("ScrollingFrame", {
BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
ScrollBarImageColor3 = C.accent,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, pagesHost)
new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, results)
new("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6) }, results)
local noRes = label(pagesHost, "Nenhum resultado", {
TextColor3 = C.faint, Visible = false, TextXAlignment = CENTER,
Size = UDim2.new(1, 0, 0, 24),
})
local charPanel = new("Frame", {
Name = "CharacterPanel", BackgroundColor3 = C.bar, BackgroundTransparency = 0, BorderSizePixel = 0,
Position = UDim2.new(1, -234, 0, 78), Size = UDim2.new(0, 224, 1, -92),
}, main)
corner(charPanel, 14)
border(charPanel, C.line, .55, 1)
local charTitle = label(charPanel, "VISUALIZAÇÃO", {
Font = FONTB, TextSize = 9, TextColor3 = C.accent,
Position = UDim2.fromOffset(14, 12), Size = UDim2.new(1, -28, 0, 12),
})
local vp = new("ViewportFrame", {
BackgroundColor3 = C.bgSoft, BorderSizePixel = 0,
Position = UDim2.fromOffset(10, 32), Size = UDim2.new(1, -20, 1, -78),
Ambient = Color3.fromRGB(205, 205, 210), LightColor = Color3.fromRGB(255, 255, 255),
LightDirection = Vector3.new(-1, -1, -1),
}, charPanel)
corner(vp, 11)
border(vp, C.line, .5, 1)
label(charPanel, "Arraste para girar", {
TextColor3 = C.faint, TextSize = 11, TextXAlignment = CENTER,
AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
Size = UDim2.new(1, 0, 0, 20),
})
local cam = new("Camera", { FieldOfView = 40 }, vp)
vp.CurrentCamera = cam
notifyHost = new("Frame", {
BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
Position = UDim2.new(1, -18, 1, -18), Size = UDim2.fromOffset(250, 0),
AutomaticSize = Enum.AutomaticSize.Y,
}, sg)
new("UIListLayout", {
Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
VerticalAlignment = Enum.VerticalAlignment.Bottom,
}, notifyHost)
local handle = new("TextButton", {Name="DragHandle", Text="", AutoButtonColor=false,
    BackgroundTransparency=1, AnchorPoint=Vector2.new(.5,1), Position=UDim2.new(.5,42,1,-4),
    Size=UDim2.fromOffset(150,20)},main)
local pill=new("Frame", {BackgroundColor3=C.accent, BackgroundTransparency=.55, BorderSizePixel=0,
    AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(96,3)},handle)
corner(pill,2)
handle.MouseEnter:Connect(function() smooth(pill,.15,{BackgroundTransparency=.2,Size=UDim2.fromOffset(112,4)}) end)
handle.MouseLeave:Connect(function() smooth(pill,.15,{BackgroundTransparency=.55,Size=UDim2.fromOffset(96,3)}) end)
local movementTween
local function beginWindowDrag(i)
    if not isPress(i) then return end
    if movementTween then movementTween:Cancel() end
    local startPos=i.Position
    local startUI=main.Position
    dragFn=function(p)
        local dx,dy=p.X-startPos.X,p.Y-startPos.Y
        if movementTween then movementTween:Cancel() end
        main.Position=UDim2.new(startUI.X.Scale,startUI.X.Offset+dx,
            startUI.Y.Scale,startUI.Y.Offset+dy)
    end
end
title.InputBegan:Connect(beginWindowDrag)
handle.InputBegan:Connect(beginWindowDrag)
table.insert(W._conns, UIS.InputChanged:Connect(function(i)
if dragFn and (i.UserInputType == Enum.UserInputType.MouseMovement
or i.UserInputType == Enum.UserInputType.Touch) then
dragFn(i.Position)
end
end))
table.insert(W._conns, UIS.InputEnded:Connect(function(i)
if isPress(i) then
    dragFn = nil
    if colorCommit then local cb=colorCommit; colorCommit=nil; cb() end
end
end))
function W:SetSize(v)
if typeof(v) == "Vector2" then main.Size = UDim2.fromOffset(v.X, v.Y) end
end
local blur
pcall(function()
    blur=Instance.new("BlurEffect")
    blur.Name="LOCOPANI_WindowBlur"; blur.Size=0; blur.Enabled=false; blur.Parent=Lighting
end)
local visibilityTicket=0
local windowTween, blurTween
local function cleanupBlur()
    if blurTween then blurTween:Cancel(); blurTween=nil end
    if blur then blur:Destroy(); blur=nil end
end
sg.Destroying:Connect(cleanupBlur)
function W:SetVisibility(v)
    W._visible=v~=false
    visibilityTicket=visibilityTicket+1; local token=visibilityTicket
    if windowTween then windowTween:Cancel() end
    if blurTween then blurTween:Cancel() end
    if W._visible then
        main.Visible=true; main.Active=true; modal.Modal=true
        windowTween=smooth(main,.24,{GroupTransparency=0},Enum.EasingStyle.Sine)
        if blur and blur.Parent then blur.Enabled=true; blurTween=smooth(blur,.27,{Size=18},Enum.EasingStyle.Sine) end
    else
        dragFn=nil; modal.Modal=false; main.Active=false
        windowTween=smooth(main,.24,{GroupTransparency=1},Enum.EasingStyle.Sine)
        if blur and blur.Parent then blurTween=smooth(blur,.27,{Size=0},Enum.EasingStyle.Sine) end
        task.delay(.28,function()
            if token~=visibilityTicket or W._visible then return end
            if main.Parent then main.Visible=false end
            if blur and blur.Parent then blur.Enabled=false end
        end)
    end
end
sg:GetPropertyChangedSignal("Enabled"):Connect(function()
    if not sg.Enabled then
        if blurTween then blurTween:Cancel() end
        if blur and blur.Parent then blur.Size=0; blur.Enabled=false end
    elseif W._visible and blur and blur.Parent then
        blur.Enabled=true; blurTween=smooth(blur,.27,{Size=18},Enum.EasingStyle.Sine)
    end
end)
W:SetVisibility(true)
function W:Open() W:SetVisibility(true) end
function W:Close() W:SetVisibility(false) end
function W:Toggle() W:SetVisibility(not W._visible) end
function W:Destroy()
for _, c in ipairs(W._conns) do pcall(function() c:Disconnect() end) end
pcall(function() sg:Destroy() end)
end
closeBtn.MouseButton1Click:Connect(function() W:SetVisibility(false) end)
local toggleKey = cfg.ToggleUIKeybind or Enum.KeyCode.RightShift
table.insert(W._conns, UIS.InputBegan:Connect(function(input, gp)
if gp or anyBinding then return end
if input.UserInputType == Enum.UserInputType.Keyboard
and input.KeyCode == toggleKey then
W:SetVisibility(not W._visible)
end
end))
local function buildSlider(parent, order, name, mn, mx, inc, init, cb)
mn = tonumber(mn) or 0
mx = tonumber(mx) or 100
if mx < mn then mx = mn end
inc = tonumber(inc) or 1
if inc <= 0 then inc = 1 end
local dec = 0
local s = string.format("%.6f", inc):gsub("0+$", "")
local frac = s:match("%.(%d*)$")
if frac then dec = #frac end
local function fmt(v)
if dec > 0 then return string.format("%." .. dec .. "f", v) end
return tostring(math.floor(v + 0.5))
end
local function snap(v)
v = mn + math.floor((v - mn) / inc + 0.5) * inc
v = math.clamp(v, mn, mx)
if dec > 0 then v = tonumber(string.format("%." .. dec .. "f", v)) or v end
return v
end
local f = rowFrame(parent, order, 47)
local nameL = label(f, name, {
Position = UDim2.fromOffset(12, 4), Size = UDim2.new(0.72, -12, 0, 16),
TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
})
local valL = label(f, "", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 4),
Size = UDim2.new(0.3, -12, 0, 16), TextXAlignment = RIGHT, TextColor3 = C.accent,
Font = FONTM, TextSize = 11,
})
local track = new("Frame", {
BackgroundColor3 = C.bgSoft, BorderSizePixel = 0,
Position = UDim2.new(0, 12, 0, 32), Size = UDim2.new(1, -24, 0, 6),
}, f)
corner(track, 3)
local fill = new("Frame", {
BackgroundColor3 = C.accent, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1),
}, track)
corner(fill, 3)
local knob = new("Frame", {
BackgroundColor3 = C.accent, BorderSizePixel = 0, AnchorPoint = Vector2.new(.5, .5),
Position = UDim2.new(0, 0, .5, 0), Size = UDim2.fromOffset(13, 13), ZIndex = 3,
}, track)
corner(knob, 7)
local knobStroke = border(knob, C.bg, .15, 2)
local o = { CurrentValue = snap(tonumber(init) or mn), Frame = f, _nameL = nameL }
local function paint()
local r = 0
if mx > mn then r = (o.CurrentValue - mn) / (mx - mn) end
r = math.clamp(r, 0, 1)
smooth(fill,.10,{Size=UDim2.fromScale(r,1)},Enum.EasingStyle.Sine)
smooth(knob,.10,{Position=UDim2.new(r,0,.5,0)},Enum.EasingStyle.Sine)
valL.Text = fmt(o.CurrentValue)
end
paint()
local hit = hitArea(f)
local function update(x)
local w = math.max(track.AbsoluteSize.X, 1)
local r = math.clamp((x - track.AbsolutePosition.X) / w, 0, 1)
local v = snap(mn + r * (mx - mn))
if v ~= o.CurrentValue then
o.CurrentValue = v
paint()
fire(cb, v)
end
end
hit.InputBegan:Connect(function(i)
if isPress(i) then
update(i.Position.X)
dragFn = function(p) update(p.X) end
end
end)
function o:Set(v) o.CurrentValue = snap(tonumber(v) or mn); paint() end
function o:SetContent(t) nameL.Text = tostring(t) end
o.SetTitle = o.SetContent
function o:Destroy() f:Destroy() end
return o
end
local tabs = {}
local selected = nil
local function selectTab(t)
local changed=selected~=t
selected=t; currentTitle.Text=t.name
for _,x in ipairs(tabs) do
    local active=x==t
    x.page.Visible=active
    smooth(x.btn,.20,{BackgroundColor3=active and C.selected or C.row,
        BackgroundTransparency=active and 0 or .35},Enum.EasingStyle.Sine)
    smooth(x.indicator,.22,{BackgroundTransparency=active and 0 or 1,
        Size=UDim2.fromOffset(3, active and 16 or 0)},Enum.EasingStyle.Sine)
    x.setActive(active); x.colorActive(active)
end
if changed then revealPage() end
end
local entries = {}
local gid = 0
local function register(frame, order, nameObj)
gid = gid + 1
table.insert(entries, {
frame = frame, order = order, gid = gid, nameObj = nameObj, page = frame.Parent,
})
end
local function runSearch()
local q = string.lower(searchBox.Text or "")
q = q:gsub("^%s+", "")
q = q:gsub("%s+$", "")
for _, e in ipairs(entries) do
if e.frame.Parent == results then
e.frame.Parent = e.page
e.frame.LayoutOrder = e.order
end
end
if q == "" then
results.Visible = false
noRes.Visible = false
if selected then selected.page.Visible = true; currentTitle.Text=selected.name end
return
end
for _, t in ipairs(tabs) do t.page.Visible = false end
results.Visible = true
currentTitle.Text="Resultados"
local n = 0
for _, e in ipairs(entries) do
if e.frame.Parent then
local name = string.lower(tostring(e.nameObj.Text))
if string.find(name, q, 1, true) then
e.frame.Parent = results
e.frame.LayoutOrder = e.gid
n = n + 1
end
end
end
noRes.Visible = (n == 0)
end
searchBox:GetPropertyChangedSignal("Text"):Connect(runSearch)
local CHAR_FILE = "LOCOPANI_boneco.txt"
local charShown = true
pcall(function()
if type(isfile) == "function" and type(readfile) == "function" and isfile(CHAR_FILE) then
charShown = readfile(CHAR_FILE) ~= "0"
end
end)
local lp = Players.LocalPlayer
local previewWorld = new("WorldModel", {Name="LivePreview"}, vp)
local previewRun = game:GetService("RunService")
local charModel, auraModel, currentChar, currentAura = nil,nil,nil,nil
local charPairs, auraPairs, charConns = {},{},{}
local previewConn, dirty, dead = nil,true,false
local camCenter = Vector3.new(0, 0, 0)
local camFront = Vector3.new(0, 0, -1)
local camDist, yaw, targetYaw = 10,0,0
local lastExtent = 0
local function updateCam()
    local dir = CFrame.Angles(0, yaw, 0):VectorToWorldSpace(camFront)
    cam.CFrame = CFrame.new(camCenter + dir * camDist, camCenter)
end
local function clearChar()
    if charModel then charModel:Destroy(); charModel=nil end
    if auraModel then auraModel:Destroy(); auraModel=nil end
    charPairs={}; auraPairs={}; currentChar=nil; currentAura=nil; dirty=true; lastExtent=0
end
local function clearHooks()
    for _, c in ipairs(charConns) do c:Disconnect() end
    charConns={}
end
local function isVisual(inst)
    return inst:IsA("BasePart") or inst:IsA("Accessory") or inst:IsA("Clothing")
        or inst:IsA("ShirtGraphic") or inst:IsA("BodyColors") or inst:IsA("CharacterMesh")
        or inst:IsA("DataModelMesh") or inst:IsA("Decal") or inst:IsA("SurfaceAppearance")
end
local function hookChar(ch)
    clearHooks()
    if not ch then return end
    local function changed(inst) if isVisual(inst) then dirty=true end end
    charConns[1]=ch.DescendantAdded:Connect(changed)
    charConns[2]=ch.DescendantRemoving:Connect(changed)
end
local function mapClones(source,copy,pairsOut)
    if source:IsA("BasePart") or source:IsA("Decal") or source:IsA("DataModelMesh") or source:IsA("SurfaceAppearance") or source:IsA("Clothing") or source:IsA("ShirtGraphic") then
        pairsOut[#pairsOut+1]={source,copy}
    end
    local bins={}
    for _,child in ipairs(copy:GetChildren()) do
        local k=child.ClassName.."|"..child.Name
        bins[k]=bins[k] or {}; table.insert(bins[k],child)
    end
    for _,child in ipairs(source:GetChildren()) do
        local bin=bins[child.ClassName.."|"..child.Name]
        if bin and #bin>0 then mapClones(child,table.remove(bin,1),pairsOut) end
    end
end
local function safeClone(source,pairsOut)
    local old=source.Archivable; source.Archivable=true
    local ok,copy=pcall(function() return source:Clone() end)
    source.Archivable=old
    if not ok or not copy then return nil end
    mapClones(source,copy,pairsOut)
    for _,d in ipairs(copy:GetDescendants()) do
        if d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("ForceField") or d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Light") or d:IsA("Highlight") or d:IsA("Animator") then
            d:Destroy()
        elseif d:IsA("BasePart") then
            d.Anchored=true; d.CanCollide=false; d.CanTouch=false; d.CanQuery=false
        elseif d:IsA("Humanoid") then
            d.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
        end
    end
    return copy
end
local function copyProp(a,b,k)
    local ok,v=pcall(function() return a[k] end)
    if ok then pcall(function() if b[k]~=v then b[k]=v end end) end
end
local function syncPair(pair, origin, appearance)
    local a,b=pair[1],pair[2]
    if not a.Parent or not b.Parent then return end
    if a:IsA("BasePart") then
        b.CFrame=origin:ToObjectSpace(a.CFrame)
        if appearance then
            copyProp(a,b,"Size"); copyProp(a,b,"Color"); copyProp(a,b,"Material"); copyProp(a,b,"Transparency")
            if a:IsA("MeshPart") then copyProp(a,b,"TextureID") end
        end
    elseif appearance then
        if a:IsA("Decal") then copyProp(a,b,"Texture"); copyProp(a,b,"Color3"); copyProp(a,b,"Transparency")
        elseif a:IsA("SpecialMesh") then copyProp(a,b,"MeshId"); copyProp(a,b,"TextureId"); copyProp(a,b,"VertexColor"); copyProp(a,b,"Scale"); copyProp(a,b,"Offset")
        elseif a:IsA("SurfaceAppearance") then copyProp(a,b,"Color")
        elseif a:IsA("Shirt") then copyProp(a,b,"ShirtTemplate")
        elseif a:IsA("Pants") then copyProp(a,b,"PantsTemplate")
        elseif a:IsA("ShirtGraphic") then copyProp(a,b,"Graphic") end
    end
end
local function rebuild(ch,aura)
    if charModel then charModel:Destroy(); charModel=nil end
    if auraModel then auraModel:Destroy(); auraModel=nil end
    charPairs={}; auraPairs={}
    if ch~=currentChar then hookChar(ch) end
    currentChar=ch; currentAura=aura; dirty=false; lastExtent=0
    charModel=safeClone(ch,charPairs)
    if charModel then charModel.Parent=previewWorld end
    if aura then
        auraModel=safeClone(aura,auraPairs)
        if auraModel then auraModel.Parent=previewWorld end
    end
end
local acc, lookAcc=0,0
local function previewTick(dt)
    if dead or not charShown or not W._visible or not sg.Enabled then return end
    acc=acc+dt; lookAcc=lookAcc+dt
    if acc<1/30 then return end
    local step=acc; acc=0
    local ch=lp and lp.Character
    local root=ch and ch:FindFirstChild("HumanoidRootPart")
    if not root then if currentChar then clearChar() end; return end
    local aura=workspace:FindFirstChild("LOCOPANI_LocalCharacterAuras")
    if dirty or ch~=currentChar or aura~=currentAura then rebuild(ch,aura) end
    local origin=root.CFrame
    local appearance=lookAcc>=.12 or lastExtent==0
    if appearance then lookAcc=0 end
    local extent, horizontal=2.4,.9
    for _,list in ipairs({charPairs,auraPairs}) do
        for _,pair in ipairs(list) do
            syncPair(pair,origin,appearance)
            if appearance and pair[2]:IsA("BasePart") and pair[2].Parent and pair[2].Transparency<.98 then
                local b=pair[2]; local q=b.Position-Vector3.new(0,.15,0)
                extent=math.max(extent,math.abs(q.Y)+b.Size.Y*.5)
                horizontal=math.max(horizontal,Vector2.new(q.X,q.Z).Magnitude+math.max(b.Size.X,b.Size.Z)*.5)
            end
        end
    end
    if appearance then
        lastExtent=extent
        local half=math.tan(math.rad(cam.FieldOfView)/2)
        local aspect=math.max(vp.AbsoluteSize.X/math.max(vp.AbsoluteSize.Y,1),.18)
        camDist=math.max(extent/half,horizontal/(half*aspect))*1.12
        camCenter=Vector3.new(0,.15,0)
    end
    yaw=yaw+(targetYaw-yaw)*(1-math.exp(-step*18))
    updateCam()
end
local function refreshPreview()
    if dead then return end
    local enabled=charShown and W._visible and sg.Enabled
    if enabled and not previewConn then
        dirty=true; previewConn=previewRun.RenderStepped:Connect(previewTick)
    elseif not enabled and previewConn then
        previewConn:Disconnect(); previewConn=nil
        clearHooks(); clearChar()
    end
end
local previousVisibility=W.SetVisibility
function W:SetVisibility(v)
    previousVisibility(self,v)
    refreshPreview()
end
sg:GetPropertyChangedSignal("Enabled"):Connect(refreshPreview)
sg.Destroying:Connect(function()
    dead=true
    if previewConn then previewConn:Disconnect(); previewConn=nil end
    clearHooks(); clearChar()
end)
vp.InputBegan:Connect(function(i)
    if not isPress(i) then return end
    local x0,y0=i.Position.X,targetYaw
    dragFn=function(p) targetYaw=y0-(p.X-x0)*.012 end
end)
local function setChar(v, save)
    charShown=(v~=false); W.CharacterVisible=charShown; charPanel.Visible=charShown
    content.Size=UDim2.new(1,-(charShown and 320 or 86),1,-92)
    refreshPreview()
    if save then pcall(function() if type(writefile)=="function" then writefile(CHAR_FILE,charShown and "1" or "0") end end) end
end
function W:SetCharacterVisible(v) setChar(v, true) end
setChar(charShown, false)
function W:CreateTab(name, icon)
local T = {}
local ord = 0
local function nextOrder() ord = ord + 1; return ord end
local btn = new("TextButton", {
Name="Category_"..tostring(name or "Tab"), BackgroundColor3=C.row, BackgroundTransparency=.35,
BorderSizePixel=0, AutoButtonColor=false,
Text="", Size=UDim2.fromOffset(40,40), LayoutOrder=#tabs+1,
},sidebar)
corner(btn, 12)
local indicator = new("Frame", {
Name = "ActiveBar", BackgroundColor3 = C.accent, BorderSizePixel = 0,
AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 3, .5, 0),
Size = UDim2.fromOffset(3, 0), BackgroundTransparency = 1,
}, btn)
corner(indicator, 2)
local iconScale,colorActive=categoryIcon(btn,name,icon)
local setActive=interactive(btn,btn,iconScale)
local page = new("ScrollingFrame", {
BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
ScrollBarImageColor3 = C.accent,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, pagesHost)
new("UIListLayout", {
Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
}, page)
new("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6) }, page)
local entry = {btn=btn,page=page,name=tostring(name or "Tab"),setActive=setActive,
    colorActive=colorActive,indicator=indicator}
table.insert(tabs, entry)
btn.MouseButton1Click:Connect(function()
    if searchBox.Text~="" then searchBox.Text="" end
    selectTab(entry)
end)
if not selected then selectTab(entry) end
function T:CreateSection(text)
local holder = new("Frame", {
BackgroundTransparency = 1, BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, 26), LayoutOrder = nextOrder(),
}, page)
local mark = new("Frame", {
BackgroundColor3 = C.accent, BorderSizePixel = 0,
AnchorPoint = Vector2.new(0, .5), Position = UDim2.new(0, 1, .5, 0),
Size = UDim2.fromOffset(3, 13),
}, holder)
corner(mark, 2)
local l = label(holder, text, {
Font = FONTB, TextSize = 12, TextColor3 = C.text,
Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -12, 1, 0),
})
local o = {}
function o:SetTitle(t) l.Text = tostring(t) end
o.SetContent = o.SetTitle
function o:Destroy() holder:Destroy() end
return o
end
function T:CreateLabel(text)
local l = label(page, text, {
TextColor3 = C.dim, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(),
})
local o = {}
function o:SetContent(t) l.Text = tostring(t) end
o.SetTitle = o.SetContent
o.SetText = o.SetContent
o.Set = o.SetContent
function o:Destroy() l:Destroy() end
return o
end
function T:CreateParagraph(c)
c = c or {}
local f = new("Frame", {
BackgroundColor3 = C.row, BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
LayoutOrder = nextOrder(),
}, page)
corner(f, 11)
border(f, C.line, .88, 1)
new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, f)
pad(f, 12, 12, 10, 10)
local t = label(f, c.Title or "", {
Font = FONTM, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 1, TextColor3 = C.accent,
})
local b = label(f, c.Content or "", {
TextColor3 = C.dim, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2,
})
local o = {}
function o:SetTitle(x) t.Text = tostring(x) end
function o:SetContent(x) b.Text = tostring(x) end
o.SetDesc = o.SetContent
o.SetText = o.SetContent
function o:Destroy() f:Destroy() end
return o
end
function T:CreateDivider()
local d = new("Frame", {
BackgroundColor3 = C.line, BorderSizePixel = 0,
Size = UDim2.new(1, -12, 0, 1), LayoutOrder = nextOrder(),
}, page)
local o = {}
function o:Destroy() d:Destroy() end
return o
end
function T:CreateToggle(c)
c = c or {}
local ord = nextOrder()
local f = rowFrame(page, ord, ROW)
local nameL = label(f, c.Name or "Toggle", {
Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -72, 1, 0),
TextTruncate = Enum.TextTruncate.AtEnd,
})
local box = new("Frame", {
BackgroundColor3 = C.bgSoft, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(40, 22),
}, f)
corner(box, 11)
local boxStroke = border(box, C.line, .35, 1)
local knob = new("Frame", { BackgroundColor3 = C.faint, BorderSizePixel = 0,
    AnchorPoint = Vector2.new(.5,.5), Position = UDim2.new(0,11,.5,0), Size = UDim2.fromOffset(14,14)}, box)
corner(knob, 7)
local o = { CurrentValue = c.CurrentValue == true }
local function paint()
smooth(box,.18,{BackgroundColor3=o.CurrentValue and C.accent or C.bgSoft},Enum.EasingStyle.Sine)
smooth(boxStroke,.18,{Color=o.CurrentValue and C.accent or C.line,
    Transparency=o.CurrentValue and .25 or .35},Enum.EasingStyle.Sine)
smooth(knob,.20,{Position=o.CurrentValue and UDim2.new(1,-11,.5,0) or UDim2.new(0,11,.5,0)},Enum.EasingStyle.Back)
smooth(knob,.18,{BackgroundColor3=o.CurrentValue and Color3.fromRGB(24,20,6) or C.faint},Enum.EasingStyle.Sine)
end
paint()
hitArea(f).MouseButton1Click:Connect(function()
o.CurrentValue = not o.CurrentValue
paint()
fire(c.Callback, o.CurrentValue)
end)
function o:Set(v) o.CurrentValue = (v == true); paint() end
function o:SetContent(t) nameL.Text = tostring(t) end
o.SetTitle = o.SetContent
function o:Destroy() f:Destroy() end
register(f, ord, nameL)
setFlag(c, o, "toggle")
return o
end
function T:CreateButton(c)
c = c or {}
local ord = nextOrder()
local b = new("TextButton", {
BackgroundColor3 = C.row, BorderSizePixel = 0, Text = tostring(c.Name or "Button"),
Font = FONTM, TextSize = TS, TextColor3 = C.text,
Size = UDim2.new(1, 0, 0, ROW), LayoutOrder = ord,
}, page)
corner(b, 11)
local st = border(b, C.line, .88, 1)
b.AutoButtonColor=false
interactive(b,b)
b.MouseEnter:Connect(function() smooth(st,.15,{Color=C.accent,Transparency=.45}) end)
b.MouseLeave:Connect(function() smooth(st,.15,{Color=C.line,Transparency=.88}) end)
b.MouseButton1Click:Connect(function() fire(c.Callback) end)
local o = {}
function o:SetContent(t) b.Text = tostring(t) end
o.SetTitle = o.SetContent
function o:Destroy() b:Destroy() end
register(b, ord, b)
return o
end
function T:CreateSlider(c)
c = c or {}
local ord = nextOrder()
local r = c.Range or { 0, 100 }
local o = buildSlider(page, ord, c.Name or "Slider", r[1], r[2],
c.Increment, c.CurrentValue, c.Callback)
register(o.Frame, ord, o._nameL)
setFlag(c, o, "slider")
return o
end
function T:CreateDropdown(c)
c = c or {}
local ord = nextOrder()
local multi = c.MultipleOptions == true
local options = {}
local function setOptions(list)
options = {}
for _, v in ipairs(list or {}) do table.insert(options, tostring(v)) end
end
setOptions(c.Options)
local function toList(v)
local out = {}
if type(v) == "table" then
for _, x in ipairs(v) do table.insert(out, tostring(x)) end
elseif v ~= nil and v ~= "" then
table.insert(out, tostring(v))
end
if not multi and #out > 1 then out = { out[1] } end
return out
end
local o = { CurrentOption = toList(c.CurrentOption), Options = options }
local f = new("Frame", {
BackgroundTransparency = 1, BorderSizePixel = 0,
Size = UDim2.new(1, 0, 0, ROW), AutomaticSize = Enum.AutomaticSize.Y,
LayoutOrder = ord,
}, page)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, f)
local head = rowFrame(f, 1)
local nameL = label(head, c.Name or "Dropdown", {
Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.5, -12, 1, 0),
TextTruncate = Enum.TextTruncate.AtEnd,
})
local valL = label(head, "", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0),
Size = UDim2.new(0.5, -20, 1, 0), TextXAlignment = RIGHT, TextColor3 = C.dim,
TextTruncate = Enum.TextTruncate.AtEnd,
})
local list = new("ScrollingFrame", {
BackgroundColor3 = C.bgSoft, BorderSizePixel = 0, Visible = false,
Size = UDim2.new(1, 0, 0, 0), CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
ScrollBarImageColor3 = C.accent,
ScrollingDirection = Enum.ScrollingDirection.Y, LayoutOrder = 2,
}, f)
corner(list, 10)
border(list, C.line, .5, 1)
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, list)
local buttons = {}
local function isSel(opt)
for _, v in ipairs(o.CurrentOption) do
if v == opt then return true end
end
return false
end
local function paint()
if #o.CurrentOption == 0 then
valL.Text = "-  ▾"
else
valL.Text = table.concat(o.CurrentOption, ", ") .. "  ▾"
end
for opt, b in pairs(buttons) do
local on = isSel(opt)
b.BackgroundColor3 = on and C.selected or C.bgSoft
b.TextColor3 = on and C.accent or C.text
end
end
local function build()
for _, ch in ipairs(list:GetChildren()) do
if ch:IsA("TextButton") then ch:Destroy() end
end
buttons = {}
for i, opt in ipairs(options) do
local b = new("TextButton", {
BackgroundColor3 = C.bgSoft, BorderSizePixel = 0, AutoButtonColor = false,
Text = opt, Font = FONT, TextSize = TS, TextColor3 = C.text,
TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
Size = UDim2.new(1, 0, 0, 26), LayoutOrder = i,
}, list)
corner(b, 8)
interactive(b,b)
new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, b)
b.MouseButton1Click:Connect(function()
if multi then
local nl, found = {}, false
for _, v in ipairs(o.CurrentOption) do
if v == opt then found = true else table.insert(nl, v) end
end
if not found then table.insert(nl, opt) end
o.CurrentOption = nl
else
o.CurrentOption = { opt }
list.Visible = false
end
paint()
local copy = {}
for _, v in ipairs(o.CurrentOption) do table.insert(copy, v) end
fire(c.Callback, copy)
end)
buttons[opt] = b
end
list.Size = UDim2.new(1, 0, 0, math.max(math.min(#options * 26, 156), 26))
o.Options = options
paint()
end
build()
hitArea(head).MouseButton1Click:Connect(function()
    list.Visible=not list.Visible
    if list.Visible then
        list.BackgroundTransparency=1; smooth(list,.22,{BackgroundTransparency=0})
        local first=math.max(1,math.floor(list.CanvasPosition.Y/26)+1)
        for i=first,math.min(first+6,#options) do
            local button=buttons[options[i]]
            if button then button.TextTransparency=1; button.BackgroundTransparency=1
                smooth(button,.22,{TextTransparency=0,BackgroundTransparency=0}) end
        end
    end
end)
function o:Set(v) o.CurrentOption = toList(v); paint() end
function o:Refresh(newOptions)
setOptions(newOptions)
local keep = {}
for _, v in ipairs(o.CurrentOption) do
for _, opt in ipairs(options) do
if opt == v then table.insert(keep, v) break end
end
end
o.CurrentOption = keep
build()
end
o.SetOptions = o.Refresh
o.SetValues = o.Refresh
function o:SetContent(t) nameL.Text = tostring(t) end
o.SetTitle = o.SetContent
function o:Destroy() f:Destroy() end
register(f, ord, nameL)
setFlag(c, o, "dropdown")
return o
end
function T:CreateInput(c)
c = c or {}
local ord = nextOrder()
local f = rowFrame(page, ord)
local nameL = label(f, c.Name or "Input", {
Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.4, -12, 1, 0),
TextTruncate = Enum.TextTruncate.AtEnd,
})
local box = new("TextBox", {
BackgroundColor3 = C.bgSoft, BorderSizePixel = 0, ClearTextOnFocus = false,
Text = tostring(c.CurrentValue or ""), PlaceholderText = tostring(c.PlaceholderText or ""),
PlaceholderColor3 = C.faint, Font = FONT, TextSize = TS, TextColor3 = C.text,
TextXAlignment = LEFT, AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0.6, -10, 1, -10),
ClipsDescendants = true,
}, f)
corner(box, 8)
local boxStroke = border(box, C.line, .4, 1)
interactive(box,box)
box.Focused:Connect(function() smooth(boxStroke,.15,{Color=C.accent,Transparency=.2}) end)
new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, box)
local o = { CurrentValue = box.Text }
box.FocusLost:Connect(function()
o.CurrentValue = box.Text
smooth(boxStroke,.15,{Color=C.line,Transparency=.4})
fire(c.Callback, box.Text)
end)
function o:Set(v) o.CurrentValue = tostring(v or ""); box.Text = o.CurrentValue end
function o:GetText() return box.Text end
function o:SetContent(t) nameL.Text = tostring(t) end
o.SetTitle = o.SetContent
function o:Destroy() f:Destroy() end
register(f, ord, nameL)
setFlag(c, o, "input")
return o
end
function T:CreateColorPicker(c)
c=c or {}
local ord=nextOrder()
local start=typeof(c.CurrentValue)=="Color3" and c.CurrentValue or Color3.fromRGB(255,205,30)
local o={CurrentValue=start}
local h,sat,val=start:ToHSV()
local f=new("Frame",{BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.new(1,0,0,ROW),AutomaticSize=Enum.AutomaticSize.Y,LayoutOrder=ord},page)
new("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder},f)
local head=rowFrame(f,1)
local nameL=label(head,c.Name or "Color",{Position=UDim2.fromOffset(12,0),Size=UDim2.new(1,-72,1,0),TextTruncate=Enum.TextTruncate.AtEnd})
local swatch=new("Frame",{BackgroundColor3=start,BorderSizePixel=0,AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-12,.5,0),Size=UDim2.fromOffset(38,22)},head)
corner(swatch,8)
border(swatch,C.white,.55,1)
local panel=new("Frame",{BackgroundColor3=C.bgSoft,BorderSizePixel=0,Visible=false,Size=UDim2.new(1,0,0,190),LayoutOrder=2},f)
corner(panel,10)
border(panel,C.line,.5,1)
local square=new("Frame",{BackgroundColor3=Color3.fromHSV(h,1,1),BorderSizePixel=0,Position=UDim2.fromOffset(10,10),Size=UDim2.new(1,-45,0,130),ClipsDescendants=true,Active=true},panel)
corner(square,8)
local white=new("Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Size=UDim2.fromScale(1,1)},square)
new("UIGradient",{Transparency=NumberSequence.new(0,1)},white)
local black=new("Frame",{BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0,Size=UDim2.fromScale(1,1)},square)
new("UIGradient",{Rotation=90,Transparency=NumberSequence.new(1,0)},black)
local cursor=new("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(12,12),BorderSizePixel=0,ZIndex=5},square)
corner(cursor,6); outline(cursor,0,2)
local hue=new("Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Position=UDim2.new(1,-28,0,10),Size=UDim2.fromOffset(18,130),Active=true},panel)
corner(hue,9)
local keys={}
for i=0,6 do keys[#keys+1]=ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1)) end
new("UIGradient",{Rotation=90,Color=ColorSequence.new(keys)},hue)
local indicator=new("Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(23,4),ZIndex=5},hue)
outline(indicator,.25,1)
local hex=new("TextBox",{BackgroundColor3=C.row,BorderSizePixel=0,Position=UDim2.fromOffset(10,150),Size=UDim2.fromOffset(105,28),ClearTextOnFocus=false,Font=FONT,TextSize=13,TextColor3=C.text,Text=""},panel)
corner(hex,8)
border(hex,C.line,.4,1)
label(panel,"HEX  •  escolha a cor",{Position=UDim2.fromOffset(125,150),Size=UDim2.new(1,-135,0,28),TextColor3=C.faint,TextTruncate=Enum.TextTruncate.AtEnd})
local function paint()
    local col=Color3.fromHSV(h,sat,val); o.CurrentValue=col; swatch.BackgroundColor3=col
    square.BackgroundColor3=Color3.fromHSV(h,1,1)
    cursor.Position=UDim2.fromScale(sat,1-val); indicator.Position=UDim2.fromScale(.5,h)
    hex.Text=string.format("#%02X%02X%02X",math.floor(col.R*255+.5),math.floor(col.G*255+.5),math.floor(col.B*255+.5))
end
local function commit() if f.Parent then fire(c.Callback,o.CurrentValue) end end
local function begin(input,area,isHue)
    if not isPress(input) then return end
    if colorCommit then colorCommit(); colorCommit=nil end
    local function update(p)
        local a,z=area.AbsolutePosition,area.AbsoluteSize
        local x=math.clamp((p.X-a.X)/math.max(z.X,1),0,1)
        local y=math.clamp((p.Y-a.Y)/math.max(z.Y,1),0,1)
        if isHue then h=math.min(y,.999999) else sat=x; val=1-y end
        paint()
    end
    update(input.Position); dragFn=update; colorCommit=commit
end
local squareHit=hitArea(square); squareHit.ZIndex=6
local hueHit=hitArea(hue); hueHit.ZIndex=6
squareHit.InputBegan:Connect(function(i) begin(i,square,false) end)
hueHit.InputBegan:Connect(function(i) begin(i,hue,true) end)
hex.FocusLost:Connect(function()
    local code=hex.Text:gsub("#",""):gsub("%s","")
    if #code==6 and code:match("^%x+$") then
        local col=Color3.fromRGB(tonumber(code:sub(1,2),16),tonumber(code:sub(3,4),16),tonumber(code:sub(5,6),16))
        h,sat,val=col:ToHSV(); paint(); commit()
    else paint() end
end)
hitArea(head).MouseButton1Click:Connect(function() panel.Visible=not panel.Visible end)
function o:Set(col) if typeof(col)=="Color3" then h,sat,val=col:ToHSV(); paint() end end
function o:SetContent(t) nameL.Text=tostring(t) end
o.SetTitle=o.SetContent
function o:Destroy() f:Destroy() end
paint(); register(f,ord,nameL); setFlag(c,o,"color")
return o
end
function T:CreateKeybind(c)
c = c or {}
local ord = nextOrder()
local f = rowFrame(page, ord)
local nameL = label(f, c.Name or "Keybind", {
Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -100, 1, 0),
TextTruncate = Enum.TextTruncate.AtEnd,
})
local o = { CurrentKeybind = tostring(c.CurrentKeybind or "None"), State = false }
local btn = new("TextButton", {
BackgroundColor3 = C.bgSoft, BorderSizePixel = 0, AutoButtonColor = false,
Text = o.CurrentKeybind, Font = FONTM, TextSize = 11, TextColor3 = C.accent,
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
Size = UDim2.fromOffset(84, 24),
}, f)
corner(btn, 8)
border(btn, C.line, .5, 1)
interactive(btn,btn)
local binding = false
btn.MouseButton1Click:Connect(function()
binding = true
anyBinding = true
btn.Text = "..."
end)
local conn = UIS.InputBegan:Connect(function(input, gp)
if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
if binding then
binding = false
task.defer(function() anyBinding = false end)
if input.KeyCode == Enum.KeyCode.Escape then
o.CurrentKeybind = "None"
else
o.CurrentKeybind = input.KeyCode.Name
end
btn.Text = o.CurrentKeybind
fire(c.Callback, o.CurrentKeybind)
return
end
if gp or o.CurrentKeybind == "None" then return end
if input.KeyCode.Name == o.CurrentKeybind then
if c.Toggle == true then
o.State = not o.State
fire(c.OnPressed, o.State)
else
fire(c.OnPressed)
end
end
end)
table.insert(W._conns, conn)
function o:Set(v)
o.CurrentKeybind = tostring(v or "None")
btn.Text = o.CurrentKeybind
end
function o:SetContent(t) nameL.Text = tostring(t) end
o.SetTitle = o.SetContent
function o:Destroy()
pcall(function() conn:Disconnect() end)
f:Destroy()
end
register(f, ord, nameL)
setFlag(c, o, "keybind")
return o
end
return T
end
return W
end
return Lib
end
local LOCOPANI_RAY_WINDOW
local LOCOPANI_RAYFIELD
local LOCOPANI_RAY_VISIBLE = true
do
local env = (type(getgenv) == "function" and getgenv()) or _G
if env.LOCOPANI_I18N and type(env.LOCOPANI_I18N.Destroy) == "function" then
pcall(env.LOCOPANI_I18N.Destroy)
end
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local I18N = { Lang = "pt" }
env.LOCOPANI_I18N = I18N
local LANG_FILE = "locopani_lang.dat"
local pickerState = {}
local LANGUAGES = {
{ "pt", "Português (Brasil)" },
{ "en", "English" },
{ "es", "Español" },
{ "fr", "Français" },
{ "de", "Deutsch" },
{ "it", "Italiano" },
{ "ru", "Русский (Russian)" },
{ "ja", "日本語 (Japanese)" },
{ "ko", "한국어 (Korean)" },
{ "zh", "中文 简体 (Chinese)" },
{ "zh-tw", "中文 繁體 (Chinese Traditional)" },
{ "ar", "العربية (Arabic)" },
{ "hi", "हिन्दी (Hindi)" },
{ "tr", "Türkçe" },
{ "id", "Bahasa Indonesia" },
{ "vi", "Tiếng Việt" },
{ "th", "ไทย (Thai)" },
{ "pl", "Polski" },
{ "nl", "Nederlands" },
{ "uk", "Українська (Ukrainian)" },
{ "ro", "Română" },
{ "cs", "Čeština" },
{ "sv", "Svenska" },
{ "el", "Ελληνικά (Greek)" },
{ "hu", "Magyar" },
{ "he", "עברית (Hebrew)" },
{ "fil", "Filipino" },
{ "ms", "Bahasa Melayu" },
{ "da", "Dansk" },
{ "fi", "Suomi" },
{ "no", "Norsk" },
{ "bg", "Български (Bulgarian)" },
{ "hr", "Hrvatski" },
{ "sk", "Slovenčina" },
{ "sr", "Српски (Serbian)" },
{ "bn", "বাংলা (Bengali)" },
{ "fa", "فارسی (Persian)" },
{ "ur", "اردو (Urdu)" },
{ "ca", "Català" },
{ "lt", "Lietuvių" },
{ "lv", "Latviešu" },
{ "et", "Eesti" },
{ "sl", "Slovenščina" },
}
local byCode, byName = {}, {}
for _, l in ipairs(LANGUAGES) do
byCode[l[1]] = l[2]
byName[l[2]] = l[1]
end
I18N.Languages = LANGUAGES
function I18N.GetDisplayName(code) return byCode[code] or byCode.pt end
function I18N.CodeFromDisplay(name) return byName[name] end
function I18N.GetDisplayNames()
local names = {}
for _, l in ipairs(LANGUAGES) do names[#names + 1] = l[2] end
return names
end
local DICT = {}
local function add(src, tr) DICT[src] = tr end
add("Escolha seu idioma", {
en = "Choose your language", es = "Elige tu idioma", fr = "Choisissez votre langue",
de = "Wähle deine Sprache", it = "Scegli la tua lingua", ru = "Выберите язык",
ja = "言語を選択してください", ko = "언어를 선택하세요", zh = "选择您的语言",
tr = "Dilinizi seçin", id = "Pilih bahasa Anda",
})
add("Selecione o idioma do BANANA STORE", {
en = "Select the language for BANANA STORE", es = "Selecciona el idioma de BANANA STORE",
fr = "Sélectionnez la langue de BANANA STORE", de = "Wähle die Sprache für BANANA STORE",
it = "Seleziona la lingua di BANANA STORE", ru = "Выберите язык BANANA STORE",
ja = "BANANA STOREの言語を選択してください", ko = "BANANA STORE 언어를 선택하세요",
zh = "选择 BANANA STORE 的语言", tr = "BANANA STORE için dili seçin",
id = "Pilih bahasa untuk BANANA STORE",
})
add("Continuar", {
en = "Continue", es = "Continuar", fr = "Continuer", de = "Weiter", it = "Continua",
ru = "Продолжить", ja = "続ける", ko = "계속", zh = "继续", tr = "Devam", id = "Lanjutkan",
})
add("Você conseguirá mudar depois nas configurações", {
en = "You will be able to change it later in the settings",
es = "Podrás cambiarlo después en los ajustes",
fr = "Vous pourrez la modifier plus tard dans les paramètres",
de = "Du kannst sie später in den Einstellungen ändern",
it = "Potrai cambiarla più tardi nelle impostazioni",
ru = "Вы сможете изменить его позже в настройках",
ja = "あとで設定から変更できます",
ko = "나중에 설정에서 변경할 수 있습니다",
zh = "您可以稍后在设置中更改",
tr = "Daha sonra ayarlardan değiştirebilirsiniz",
id = "Anda dapat mengubahnya nanti di pengaturan",
})
add("Idioma", {
en = "Language", es = "Idioma", fr = "Langue", de = "Sprache", it = "Lingua",
ru = "Язык", ja = "言語", ko = "언어", zh = "语言", tr = "Dil", id = "Bahasa",
})
add("Idioma alterado.", {
en = "Language changed.", es = "Idioma cambiado.", fr = "Langue modifiée.",
de = "Sprache geändert.", it = "Lingua modificata.", ru = "Язык изменён.",
ja = "言語を変更しました。", ko = "언어가 변경되었습니다.", zh = "语言已更改。",
tr = "Dil değiştirildi.", id = "Bahasa diubah.",
})
add("Acesso ao BANANA STORE", {
en = "BANANA STORE Access", es = "Acceso a BANANA STORE", fr = "Accès à BANANA STORE",
de = "BANANA STORE-Zugang", it = "Accesso a BANANA STORE", ru = "Доступ к BANANA STORE",
ja = "BANANA STOREへのアクセス", ko = "BANANA STORE 접속", zh = "BANANA STORE 访问",
tr = "BANANA STORE Erişimi", id = "Akses BANANA STORE",
})
DICT["Acesso ao LOCOPANI"] = DICT["Acesso ao BANANA STORE"]
add("PEGAR ID ROBLOX", {
en = "GET ROBLOX ID", es = "COPIAR ID DE ROBLOX", fr = "COPIER L'ID ROBLOX",
de = "ROBLOX-ID KOPIEREN", it = "COPIA ID ROBLOX", ru = "СКОПИРОВАТЬ ID ROBLOX",
ja = "ROBLOX IDを取得", ko = "ROBLOX ID 복사", zh = "获取 ROBLOX ID",
tr = "ROBLOX ID'Yİ KOPYALA", id = "SALIN ID ROBLOX",
})
add("ID do Roblox copiado:", {
en = "Roblox ID copied:", es = "ID de Roblox copiado:", fr = "ID Roblox copié :",
de = "Roblox-ID kopiert:", it = "ID Roblox copiato:", ru = "ID Roblox скопирован:",
ja = "ROBLOX IDをコピーしました:", ko = "ROBLOX ID 복사됨:", zh = "已复制 ROBLOX ID：",
tr = "ROBLOX ID kopyalandı:", id = "ID Roblox disalin:",
})
add("Status", {
en = "Status", es = "Estado", fr = "Statut", de = "Status", it = "Stato",
ru = "Статус", ja = "ステータス", ko = "상태", zh = "状态", tr = "Durum", id = "Status",
})
add("Digite sua chave de acesso e clique em Validar key.", {
en = "Enter your access key and click Validate key.",
es = "Escribe tu clave de acceso y haz clic en Validar clave.",
fr = "Saisissez votre clé d'accès et cliquez sur Valider la clé.",
de = "Gib deinen Zugangsschlüssel ein und klicke auf Schlüssel prüfen.",
it = "Inserisci la tua chiave di accesso e clicca su Convalida chiave.",
ru = "Введите ключ доступа и нажмите «Проверить ключ».",
ja = "アクセスキーを入力して「キーを認証」をクリックしてください。",
ko = "액세스 키를 입력하고 키 인증을 클릭하세요.",
zh = "输入您的访问密钥并点击验证密钥。",
tr = "Erişim anahtarınızı girin ve Anahtarı doğrula'ya tıklayın.",
id = "Masukkan kunci akses Anda lalu klik Validasi kunci.",
})
add("Validar key", {
en = "Validate key", es = "Validar clave", fr = "Valider la clé", de = "Schlüssel prüfen",
it = "Convalida chiave", ru = "Проверить ключ", ja = "キーを認証", ko = "키 인증",
zh = "验证密钥", tr = "Anahtarı doğrula", id = "Validasi kunci",
})
add("Digite sua chave de acesso.", {
en = "Enter your access key.", es = "Escribe tu clave de acceso.",
fr = "Saisissez votre clé d'accès.", de = "Gib deinen Zugangsschlüssel ein.",
it = "Inserisci la tua chiave di accesso.", ru = "Введите ключ доступа.",
ja = "アクセスキーを入力してください。", ko = "액세스 키를 입력하세요.",
zh = "请输入您的访问密钥。", tr = "Erişim anahtarınızı girin.",
id = "Masukkan kunci akses Anda.",
})
add("Verificando key no Supabase...", {
en = "Verifying key on Supabase...", es = "Verificando la clave en Supabase...",
fr = "Vérification de la clé sur Supabase...", de = "Schlüssel wird bei Supabase geprüft...",
it = "Verifica della chiave su Supabase...", ru = "Проверка ключа в Supabase...",
ja = "Supabaseでキーを確認中...", ko = "Supabase에서 키 확인 중...",
zh = "正在通过 Supabase 验证密钥...", tr = "Anahtar Supabase'de doğrulanıyor...",
id = "Memverifikasi kunci di Supabase...",
})
add("Chave validada. Iniciando BANANA STORE...", {
en = "Key validated. Starting BANANA STORE...", es = "Clave validada. Iniciando BANANA STORE...",
fr = "Clé validée. Démarrage de BANANA STORE...", de = "Schlüssel bestätigt. BANANA STORE wird gestartet...",
it = "Chiave convalidata. Avvio di BANANA STORE...", ru = "Ключ подтверждён. Запуск BANANA STORE...",
ja = "キーが認証されました。BANANA STOREを起動しています...",
ko = "키가 인증되었습니다. BANANA STORE를 시작합니다...",
zh = "密钥已验证，正在启动 BANANA STORE...", tr = "Anahtar doğrulandı. BANANA STORE başlatılıyor...",
id = "Kunci tervalidasi. Memulai BANANA STORE...",
})
DICT["Chave validada. Iniciando LOCOPANI..."] = DICT["Chave validada. Iniciando BANANA STORE..."]
add("Chave inválida.", {
en = "Invalid key.", es = "Clave inválida.", fr = "Clé invalide.", de = "Ungültiger Schlüssel.",
it = "Chiave non valida.", ru = "Недействительный ключ.", ja = "無効なキーです。",
ko = "잘못된 키입니다.", zh = "密钥无效。", tr = "Geçersiz anahtar.", id = "Kunci tidak valid.",
})
add("Esta chave já pertence a outro jogador.", {
en = "This key already belongs to another player.",
es = "Esta clave ya pertenece a otro jugador.",
fr = "Cette clé appartient déjà à un autre joueur.",
de = "Dieser Schlüssel gehört bereits einem anderen Spieler.",
it = "Questa chiave appartiene già a un altro giocatore.",
ru = "Этот ключ уже принадлежит другому игроку.",
ja = "このキーはすでに別のプレイヤーに登録されています。",
ko = "이 키는 이미 다른 플레이어에게 등록되어 있습니다.",
zh = "此密钥已属于其他玩家。",
tr = "Bu anahtar zaten başka bir oyuncuya ait.",
id = "Kunci ini sudah dimiliki pemain lain.",
})
function I18N.T(src, lang)
src = tostring(src)
lang = lang or I18N.Lang
if lang == "pt" then return src end
local e = DICT[src]
if not e then return src end
return e[lang] or e[string.match(lang, "^(%a+)")] or e.en or src
end
local reverse = nil
function I18N.AddStrings(lang, map)
if type(map) ~= "table" then return end
for src, tr in pairs(map) do
DICT[src] = DICT[src] or {}
DICT[src][lang] = tr
end
reverse = nil
end
local function getSaved()
local isfileFn = env.isfile or isfile
local readfileFn = env.readfile or readfile
if type(isfileFn) ~= "function" or type(readfileFn) ~= "function" then return nil end
local okE, exists = pcall(isfileFn, LANG_FILE)
if not okE or not exists then return nil end
local okR, txt = pcall(readfileFn, LANG_FILE)
if not okR or type(txt) ~= "string" then return nil end
txt = string.lower((string.gsub(txt, "%s+", "")))
if byCode[txt] then return txt end
return nil
end
local function saveLang(code)
local writefileFn = env.writefile or writefile
if type(writefileFn) == "function" then
pcall(writefileFn, LANG_FILE, code)
end
end
local function guessLanguage()
local ok, id = pcall(function()
return game:GetService("LocalizationService").RobloxLocaleId
end)
if ok and type(id) == "string" then
id = string.lower((string.gsub(id, "_", "-")))
if byCode[id] then return id end
local base = string.match(id, "^(%a+)")
if base and byCode[base] then return base end
end
return "pt"
end
local HttpService = game:GetService("HttpService")
local GOOGLE_CODES = { zh = "zh-CN", ["zh-tw"] = "zh-TW", fil = "tl", he = "iw" }
local EXCLUDE = { LOCOPANILanguage = true, LOCOPANILoading = true, LOCOPANIFX = true }
local records = setmetatable({}, { __mode = "k" })
local caches = {}
local queue, queued = {}, {}
local queuedTotal, batchCount = 0, 0
local cacheDirty = {}
local needScan, needRestore, autoStarted = false, false, false
local requestFn = nil
local function getRequest()
if requestFn ~= nil then return requestFn or nil end
local f = env.request or env.http_request or env.httprequest
or (type(request) == "function" and request) or (type(http_request) == "function" and http_request)
or (type(httprequest) == "function" and httprequest) or nil
if type(f) ~= "function" then
for _, c in ipairs({ env.syn, env.http, env.fluxus, syn, http, fluxus }) do
if type(c) == "table" and type(c.request) == "function" then f = c.request break end
end
end
requestFn = (type(f) == "function" and f) or false
return requestFn or nil
end
function I18N.HasHttp() return getRequest() ~= nil end
local function buildReverse()
reverse = {}
for src, e in pairs(DICT) do
reverse[src] = src
for _, tr in pairs(e) do reverse[tr] = src end
end
end
local function cacheFile(lang)
return "locopani_tr_" .. (string.gsub(lang, "[^%w]", "_")) .. ".json"
end
local function getCache(lang)
local c = caches[lang]
if c then return c end
c = {}
caches[lang] = c
local isfileFn = env.isfile or isfile
local readfileFn = env.readfile or readfile
if type(isfileFn) == "function" and type(readfileFn) == "function" then
local ok, exists = pcall(isfileFn, cacheFile(lang))
if ok and exists then
local okR, txt = pcall(readfileFn, cacheFile(lang))
if okR and type(txt) == "string" then
local okJ, data = pcall(function() return HttpService:JSONDecode(txt) end)
if okJ and type(data) == "table" then
for k, v in pairs(data) do
if type(v) == "string" then c[k] = v end
end
end
end
end
end
return c
end
local function saveCache(lang)
local writefileFn = env.writefile or writefile
local c = caches[lang]
if type(writefileFn) ~= "function" or not c then return end
local out = {}
for k, v in pairs(c) do
if type(v) == "string" then out[k] = v end
end
local okJ, txt = pcall(function() return HttpService:JSONEncode(out) end)
if okJ then pcall(writefileFn, cacheFile(lang), txt) end
end
local function googleBatch(tl, strings)
local req = getRequest()
if not req then return nil end
local url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl="
.. tl .. "&dt=t&q=" .. HttpService:UrlEncode(table.concat(strings, "\n"))
local ok, res = pcall(req, { Url = url, Method = "GET" })
if not ok or type(res) ~= "table" then return nil end
local code = tonumber(res.StatusCode or res.Status or 0) or 0
local body = res.Body or res.body
if type(body) ~= "string" or (code ~= 0 and (code < 200 or code >= 300)) then return nil end
local okJ, data = pcall(function() return HttpService:JSONDecode(body) end)
if not okJ or type(data) ~= "table" or type(data[1]) ~= "table" then return nil end
local parts = {}
for _, seg in ipairs(data[1]) do
if type(seg) == "table" and type(seg[1]) == "string" then parts[#parts + 1] = seg[1] end
end
local joined = string.gsub(table.concat(parts), "\n+$", "")
local out = {}
for line in string.gmatch(joined .. "\n", "(.-)\n") do out[#out + 1] = line end
if #out ~= #strings then return nil end
return out
end
local function shouldSkip(s)
if #s < 2 or #s > 400 then return true end
if not string.find(s, "%a") then return true end
if string.find(s, "%d") then return true end
if string.find(s, "\n", 1, true) then return true end
if string.find(s, "<", 1, true) and string.find(s, ">", 1, true) then return true end
if string.find(s, "XXXX", 1, true) then return true end
if string.find(s, "^[%w_]+$") and string.find(s, "_", 1, true) then return true end
return false
end
local function enqueue(lang, s)
local key = lang .. "|" .. s
if queued[key] or queuedTotal > 1500 then return end
queued[key] = true
queuedTotal = queuedTotal + 1
queue[#queue + 1] = { lang = lang, text = s }
end
local function machine(lang, source)
local lead, core, trail = string.match(source, "^(%s*)(.-)(%s*)$")
if core == "" or byName[core] or shouldSkip(core) then return source end
local v = getCache(lang)[core]
if v ~= nil then
if v then return lead .. v .. trail end
return source
end
if not getRequest() then return source end
enqueue(lang, core)
return nil
end
local function lookup(source, lang)
if not reverse then buildReverse() end
local src = reverse[source]
if src then
local e = DICT[src]
local exact = e and e[lang]
if exact then return exact end
if lang == "pt" then return src end
if not getRequest() then return I18N.T(src, lang) end
source = src
end
return machine(lang, source)
end
local function handle(inst, prop, lang)
local cur = inst[prop]
if type(cur) ~= "string" or cur == "" then return end
local rec = records[inst]
if not rec then rec = {}; records[inst] = rec end
local r = rec[prop]
if lang == "pt" then
if not reverse then buildReverse() end
local base = (r and r.shown == cur and r.orig) or cur
local pt = reverse[base] or base
if pt ~= cur then inst[prop] = pt end
rec[prop] = nil
return
end
local source
if r and r.shown ~= nil and r.shown == cur then
source = r.orig
elseif r and r.orig == cur then
source = cur
else
source = cur
r = { orig = cur }
rec[prop] = r
end
local res = lookup(source, lang)
if res ~= nil then
if res ~= cur then inst[prop] = res end
r.shown = res
end
end
local function getRoots()
local roots = {}
pcall(function()
if type(gethui) == "function" then
local h = gethui()
if typeof(h) == "Instance" then roots[#roots + 1] = h end
end
end)
pcall(function() roots[#roots + 1] = game:GetService("CoreGui") end)
pcall(function()
local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
if pg then roots[#roots + 1] = pg end
end)
return roots
end
local function scan()
local lang = I18N.Lang
local n = 0
for _, root in ipairs(getRoots()) do
for _, g in ipairs(root:GetChildren()) do
if g:IsA("ScreenGui") and string.sub(g.Name, 1, 8) == "LOCOPANI" and not EXCLUDE[g.Name] then
for _, inst in ipairs(g:GetDescendants()) do
if inst:IsA("TextLabel") or inst:IsA("TextButton") then
pcall(handle, inst, "Text", lang)
elseif inst:IsA("TextBox") then
pcall(handle, inst, "PlaceholderText", lang)
end
n = n + 1
if n % 250 == 0 then task.wait() end
end
end
end
end
end
local function worker()
while not I18N._dead do
local first = queue[1]
if first and getRequest() and batchCount < 600 then
local lang = first.lang
local batch, chars, i = {}, 0, 1
while queue[i] and #batch < 20 do
local it = queue[i]
if it.lang == lang then
if chars + #it.text > 700 and #batch > 0 then break end
batch[#batch + 1] = it.text
chars = chars + #it.text + 1
table.remove(queue, i)
else
i = i + 1
end
end
batchCount = batchCount + 1
local gl = GOOGLE_CODES[lang] or lang
local res = googleBatch(gl, batch)
if not res then
res = {}
for j, s in ipairs(batch) do
local r1 = googleBatch(gl, { s })
res[j] = (r1 and r1[1]) or false
task.wait(0.1)
end
end
local c = getCache(lang)
for j, s in ipairs(batch) do
c[s] = res[j] or false
queued[lang .. "|" .. s] = nil
end
cacheDirty[lang] = true
needScan = true
task.wait(0.2)
else
for lang in pairs(cacheDirty) do
saveCache(lang)
cacheDirty[lang] = nil
end
task.wait(0.4)
end
end
end
function I18N.StartAuto()
needScan = true
if autoStarted then return end
autoStarted = true
task.spawn(worker)
task.spawn(function()
local last = 0
while not I18N._dead do
if I18N.Lang ~= "pt" or needRestore then
if needScan or needRestore or os.clock() - last > 2.5 then
needScan = false
needRestore = false
pcall(scan)
last = os.clock()
end
end
task.wait(0.4)
end
end)
end
function I18N.SetLanguage(code)
if not byCode[code] then return false end
I18N.Lang = code
saveLang(code)
queue = {}
queued = {}
needRestore = true
I18N.StartAuto()
return true
end
local function parentGui(gui)
pcall(function()
if syn and syn.protect_gui then syn.protect_gui(gui) end
end)
if type(gethui) == "function" then
local ok, hui = pcall(gethui)
if ok and typeof(hui) == "Instance" and pcall(function() gui.Parent = hui end) then
return
end
end
if pcall(function() gui.Parent = game:GetService("CoreGui") end) then return end
gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end
local function corner(obj, radius)
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(0, radius)
c.Parent = obj
return c
end
local function border(obj, color, thickness, transparency)
local s = Instance.new("UIStroke")
s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
s.Color = color
s.Thickness = thickness
s.Transparency = transparency or 0
s.Parent = obj
return s
end
local function cleanupPicker()
if pickerState.fx then
pcall(pickerState.fx.Destroy)
pickerState.fx = nil
end
if pickerState.conn then
pcall(function() pickerState.conn:Disconnect() end)
pickerState.conn = nil
end
if pickerState.gui then
pcall(function() pickerState.gui:Destroy() end)
pickerState.gui = nil
end
if pickerState.blur then
pcall(function() pickerState.blur:Destroy() end)
pickerState.blur = nil
end
end
function I18N.Destroy()
I18N._dead = true
cleanupPicker()
end
function I18N.AttachFX()
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local gui = Instance.new("ScreenGui")
gui.Name = "LOCOPANIFX"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 2147483647
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
parentGui(gui)
local layer = Instance.new("Frame")
layer.Size = UDim2.fromScale(1, 1)
layer.BackgroundTransparency = 1
layer.BorderSizePixel = 0
layer.Active = false
layer.Parent = gui
local function circle(parent, size, color, transparency)
local f = Instance.new("Frame")
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.Size = UDim2.fromOffset(size, size)
f.BackgroundColor3 = color
f.BackgroundTransparency = transparency
f.BorderSizePixel = 0
f.Active = false
f.Parent = parent
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(1, 0)
c.Parent = f
return f
end
local N = 11
local headColor, tailColor = Color3.fromRGB(255, 208, 40), Color3.fromRGB(196, 140, 10)
local blobs = {}
for i = 1, N do
local sz = math.floor(26 - (i - 1) * 1.9)
local f = circle(layer, sz, headColor:Lerp(tailColor, (i - 1) / (N - 1)), 0.05 + i * 0.03)
f.ZIndex = N - i + 1
border(f, Color3.fromRGB(255, 236, 150), 1.5, 0.5)
blobs[i] = { frame = f, x = 0, y = 0, size = sz }
end
local head = blobs[1].frame
local shine = circle(head, 8, Color3.new(1, 1, 1), 0.35)
shine.Position = UDim2.new(0.32, 0, 0.3, 0)
local drops, bubbles = {}, {}
local target = UserInputService:GetMouseLocation()
local hasMouse = UserInputService.MouseEnabled
local lastTouch = -10
local first = true
local inset = 0
pcall(function() inset = GuiService:GetGuiInset().Y end)
local function spawnBubbles(pos)
for _ = 1, 7 do
if #bubbles >= 70 then break end
local sz = math.random(10, 26)
local f = circle(layer, sz, Color3.fromRGB(255, 220, 110), 0.82)
f.ZIndex = 50
local st = border(f, Color3.fromRGB(255, 240, 170), 1.5, 0.25)
local dot = circle(f, math.max(3, sz * 0.22), Color3.new(1, 1, 1), 0.2)
dot.Position = UDim2.new(0.3, 0, 0.28, 0)
bubbles[#bubbles + 1] = {
frame = f, stroke = st, dot = dot, sz = sz,
x = pos.X + math.random(-14, 14), y = pos.Y + math.random(-8, 8),
vx = math.random(-25, 25), vy = -math.random(40, 110),
life = 0, maxLife = 0.9 + math.random() * 0.9, phase = math.random() * 6.28,
}
end
end
local conns = {}
conns[#conns + 1] = UserInputService.InputBegan:Connect(function(input)
local ut = input.UserInputType
if ut == Enum.UserInputType.MouseButton1 then
spawnBubbles(UserInputService:GetMouseLocation())
elseif ut == Enum.UserInputType.Touch then
local p = Vector2.new(input.Position.X, input.Position.Y + inset)
target = p
lastTouch = os.clock()
spawnBubbles(p)
end
end)
conns[#conns + 1] = UserInputService.InputChanged:Connect(function(input)
if input.UserInputType == Enum.UserInputType.Touch then
target = Vector2.new(input.Position.X, input.Position.Y + inset)
lastTouch = os.clock()
end
end)
conns[#conns + 1] = RunService.RenderStepped:Connect(function(dt)
dt = math.min(dt, 0.05)
if hasMouse then
target = UserInputService:GetMouseLocation()
layer.Visible = true
else
layer.Visible = os.clock() - lastTouch < 0.9
end
local h = blobs[1]
if first then
for _, b in ipairs(blobs) do b.x, b.y = target.X, target.Y end
first = false
end
local ox, oy = h.x, h.y
local k = 1 - math.exp(-dt * 30)
h.x = h.x + (target.X - h.x) * k
h.y = h.y + (target.Y - h.y) * k
for i = 2, N do
local p, b = blobs[i - 1], blobs[i]
local kk = 1 - math.exp(-dt * (26 - i * 1.6))
b.x = b.x + (p.x - b.x) * kk
b.y = b.y + (p.y - b.y) * kk
end
for _, b in ipairs(blobs) do
b.frame.Position = UDim2.fromOffset(b.x, b.y)
end
local vx, vy = target.X - h.x, target.Y - h.y
local len = math.sqrt(vx * vx + vy * vy)
local st = math.clamp(len / 50, 0, 0.7)
head.Size = UDim2.fromOffset(26 * (1 + st), 26 * (1 - st * 0.45))
head.Rotation = math.deg(math.atan2(vy, vx))
shine.Rotation = -head.Rotation
local speed = math.sqrt((h.x - ox) ^ 2 + (h.y - oy) ^ 2) / math.max(dt, 0.001)
if speed > 600 and #drops < 14 and math.random() < dt * 14 then
local sz = math.random(4, 8)
local f = circle(layer, sz, Color3.fromRGB(165, 85, 245), 0.1)
f.ZIndex = 1
drops[#drops + 1] = { frame = f, x = h.x, y = h.y, vx = math.random(-30, 30), vy = 0, life = 1 }
end
for i = #drops, 1, -1 do
local d = drops[i]
d.life = d.life - dt * 1.1
d.vy = d.vy + 900 * dt
d.x = d.x + d.vx * dt
d.y = d.y + d.vy * dt
if d.life <= 0 then
d.frame:Destroy()
table.remove(drops, i)
else
d.frame.Position = UDim2.fromOffset(d.x, d.y)
d.frame.BackgroundTransparency = 1 - d.life * 0.9
end
end
for i = #bubbles, 1, -1 do
local b = bubbles[i]
b.life = b.life + dt
local t = b.life / b.maxLife
if t >= 1 then
b.frame:Destroy()
table.remove(bubbles, i)
else
b.x = b.x + b.vx * dt + math.sin(b.life * 5 + b.phase) * 0.6
b.y = b.y + b.vy * dt
local pop = math.clamp((t - 0.82) / 0.18, 0, 1)
local s = b.sz * (1 + 0.25 * t) * (1 + 0.5 * pop)
b.frame.Size = UDim2.fromOffset(s, s)
b.frame.Position = UDim2.fromOffset(b.x, b.y)
b.frame.BackgroundTransparency = 0.82 + 0.18 * pop
b.stroke.Transparency = 0.25 + 0.75 * pop
b.dot.BackgroundTransparency = 0.2 + 0.8 * pop
end
end
end)
local fx = {}
function fx.Destroy()
for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
conns = {}
pcall(function() gui:Destroy() end)
end
return fx
end
function I18N.ShowPicker()
if pickerState.gui then cleanupPicker() end
local selected = guessLanguage()
local confirmed = false
local gui = Instance.new("ScreenGui")
gui.Name = "LOCOPANILanguage"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 2147483646
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
parentGui(gui)
pickerState.gui = gui
pcall(function() pickerState.fx = I18N.AttachFX() end)
pcall(function()
local b = Instance.new("BlurEffect")
b.Size = 0
b.Parent = game:GetService("Lighting")
pickerState.blur = b
TweenService:Create(b, TweenInfo.new(0.5), { Size = 26 }):Play()
end)
local bg = Instance.new("Frame")
bg.Name = "Background"
bg.Size = UDim2.fromScale(1, 1)
bg.BackgroundColor3 = Color3.new(1, 1, 1)
bg.BackgroundTransparency = 1
bg.BorderSizePixel = 0
bg.Active = true
bg.ZIndex = 1
bg.Parent = gui
local bgGrad = Instance.new("UIGradient")
bgGrad.Color = ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(24, 20, 6))
bgGrad.Rotation = 90
bgGrad.Parent = bg
TweenService:Create(bg, TweenInfo.new(0.5), { BackgroundTransparency = 0.15 }):Play()
local stage = Instance.new("Frame")
stage.Name = "Particles"
stage.Size = UDim2.fromScale(1, 1)
stage.BackgroundTransparency = 1
stage.BorderSizePixel = 0
stage.ZIndex = 2
stage.Parent = gui
local sizes = { 2, 2, 3, 3, 3, 4, 4, 5, 6, 7 }
local flakes = {}
for i = 1, 58 do
local sz = sizes[math.random(1, #sizes)]
local fr = Instance.new("Frame")
fr.AnchorPoint = Vector2.new(0.5, 0.5)
fr.Size = UDim2.fromOffset(sz, sz)
fr.BackgroundColor3 = Color3.fromRGB(math.random(205, 255), math.random(165, 215), math.random(15, 60))
fr.BorderSizePixel = 0
fr.Parent = stage
corner(fr, sz)
if sz >= 5 then border(fr, Color3.fromRGB(255, 205, 30), 3, 0.8) end
flakes[i] = {
frame = fr,
x = math.random(),
y = math.random(),
speed = 0.03 + sz * 0.012 + math.random() * 0.05,
drift = 0.004 + math.random() * 0.016,
amp = 0.006 + math.random() * 0.016,
freq = 0.5 + math.random() * 1.4,
phase = math.random() * 6.28,
base = 0.55 - sz * 0.04,
}
end
local W, H = 400, 310
local holder = Instance.new("Frame")
holder.Name = "Holder"
holder.AnchorPoint = Vector2.new(0.5, 0.5)
holder.Position = UDim2.fromScale(0.5, 0.5)
holder.Size = UDim2.fromOffset(W, H)
holder.BackgroundTransparency = 1
holder.BorderSizePixel = 0
holder.ZIndex = 3
holder.Parent = gui
local fit = 1
pcall(function()
local vs = workspace.CurrentCamera.ViewportSize
fit = math.clamp(math.min((vs.X - 24) / W, (vs.Y - 24) / H), 0.5, 1)
end)
local uiScale = Instance.new("UIScale")
uiScale.Scale = fit * 0.8
uiScale.Parent = holder
TweenService:Create(uiScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
{ Scale = fit }):Play()
local glows = {}
for i = 1, 8 do
local g = Instance.new("Frame")
g.AnchorPoint = Vector2.new(0.5, 0.5)
g.Position = UDim2.new(0.5, 0, 0.5, 6)
g.BackgroundColor3 = Color3.fromRGB(255, 205, 30)
g.BackgroundTransparency = 0.9
g.BorderSizePixel = 0
g.ZIndex = 1
g.Parent = holder
corner(g, 22 + i * 7)
g.Size = UDim2.fromOffset(W + i * 16, H + i * 16)
glows[i] = { frame = g, pad = i * 16 }
end
local shadow = Instance.new("Frame")
shadow.AnchorPoint = Vector2.new(0.5, 0.5)
shadow.Position = UDim2.new(0.5, 0, 0.5, 20)
shadow.Size = UDim2.new(1, -10, 1, 0)
shadow.BackgroundColor3 = Color3.new(0, 0, 0)
shadow.BackgroundTransparency = 0.55
shadow.BorderSizePixel = 0
shadow.ZIndex = 2
shadow.Parent = holder
corner(shadow, 22)
local thickness = Instance.new("Frame")
thickness.AnchorPoint = Vector2.new(0.5, 0.5)
thickness.Position = UDim2.new(0.5, 0, 0.5, 10)
thickness.Size = UDim2.new(1, 0, 1, 0)
thickness.BackgroundColor3 = Color3.fromRGB(44, 36, 8)
thickness.BorderSizePixel = 0
thickness.ZIndex = 3
thickness.Parent = holder
corner(thickness, 20)
local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromScale(1, 1)
panel.BackgroundColor3 = Color3.new(1, 1, 1)
panel.BorderSizePixel = 0
panel.ZIndex = 4
panel.Parent = holder
corner(panel, 20)
local panelGrad = Instance.new("UIGradient")
panelGrad.Color = ColorSequence.new(Color3.fromRGB(26, 24, 20), Color3.fromRGB(10, 10, 10))
panelGrad.Rotation = 90
panelGrad.Parent = panel
local panelStroke = border(panel, Color3.new(1, 1, 1), 2, 0)
local strokeGrad = Instance.new("UIGradient")
strokeGrad.Color = ColorSequence.new(Color3.fromRGB(255, 232, 150), Color3.fromRGB(176, 128, 10))
strokeGrad.Rotation = 60
strokeGrad.Parent = panelStroke
local sheen = Instance.new("Frame")
sheen.Position = UDim2.new(0, 4, 0, 4)
sheen.Size = UDim2.new(1, -8, 0.45, 0)
sheen.BackgroundColor3 = Color3.new(1, 1, 1)
sheen.BorderSizePixel = 0
sheen.ZIndex = 1
sheen.Parent = panel
corner(sheen, 17)
local sheenGrad = Instance.new("UIGradient")
sheenGrad.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, 0.82),
NumberSequenceKeypoint.new(1, 1),
})
sheenGrad.Rotation = 90
sheenGrad.Parent = sheen
local title = Instance.new("TextLabel")
title.Position = UDim2.new(0, 24, 0, 20)
title.Size = UDim2.new(1, -48, 0, 28)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.TextColor3 = Color3.fromRGB(246, 246, 246)
title.ZIndex = 3
title.Parent = panel
local titleStroke = Instance.new("UIStroke")
titleStroke.Color = Color3.fromRGB(255, 205, 30)
titleStroke.Thickness = 1
titleStroke.Transparency = 0.5
titleStroke.Parent = title
local sub = Instance.new("TextLabel")
sub.Position = UDim2.new(0, 24, 0, 52)
sub.Size = UDim2.new(1, -48, 0, 18)
sub.BackgroundTransparency = 1
sub.Font = Enum.Font.Gotham
sub.TextSize = 13
sub.TextColor3 = Color3.fromRGB(180, 176, 165)
sub.ZIndex = 3
sub.Parent = panel
local dropBox = Instance.new("Frame")
dropBox.Position = UDim2.new(0, 24, 0, 88)
dropBox.Size = UDim2.new(1, -48, 0, 44)
dropBox.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
dropBox.BorderSizePixel = 0
dropBox.ZIndex = 3
dropBox.Parent = panel
corner(dropBox, 10)
local dropStroke = border(dropBox, Color3.fromRGB(255, 205, 30), 1.5, 0.1)
local dropLabel = Instance.new("TextLabel")
dropLabel.Position = UDim2.new(0, 14, 0, 0)
dropLabel.Size = UDim2.new(1, -48, 1, 0)
dropLabel.BackgroundTransparency = 1
dropLabel.Font = Enum.Font.GothamMedium
dropLabel.TextSize = 15
dropLabel.TextColor3 = Color3.new(1, 1, 1)
dropLabel.TextXAlignment = Enum.TextXAlignment.Left
dropLabel.TextTruncate = Enum.TextTruncate.AtEnd
dropLabel.ZIndex = 4
dropLabel.Parent = dropBox
local arrow = Instance.new("TextLabel")
arrow.AnchorPoint = Vector2.new(0.5, 0.5)
arrow.Position = UDim2.new(1, -22, 0.5, 0)
arrow.Size = UDim2.fromOffset(20, 20)
arrow.BackgroundTransparency = 1
arrow.Font = Enum.Font.GothamBold
arrow.Text = "▼"
arrow.TextSize = 11
arrow.TextColor3 = Color3.fromRGB(255, 205, 30)
arrow.ZIndex = 4
arrow.Parent = dropBox
local dropClick = Instance.new("TextButton")
dropClick.Size = UDim2.fromScale(1, 1)
dropClick.BackgroundTransparency = 1
dropClick.Text = ""
dropClick.ZIndex = 5
dropClick.Parent = dropBox
local LIST_H = 150
local list = Instance.new("ScrollingFrame")
list.Name = "LanguageList"
list.Position = UDim2.new(0, 24, 0, 138)
list.Size = UDim2.new(1, -48, 0, 0)
list.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
list.BorderSizePixel = 0
list.Visible = false
list.ScrollBarThickness = 4
list.ScrollBarImageColor3 = Color3.fromRGB(255, 205, 30)
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.ScrollingDirection = Enum.ScrollingDirection.Y
list.ZIndex = 30
list.Parent = panel
corner(list, 10)
border(list, Color3.fromRGB(255, 205, 30), 1.5, 0.1)
local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 2)
layout.Parent = list
local listPad = Instance.new("UIPadding")
listPad.PaddingTop = UDim.new(0, 6)
listPad.PaddingBottom = UDim.new(0, 6)
listPad.PaddingLeft = UDim.new(0, 6)
listPad.PaddingRight = UDim.new(0, 6)
listPad.Parent = list
local contGlow = Instance.new("Frame")
contGlow.Position = UDim2.new(0, 18, 0, 156)
contGlow.Size = UDim2.new(1, -36, 0, 54)
contGlow.BackgroundColor3 = Color3.fromRGB(255, 205, 30)
contGlow.BackgroundTransparency = 0.8
contGlow.BorderSizePixel = 0
contGlow.ZIndex = 2
contGlow.Parent = panel
corner(contGlow, 16)
local cont = Instance.new("TextButton")
cont.Position = UDim2.new(0, 24, 0, 160)
cont.Size = UDim2.new(1, -48, 0, 46)
cont.BackgroundColor3 = Color3.new(1, 1, 1)
cont.BorderSizePixel = 0
cont.AutoButtonColor = false
cont.Font = Enum.Font.GothamBold
cont.TextSize = 16
cont.TextColor3 = Color3.fromRGB(26, 21, 6)
cont.ZIndex = 3
cont.Parent = panel
corner(cont, 12)
local contGrad = Instance.new("UIGradient")
contGrad.Color = ColorSequence.new(Color3.fromRGB(255, 210, 45), Color3.fromRGB(206, 158, 12))
contGrad.Rotation = 90
contGrad.Parent = cont
local contStroke = border(cont, Color3.fromRGB(255, 242, 190), 1.5, 0.15)
local contScale = Instance.new("UIScale")
contScale.Parent = cont
local note = Instance.new("TextLabel")
note.Position = UDim2.new(0, 24, 0, 232)
note.Size = UDim2.new(1, -48, 0, 40)
note.BackgroundTransparency = 1
note.Font = Enum.Font.Gotham
note.TextSize = 12
note.TextWrapped = true
note.TextYAlignment = Enum.TextYAlignment.Top
note.TextColor3 = Color3.fromRGB(150, 150, 152)
note.ZIndex = 3
note.Parent = panel
local items = {}
local open = false
local function refreshTexts()
title.Text = I18N.T("Escolha seu idioma", selected)
sub.Text = I18N.T("Selecione o idioma do BANANA STORE", selected)
cont.Text = I18N.T("Continuar", selected)
note.Text = I18N.T("Você conseguirá mudar depois nas configurações", selected)
dropLabel.Text = byCode[selected] or selected
end
local function paintItems()
for code, b in pairs(items) do
if code == selected then
b.BackgroundTransparency = 0.15
b.TextColor3 = Color3.new(1, 1, 1)
else
b.BackgroundTransparency = 1
b.TextColor3 = Color3.fromRGB(238, 238, 238)
end
end
end
local function setOpen(v)
open = v
if v then
list.Visible = true
TweenService:Create(list, TweenInfo.new(0.18, Enum.EasingStyle.Quad),
{ Size = UDim2.new(1, -48, 0, LIST_H) }):Play()
pcall(function()
for i, l in ipairs(LANGUAGES) do
if l[1] == selected then
list.CanvasPosition = Vector2.new(0, math.max(0, (i - 1) * 34 - 40))
break
end
end
end)
else
TweenService:Create(list, TweenInfo.new(0.14, Enum.EasingStyle.Quad),
{ Size = UDim2.new(1, -48, 0, 0) }):Play()
task.delay(0.16, function()
if not open and list.Parent then list.Visible = false end
end)
end
TweenService:Create(arrow, TweenInfo.new(0.18), { Rotation = v and 180 or 0 }):Play()
TweenService:Create(dropStroke, TweenInfo.new(0.18), { Transparency = v and 0 or 0.1 }):Play()
end
local function choose(code)
selected = code
paintItems()
refreshTexts()
setOpen(false)
end
for i, l in ipairs(LANGUAGES) do
local code, name = l[1], l[2]
local b = Instance.new("TextButton")
b.Name = code
b.LayoutOrder = i
b.Size = UDim2.new(1, -4, 0, 32)
b.BackgroundColor3 = Color3.fromRGB(56, 47, 14)
b.BackgroundTransparency = 1
b.BorderSizePixel = 0
b.AutoButtonColor = false
b.Font = Enum.Font.Gotham
b.TextSize = 14
b.TextColor3 = Color3.fromRGB(238, 238, 238)
b.TextXAlignment = Enum.TextXAlignment.Left
b.Text = name
b.ZIndex = 31
b.Parent = list
corner(b, 7)
local pad = Instance.new("UIPadding")
pad.PaddingLeft = UDim.new(0, 10)
pad.Parent = b
items[code] = b
b.MouseEnter:Connect(function()
if selected ~= code then
TweenService:Create(b, TweenInfo.new(0.1), { BackgroundTransparency = 0.6 }):Play()
end
end)
b.MouseLeave:Connect(function()
if selected ~= code then
TweenService:Create(b, TweenInfo.new(0.1), { BackgroundTransparency = 1 }):Play()
end
end)
b.MouseButton1Click:Connect(function() choose(code) end)
end
dropClick.MouseButton1Click:Connect(function() setOpen(not open) end)
cont.MouseEnter:Connect(function()
TweenService:Create(contStroke, TweenInfo.new(0.12), { Transparency = 0 }):Play()
TweenService:Create(contGlow, TweenInfo.new(0.12), { BackgroundTransparency = 0.65 }):Play()
end)
cont.MouseLeave:Connect(function()
TweenService:Create(contStroke, TweenInfo.new(0.12), { Transparency = 0.15 }):Play()
TweenService:Create(contGlow, TweenInfo.new(0.12), { BackgroundTransparency = 0.8 }):Play()
end)
cont.MouseButton1Down:Connect(function()
TweenService:Create(contScale, TweenInfo.new(0.08), { Scale = 0.96 }):Play()
end)
cont.MouseButton1Up:Connect(function()
TweenService:Create(contScale, TweenInfo.new(0.08), { Scale = 1 }):Play()
end)
cont.MouseButton1Click:Connect(function() confirmed = true end)
refreshTexts()
paintItems()
local t0 = os.clock()
pickerState.conn = RunService.RenderStepped:Connect(function(dt)
dt = math.min(dt, 0.1)
local t = os.clock() - t0
for _, fl in ipairs(flakes) do
fl.y = fl.y - fl.speed
if fl.y < -0.1 then
fl.y = 1.1
fl.x = math.random()
end
local px = (fl.x + math.sin(t * fl.freq + fl.phase) * fl.amp) * workspace.CurrentCamera.ViewportSize.X
fl.frame.Position = UDim2.fromOffset(px, fl.y * workspace.CurrentCamera.ViewportSize.Y)
end
for i, gl in ipairs(glows) do
local pulse = 0.85 + math.sin(t * 2 + i * 0.4) * 0.05
local sz = 1 + (i * 0.012)
gl.frame.Size = UDim2.fromOffset((W + gl.pad) * sz, (H + gl.pad) * sz)
gl.frame.BackgroundTransparency = pulse
end
end)
task.spawn(function()
while not confirmed and pickerState.gui and pickerState.gui.Parent do
task.wait(0.1)
end
if not pickerState.gui or not pickerState.gui.Parent then return end
if pickerState.blur then
pcall(function() pickerState.blur:Destroy() end)
end
pcall(function() pickerState.fx.Destroy() end)
pcall(function() pickerState.gui:Destroy() end)
I18N.Lang = selected
saveLang(selected)
end)
end
end
end
end
end
end
end