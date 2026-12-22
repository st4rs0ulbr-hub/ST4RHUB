--[[
    ===================================================
                    ST4R HUB  -  v3.6
                Universal Roblox Script
    ===================================================
      - Noclip suave (atravessa andando, sem teleporte)
      - Anti-Void (volta pro último ponto seguro)
      - Chams Style (Strong / Light / Box Only) + Rainbow
      - Anti-Fling, God Mode Blue Aura, Aimbot glue, No-Recoil
    ===================================================
]]

print("[ST4R HUB] starting...")
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local HttpService=game:GetService("HttpService")
local TweenService=game:GetService("TweenService")
local GuiService=game:GetService("GuiService")
local CoreGui=game:GetService("CoreGui")
local Lighting=game:GetService("Lighting")
local Workspace=workspace
local LP=Players.LocalPlayer
local Camera=Workspace.CurrentCamera
local IS_TOUCH=UserInputService.TouchEnabled

local S={
    esp=false,chams=false,chams_style="Strong",box=false,health=false,name=false,line=false,rainbow=false,rainbow_speed=0.6,max_dist=1000,scan_npcs=false,
    aim=false,aim_hold=false,aim_part="Head",fov=160,smooth=0.35,aggressive=false,wall_check=false,no_recoil=false,
    hitbox=false,hitbox_size=9,hitbox_visible=false,hitbox_show_name=false,hitbox_color=Color3.fromRGB(40,80,255),hitbox_transp=0.5,
    team_check=false,
    walk_speed=16,jump_power=50,inf_jump=false,noclip=false,god_mode=false,anti_ragdoll=false,anti_fling=false,anti_void=false,fullbright=false,anti_afk=false,
    lighting_brightness=2,clock_time=14,sound_muted=false
}
local C={accent=Color3.fromRGB(255,215,0),accent2=Color3.fromRGB(255,140,0),star_bg=Color3.fromRGB(238,200,45),neon=Color3.fromRGB(190,255,0),bg=Color3.fromRGB(16,16,22),bg2=Color3.fromRGB(26,26,36),bg3=Color3.fromRGB(38,38,52),text=Color3.fromRGB(240,240,250),sub=Color3.fromRGB(140,140,165),green=Color3.fromRGB(0,255,80),yellow=Color3.fromRGB(255,215,0),red=Color3.fromRGB(255,35,35),white=Color3.fromRGB(255,255,255),black=Color3.fromRGB(10,10,12)}

if _G.__ST4R_CLEANUP then pcall(_G.__ST4R_CLEANUP) end

local CONFIG_FOLDER="ST4R_HUB_Configs"
local HAS_PERSISTENCE=(writefile~=nil and readfile~=nil and listfiles~=nil and isfolder~=nil and makefolder~=nil and isfile~=nil)
local function ensure_folder() if not HAS_PERSISTENCE then return end pcall(function() if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end end) end
local function sanitize(name) return (name:gsub("[^%w_%-%s]","_")) end
local function get_config_list()
    if not HAS_PERSISTENCE then return {} end
    ensure_folder()
    local out={}
    pcall(function() local ok,files=pcall(listfiles,CONFIG_FOLDER) if ok and files then for _,f in ipairs(files) do local name=f:match("([^/\\]+)%.json$") if name then table.insert(out,name) end end end end)
    table.sort(out) return out
end
local function serialize_value(v)
    if typeof(v)=="Color3" then return {__type="Color3",R=v.R,G=v.G,B=v.B}
    elseif type(v)=="table" then local o={} for k,val in pairs(v) do o[k]=serialize_value(val) end return o end
    return v
end
local function deserialize_value(v)
    if type(v)=="table" then
        if v.__type=="Color3" then return Color3.new(v.R or 0,v.G or 0,v.B or 0) end
        local o={} for k,val in pairs(v) do o[k]=deserialize_value(val) end return o
    end
    return v
end

local screen_gui=Instance.new("ScreenGui")
screen_gui.Name="ST4R_HUB_"..tostring(math.random(1000,9999))
screen_gui.ResetOnSpawn=false
screen_gui.IgnoreGuiInset=true
screen_gui.DisplayOrder=2147483647
screen_gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
pcall(function()
    screen_gui.ScreenInsets=Enum.ScreenInsets.None
    screen_gui.SafeAreaCompatibility=Enum.SafeAreaCompatibility.None
end)

local protected=false
local function tryProtect()
    if protected then return true end
    if type(syn)=="table" and type(syn.protect_gui)=="function" then
        local ok=pcall(syn.protect_gui,screen_gui)
        if ok then protected=true print("[ST4R HUB] using syn.protect_gui") return true end
    end
    if type(protect_gui)=="function" then
        local ok=pcall(protect_gui,screen_gui)
        if ok then protected=true print("[ST4R HUB] using protect_gui") return true end
    end
    return false
end
tryProtect()

local function pickParent()
    if type(gethui)=="function" then local ok,hui=pcall(gethui) if ok and hui then return hui,"gethui" end end
    local ok,cg=pcall(function() return CoreGui end)
    if ok and cg then return cg,"CoreGui" end
    return LP:WaitForChild("PlayerGui"),"PlayerGui"
end
local guiParent,guiParentName=pickParent()
screen_gui.Parent=guiParent
print("[ST4R HUB] gui parent:",guiParentName,"| protected:",protected)

local fov_circle=Instance.new("Frame")
fov_circle.AnchorPoint=Vector2.new(0.5,0.5)
fov_circle.Position=UDim2.new(0.5,0,0.5,0)
fov_circle.Size=UDim2.new(0,S.fov*2,0,S.fov*2)
fov_circle.BackgroundTransparency=1
fov_circle.BorderSizePixel=0
fov_circle.Visible=false
fov_circle.Parent=screen_gui
Instance.new("UICorner",fov_circle).CornerRadius=UDim.new(1,0)
local fov_stroke=Instance.new("UIStroke",fov_circle)
fov_stroke.Color=C.white fov_stroke.Thickness=1.5 fov_stroke.Transparency=0.55

local bootLayer=Instance.new("Frame")
bootLayer.Name="BootLayer"
bootLayer.Size=UDim2.new(1,0,1,0)
bootLayer.BackgroundColor3=Color3.fromRGB(0,0,0)
bootLayer.BackgroundTransparency=0
bootLayer.BorderSizePixel=0
bootLayer.ZIndex=500
bootLayer.Parent=screen_gui

local COLS,ROWS=6,6
local puffs={}
for r=0,ROWS-1 do
    for c=0,COLS-1 do
        local puff=Instance.new("Frame")
        local sx=1/COLS*1.8 local sy=1/ROWS*1.8
        puff.Size=UDim2.new(sx,0,sy,0)
        puff.BackgroundColor3=Color3.fromRGB(255,255,255)
        puff.BackgroundTransparency=0
        puff.BorderSizePixel=0
        puff.ZIndex=501
        puff.Parent=bootLayer
        Instance.new("UICorner",puff).CornerRadius=UDim.new(1,0)
        local isLeft=(c<COLS/2)
        local startX=isLeft and -1.6 or 2.6
        local targetX=c/COLS-sx/2+(0.5/COLS)
        local yPos=r/ROWS-sy/2+(0.5/ROWS)
        puff.Position=UDim2.new(startX,0,yPos,0)
        table.insert(puffs,{frame=puff,targetX=targetX,startX=startX,y=yPos})
    end
end

local starGroup=Instance.new("Frame")
starGroup.AnchorPoint=Vector2.new(0.5,0.5)
starGroup.Position=UDim2.new(0.5,0,0.42,0)
starGroup.Size=UDim2.new(0,40,0,40)
starGroup.BackgroundTransparency=1
starGroup.ZIndex=503
starGroup.Parent=bootLayer

local function makeStarLayer(scaleMul,color)
    local s=Instance.new("TextLabel")
    s.AnchorPoint=Vector2.new(0.5,0.5)
    s.Position=UDim2.new(0.5,0,0.5,0)
    s.Size=UDim2.new(scaleMul,0,scaleMul,0)
    s.BackgroundTransparency=1
    s.Text="★"
    s.TextColor3=color
    s.Font=Enum.Font.GothamBlack
    s.TextScaled=true
    s.TextTransparency=1
    s.Parent=starGroup
    return s
end
local starOuter=makeStarLayer(1.55,Color3.fromRGB(255,180,60)) starOuter.ZIndex=1
local starInner=makeStarLayer(1.22,Color3.fromRGB(255,215,90)) starInner.ZIndex=2
local starCore=makeStarLayer(1.00,Color3.fromRGB(255,252,235)) starCore.ZIndex=3

local bootText=Instance.new("TextLabel")
bootText.AnchorPoint=Vector2.new(0.5,0.5)
bootText.Position=UDim2.new(0.5,0,0.78,0)
bootText.Size=UDim2.new(0,420,0,58)
bootText.BackgroundTransparency=1
bootText.Text="ST4R HUB"
bootText.Font=Enum.Font.GothamBlack
bootText.TextSize=46
bootText.TextColor3=Color3.fromRGB(255,245,200)
bootText.TextStrokeColor3=Color3.fromRGB(255,180,60)
bootText.TextStrokeTransparency=0.25
bootText.TextTransparency=1
bootText.ZIndex=504
bootText.Parent=bootLayer
local btGrad=Instance.new("UIGradient")
btGrad.Color=ColorSequence.new(Color3.fromRGB(255,255,220),Color3.fromRGB(255,200,70))
btGrad.Rotation=90
btGrad.Parent=bootText

local toggle_wrap=Instance.new("Frame")
toggle_wrap.Size=UDim2.new(0,62,0,62)
toggle_wrap.Position=UDim2.new(0,18,0.5,-31)
toggle_wrap.BackgroundColor3=C.star_bg
toggle_wrap.BorderSizePixel=0
toggle_wrap.Active=true
toggle_wrap.Visible=false
toggle_wrap.Parent=screen_gui
Instance.new("UICorner",toggle_wrap).CornerRadius=UDim.new(0,16)
local wrap_stroke=Instance.new("UIStroke",toggle_wrap)
wrap_stroke.Color=C.neon wrap_stroke.Thickness=3

local toggle_btn=Instance.new("TextButton")
toggle_btn.Size=UDim2.new(1,0,1,0)
toggle_btn.BackgroundTransparency=1
toggle_btn.Text="★"
toggle_btn.TextColor3=C.white
toggle_btn.Font=Enum.Font.GothamBlack
toggle_btn.TextSize=34
toggle_btn.TextStrokeTransparency=1
toggle_btn.BorderSizePixel=0
toggle_btn.AutoButtonColor=false
toggle_btn.Parent=toggle_wrap

local uiOpen=false
local openUIWithMouse,closeUIWithLock

do
    local dragging=false
    local dragStart=nil
    local startPos=nil
    local moved=false
    toggle_btn.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            dragging=true moved=false dragStart=input.Position startPos=toggle_wrap.Position
            input.Changed:Connect(function()
                if input.UserInputState==Enum.UserInputState.End then dragging=false end
            end)
        end
    end)
    toggle_btn.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
            local delta=input.Position-dragStart
            local thresh=IS_TOUCH and 12 or 4
            if delta.Magnitude>thresh then moved=true end
            if moved then
                toggle_wrap.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
            end
        end
    end)
    toggle_btn.Activated:Connect(function()
        if moved then moved=false return end
        if uiOpen then closeUIWithLock() else openUIWithMouse() end
    end)
end

local main=Instance.new("Frame")
main.Size=UDim2.new(0,460,0,280)
main.Position=UDim2.new(0.5,-230,0.5,-140)
main.BackgroundColor3=Color3.fromRGB(18,18,24)
main.BackgroundTransparency=0.08
main.BorderSizePixel=0
main.ClipsDescendants=true
main.Visible=false
main.Parent=screen_gui
Instance.new("UICorner",main).CornerRadius=UDim.new(0,14)
local main_stroke=Instance.new("UIStroke",main)
main_stroke.Color=C.accent main_stroke.Thickness=1.5 main_stroke.Transparency=0.25

local cloudLayer=Instance.new("Frame")
cloudLayer.Size=UDim2.new(1,0,1,0)
cloudLayer.BackgroundTransparency=1
cloudLayer.ZIndex=0
cloudLayer.Parent=main

local function makeBgCloud(baseW,baseH,transp)
    local cl=Instance.new("Frame")
    cl.BackgroundTransparency=1
    cl.Size=UDim2.new(0,baseW,0,baseH)
    cl.ZIndex=0 cl.Active=false cl.Parent=cloudLayer
    for _,b in ipairs({{w=0.55,h=0.85,x=0.05,y=0.15},{w=0.70,h=1.00,x=0.18,y=0.00},{w=0.55,h=0.80,x=0.45,y=0.20}}) do
        local f=Instance.new("Frame")
        f.Size=UDim2.new(b.w,0,b.h,0)
        f.Position=UDim2.new(b.x,0,b.y,0)
        f.BackgroundColor3=C.white f.BackgroundTransparency=transp
        f.BorderSizePixel=0 f.ZIndex=0 f.Active=false f.Parent=cl
        Instance.new("UICorner",f).CornerRadius=UDim.new(1,0)
    end
    return cl
end
for _,spec in ipairs({{w=130,h=38,y=0.05,dur=22,sx=-0.3,ex=1.1,t=0.88},{w=170,h=48,y=0.32,dur=28,sx=1.1,ex=-0.35,t=0.90},{w=100,h=30,y=0.62,dur=18,sx=-0.25,ex=1.15,t=0.87},{w=140,h=40,y=0.82,dur=26,sx=1.15,ex=-0.3,t=0.91}}) do
    local cl=makeBgCloud(spec.w,spec.h,spec.t)
    cl.Position=UDim2.new(spec.sx,0,spec.y,0)
    TweenService:Create(cl,TweenInfo.new(spec.dur,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Position=UDim2.new(spec.ex,0,spec.y,0)}):Play()
end

local header=Instance.new("Frame")
header.Size=UDim2.new(1,0,0,34)
header.BackgroundTransparency=1 header.ZIndex=2 header.Parent=main
local title=Instance.new("TextLabel")
title.Size=UDim2.new(0,150,1,0) title.Position=UDim2.new(0,14,0,0)
title.BackgroundTransparency=1
title.Text="★ ST4R HUB"
title.Font=Enum.Font.GothamBlack title.TextSize=15
title.TextColor3=C.white title.TextStrokeColor3=C.accent2
title.TextStrokeTransparency=0.65
title.TextXAlignment=Enum.TextXAlignment.Left title.ZIndex=3 title.Parent=header
local title_grad=Instance.new("UIGradient")
title_grad.Color=ColorSequence.new(C.accent,C.accent2) title_grad.Parent=title

local ver_lbl=Instance.new("TextLabel")
ver_lbl.Size=UDim2.new(0,100,1,0) ver_lbl.Position=UDim2.new(0,150,0,0)
ver_lbl.BackgroundTransparency=1
ver_lbl.Text="v3.6  •  overlay"
ver_lbl.TextColor3=C.sub ver_lbl.Font=Enum.Font.Gotham
ver_lbl.TextSize=10 ver_lbl.TextXAlignment=Enum.TextXAlignment.Left
ver_lbl.ZIndex=3 ver_lbl.Parent=header

local close_btn=Instance.new("TextButton")
close_btn.Size=UDim2.new(0,26,0,26) close_btn.Position=UDim2.new(1,-36,0.5,-13)
close_btn.BackgroundColor3=C.bg2 close_btn.Text="✕"
close_btn.TextColor3=C.text close_btn.Font=Enum.Font.GothamBold
close_btn.TextSize=12 close_btn.BorderSizePixel=0 close_btn.AutoButtonColor=false
close_btn.ZIndex=3 close_btn.Parent=header
Instance.new("UICorner",close_btn).CornerRadius=UDim.new(0,7)

do
    local dragging,dragInput,dragStart,startPos
    title.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            dragging=true dragStart=input.Position startPos=main.Position
            input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then dragging=false end end)
        end
    end)
    title.InputChanged:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then dragInput=input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input==dragInput and dragging then local d=input.Position-dragStart main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y) end
    end)
end

local sep=Instance.new("Frame")
sep.Size=UDim2.new(1,-28,0,1) sep.Position=UDim2.new(0,14,0,34)
sep.BackgroundColor3=C.bg3 sep.BackgroundTransparency=0.4
sep.BorderSizePixel=0 sep.ZIndex=2 sep.Parent=main

local sidebar=Instance.new("Frame")
sidebar.Size=UDim2.new(0,110,1,-70) sidebar.Position=UDim2.new(0,12,0,46)
sidebar.BackgroundTransparency=1 sidebar.ZIndex=2 sidebar.Parent=main
local sideList=Instance.new("UIListLayout")
sideList.SortOrder=Enum.SortOrder.LayoutOrder
sideList.Padding=UDim.new(0,4) sideList.Parent=sidebar

local contentArea=Instance.new("Frame")
contentArea.Size=UDim2.new(1,-146,1,-70) contentArea.Position=UDim2.new(0,134,0,46)
contentArea.BackgroundColor3=Color3.fromRGB(22,22,30) contentArea.BackgroundTransparency=0.35
contentArea.BorderSizePixel=0 contentArea.ZIndex=2 contentArea.Parent=main
Instance.new("UICorner",contentArea).CornerRadius=UDim.new(0,10)
local cs=Instance.new("UIStroke",contentArea)
cs.Color=Color3.fromRGB(255,240,200) cs.Thickness=1.2 cs.Transparency=0.6

local function makePage()
    local sc=Instance.new("ScrollingFrame")
    sc.Size=UDim2.new(1,-12,1,-12) sc.Position=UDim2.new(0,6,0,6)
    sc.BackgroundTransparency=1 sc.BorderSizePixel=0
    sc.ScrollBarThickness=3 sc.ScrollBarImageColor3=C.accent
    sc.CanvasSize=UDim2.new(0,0,0,0) sc.AutomaticCanvasSize=Enum.AutomaticSize.Y
    sc.ZIndex=3 sc.Parent=contentArea
    local list=Instance.new("UIListLayout")
    list.SortOrder=Enum.SortOrder.LayoutOrder
    list.Padding=UDim.new(0,5) list.Parent=sc
    return sc
end

local function makeTab(idx,icoTxt,lblTxt)
    local b=Instance.new("TextButton")
    b.Size=UDim2.new(1,0,0,34) b.BackgroundColor3=C.bg2
    b.BackgroundTransparency=0.3 b.AutoButtonColor=false b.Text=""
    b.BorderSizePixel=0 b.LayoutOrder=idx b.ZIndex=3 b.Parent=sidebar
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    local ico=Instance.new("TextLabel")
    ico.Size=UDim2.new(0,22,1,0) ico.Position=UDim2.new(0,8,0,0)
    ico.BackgroundTransparency=1 ico.Text=icoTxt
    ico.Font=Enum.Font.GothamBold ico.TextSize=14 ico.TextColor3=C.sub
    ico.ZIndex=4 ico.Parent=b
    local lbl=Instance.new("TextLabel")
    lbl.Size=UDim2.new(1,-36,1,0) lbl.Position=UDim2.new(0,32,0,0)
    lbl.BackgroundTransparency=1 lbl.Text=lblTxt
    lbl.Font=Enum.Font.GothamBold lbl.TextSize=11 lbl.TextColor3=C.sub
    lbl.TextXAlignment=Enum.TextXAlignment.Left lbl.ZIndex=4 lbl.Parent=b
    return b,ico,lbl
end

local aimPage=makePage()
local espPage=makePage()
local playerPage=makePage()
local worldPage=makePage()
local settingsPage=makePage()
espPage.Visible=false
playerPage.Visible=false
worldPage.Visible=false
settingsPage.Visible=false

local btnAim,icoAim,lblAim=makeTab(1,"✦","AIM")
local btnEsp,icoEsp,lblEsp=makeTab(2,"◈","ESP")
local btnPlayer,icoPlayer,lblPlayer=makeTab(3,"➤","PLAYER")
local btnWorld,icoWorld,lblWorld=makeTab(4,"🌐","WORLD")
local btnSet,icoSet,lblSet=makeTab(5,"⚙","SETTINGS")

local pageList={aimPage,espPage,playerPage,worldPage,settingsPage}
local tabList={{btnAim,icoAim,lblAim},{btnEsp,icoEsp,lblEsp},{btnPlayer,icoPlayer,lblPlayer},{btnWorld,icoWorld,lblWorld},{btnSet,icoSet,lblSet}}
local function selectPage(idx)
    for i,pg in ipairs(pageList) do pg.Visible=(i==idx) end
    for i,data in ipairs(tabList) do
        local on=i==idx
        data[1].BackgroundTransparency=on and 0 or 0.3
        data[1].BackgroundColor3=on and C.accent or C.bg2
        data[2].TextColor3=on and C.black or C.sub
        data[3].TextColor3=on and C.black or C.sub
    end
end
btnAim.MouseButton1Click:Connect(function() selectPage(1) end)
btnEsp.MouseButton1Click:Connect(function() selectPage(2) end)
btnPlayer.MouseButton1Click:Connect(function() selectPage(3) end)
btnWorld.MouseButton1Click:Connect(function() selectPage(4) end)
btnSet.MouseButton1Click:Connect(function() selectPage(5) end)
selectPage(1)

local refreshers={}
local function refresh_all_widgets() for _,f in ipairs(refreshers) do pcall(f) end end

local function addSection(parent,order,txt)
    local f=Instance.new("Frame")
    f.Size=UDim2.new(1,-6,0,22) f.BackgroundTransparency=1
    f.LayoutOrder=order f.ZIndex=4 f.Parent=parent
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,0,1,0) l.Position=UDim2.new(0,4,0,0)
    l.BackgroundTransparency=1
    l.Text="✧ "..txt
    l.TextColor3=C.accent l.Font=Enum.Font.GothamBlack
    l.TextSize=11 l.TextXAlignment=Enum.TextXAlignment.Left
    l.ZIndex=5 l.Parent=f
end

local function buildRow(parent,order,label)
    local f=Instance.new("Frame")
    f.Size=UDim2.new(1,-6,0,32)
    f.BackgroundColor3=C.bg2 f.BackgroundTransparency=0.2
    f.BorderSizePixel=0 f.LayoutOrder=order f.ZIndex=4 f.Parent=parent
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,7)
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,-60,1,0) l.Position=UDim2.new(0,10,0,0)
    l.BackgroundTransparency=1 l.Text=label
    l.TextColor3=C.text l.Font=Enum.Font.Gotham
    l.TextSize=12 l.TextXAlignment=Enum.TextXAlignment.Left
    l.ZIndex=5 l.Parent=f
    return f
end

local function addToggle(parent,order,label,getter,setter)
    local f=buildRow(parent,order,label)
    local pill=Instance.new("TextButton")
    pill.Size=UDim2.new(0,36,0,18) pill.Position=UDim2.new(1,-44,0.5,-9)
    pill.Text="" pill.BorderSizePixel=0 pill.AutoButtonColor=false
    pill.ZIndex=5 pill.Parent=f
    Instance.new("UICorner",pill).CornerRadius=UDim.new(1,0)
    local knob=Instance.new("Frame")
    knob.Size=UDim2.new(0,14,0,14)
    knob.BackgroundColor3=C.white knob.BorderSizePixel=0
    knob.ZIndex=6 knob.Parent=pill
    Instance.new("UICorner",knob).CornerRadius=UDim.new(1,0)
    local function refresh()
        local on=getter()
        pill.BackgroundColor3=on and C.accent or C.bg3
        knob.Position=on and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7)
    end
    refresh() table.insert(refreshers,refresh)
    pill.MouseButton1Click:Connect(function() setter(not getter()) refresh() end)
end

local function addDropdown(parent,order,label,options,getter,setter)
    local f=Instance.new("Frame")
    f.Size=UDim2.new(1,-6,0,32)
    f.BackgroundColor3=C.bg2 f.BackgroundTransparency=0.2
    f.BorderSizePixel=0 f.LayoutOrder=order f.ZIndex=4 f.Parent=parent
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,7)
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,-60,0,32) l.Position=UDim2.new(0,10,0,0)
    l.BackgroundTransparency=1 l.Text=label
    l.TextColor3=C.text l.Font=Enum.Font.Gotham
    l.TextSize=12 l.TextXAlignment=Enum.TextXAlignment.Left
    l.ZIndex=5 l.Parent=f
    local cur=Instance.new("TextLabel")
    cur.Size=UDim2.new(0,70,0,32) cur.Position=UDim2.new(1,-94,0,0)
    cur.BackgroundTransparency=1 cur.Text=getter()
    cur.TextColor3=C.accent cur.Font=Enum.Font.GothamBold
    cur.TextSize=11 cur.TextXAlignment=Enum.TextXAlignment.Right
    cur.ZIndex=5 cur.Parent=f
    local arrow=Instance.new("TextButton")
    arrow.Size=UDim2.new(0,20,0,32) arrow.Position=UDim2.new(1,-22,0,0)
    arrow.BackgroundTransparency=1 arrow.Text="▼"
    arrow.TextColor3=C.sub arrow.Font=Enum.Font.GothamBold
    arrow.TextSize=11 arrow.BorderSizePixel=0 arrow.AutoButtonColor=false
    arrow.ZIndex=6 arrow.Parent=f
    local list=Instance.new("Frame")
    list.Size=UDim2.new(1,0,0,0)
    list.Position=UDim2.new(0,0,0,32)
    list.BackgroundColor3=C.bg3 list.BorderSizePixel=0
    list.Visible=false list.ZIndex=20 list.Parent=f
    Instance.new("UICorner",list).CornerRadius=UDim.new(0,6)
    local llist=Instance.new("UIListLayout")
    llist.SortOrder=Enum.SortOrder.LayoutOrder
    llist.Padding=UDim.new(0,2) llist.Parent=list
    local ysize=0
    for i,opt in ipairs(options) do
        local b=Instance.new("TextButton")
        b.Size=UDim2.new(1,0,0,26) b.BackgroundColor3=C.bg2 b.BorderSizePixel=0
        b.Text="  "..opt b.TextColor3=C.text b.Font=Enum.Font.Gotham
        b.TextSize=11 b.TextXAlignment=Enum.TextXAlignment.Left
        b.AutoButtonColor=false b.LayoutOrder=i b.ZIndex=21 b.Parent=list
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,4)
        b.MouseButton1Click:Connect(function()
            setter(opt) cur.Text=opt list.Visible=false arrow.Text="▼"
            f.Size=UDim2.new(1,-6,0,32)
        end)
        ysize+=28
    end
    list.Size=UDim2.new(1,0,0,ysize+4)
    arrow.MouseButton1Click:Connect(function()
        list.Visible=not list.Visible
        if list.Visible then
            f.Size=UDim2.new(1,-6,0,32+ysize+8)
            arrow.Text="▲"
        else
            f.Size=UDim2.new(1,-6,0,32)
            arrow.Text="▼"
        end
    end)
    table.insert(refreshers,function() cur.Text=getter() end)
end

local function addSlider(parent,order,label,minV,maxV,initV,isInt,getter,setter)
    local f=Instance.new("Frame")
    f.Size=UDim2.new(1,-6,0,44)
    f.BackgroundColor3=C.bg2 f.BackgroundTransparency=0.2
    f.BorderSizePixel=0 f.LayoutOrder=order f.ZIndex=4 f.Parent=parent
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,7)
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,-64,0,18) l.Position=UDim2.new(0,10,0,3)
    l.BackgroundTransparency=1 l.Text=label
    l.TextColor3=C.text l.Font=Enum.Font.Gotham
    l.TextSize=12 l.TextXAlignment=Enum.TextXAlignment.Left
    l.ZIndex=5 l.Parent=f
    local valLbl=Instance.new("TextLabel")
    valLbl.Size=UDim2.new(0,56,0,18) valLbl.Position=UDim2.new(1,-66,0,3)
    valLbl.BackgroundTransparency=1 valLbl.TextColor3=C.accent
    valLbl.Font=Enum.Font.GothamBold valLbl.TextSize=11
    valLbl.TextXAlignment=Enum.TextXAlignment.Right
    valLbl.ZIndex=5 valLbl.Parent=f
    local track=Instance.new("Frame")
    track.Size=UDim2.new(1,-20,0,5) track.Position=UDim2.new(0,10,0,28)
    track.BackgroundColor3=C.bg3 track.BorderSizePixel=0
    track.ZIndex=5 track.Parent=f
    Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)
    local fill=Instance.new("Frame")
    fill.BackgroundColor3=C.accent fill.BorderSizePixel=0
    fill.ZIndex=6 fill.Parent=track
    Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
    local handle=Instance.new("Frame")
    handle.Size=UDim2.new(0,12,0,12) handle.AnchorPoint=Vector2.new(0.5,0.5)
    handle.BackgroundColor3=C.white handle.BorderSizePixel=0
    handle.ZIndex=7 handle.Parent=track
    Instance.new("UICorner",handle).CornerRadius=UDim.new(1,0)
    local value=initV
    local function applyVisual()
        local pct=math.clamp((value-minV)/(maxV-minV),0,1)
        fill.Size=UDim2.new(pct,0,1,0)
        handle.Position=UDim2.new(pct,0,0.5,0)
        valLbl.Text=isInt and tostring(math.floor(value)) or string.format("%.2f",value)
    end
    local function apply() applyVisual() setter(value) end
    local function refreshFromState()
        local cur=getter()
        if cur~=value then value=cur applyVisual() setter(value) end
    end
    table.insert(refreshers,refreshFromState)
    local dragging=false
    local function setFromX(absX)
        local tx=track.AbsolutePosition.X
        local tw=track.AbsoluteSize.X
        local pct=math.clamp((absX-tx)/tw,0,1)
        value=minV+pct*(maxV-minV)
        if isInt then value=math.floor(value+0.5) end
        apply()
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            dragging=true setFromX(input.Position.X)
            input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then dragging=false end end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then setFromX(input.Position.X) end
    end)
    apply()
end

local function addTextBox(parent,order,placeholder,defaultText)
    local f=Instance.new("Frame")
    f.Size=UDim2.new(1,-6,0,34)
    f.BackgroundColor3=C.bg2 f.BackgroundTransparency=0.2
    f.BorderSizePixel=0 f.LayoutOrder=order f.ZIndex=4 f.Parent=parent
    Instance.new("UICorner",f).CornerRadius=UDim.new(0,7)
    local tb=Instance.new("TextBox")
    tb.Size=UDim2.new(1,-12,1,-8) tb.Position=UDim2.new(0,6,0,4)
    tb.BackgroundColor3=C.bg3 tb.BackgroundTransparency=0.3 tb.BorderSizePixel=0
    tb.Text=defaultText or "" tb.PlaceholderText=placeholder or ""
    tb.PlaceholderColor3=C.sub tb.TextColor3=C.text
    tb.Font=Enum.Font.Gotham tb.TextSize=12
    tb.TextXAlignment=Enum.TextXAlignment.Left
    tb.ClearTextOnFocus=false
    tb.ZIndex=5 tb.Parent=f
    Instance.new("UICorner",tb).CornerRadius=UDim.new(0,5)
    return tb
end

local function addButton(parent,order,label,cb,bg,tc)
    local b=Instance.new("TextButton")
    b.Size=UDim2.new(1,-6,0,30)
    b.BackgroundColor3=bg or C.accent b.BorderSizePixel=0
    b.Text=label b.TextColor3=tc or C.black
    b.Font=Enum.Font.GothamBold b.TextSize=11
    b.AutoButtonColor=false
    b.LayoutOrder=order b.ZIndex=5 b.Parent=parent
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,7)
    b.MouseButton1Click:Connect(cb)
    return b
end

-- AIM PAGE
addSection(aimPage,1,"COMBAT")
addToggle(aimPage,2,"Aimbot",function() return S.aim end,function(v) S.aim=v end)
addToggle(aimPage,3,"Aggressive",function() return S.aggressive end,function(v) S.aggressive=v end)
addToggle(aimPage,4,"No-Recoil",function() return S.no_recoil end,function(v) S.no_recoil=v end)
addToggle(aimPage,5,"Wall Check",function() return S.wall_check end,function(v) S.wall_check=v end)
addSlider(aimPage,6,"FOV",40,400,S.fov,true,function() return S.fov end,function(v) S.fov=v local sz=v*2 fov_circle.Size=UDim2.new(0,sz,0,sz) end)
addSlider(aimPage,7,"Smooth",0.05,1.0,S.smooth,false,function() return S.smooth end,function(v) S.smooth=v end)
addSection(aimPage,8,"HITBOX")
addToggle(aimPage,9,"Hitbox Expander",function() return S.hitbox end,function(v) S.hitbox=v end)
addToggle(aimPage,10,"Hitbox Visible",function() return S.hitbox_visible end,function(v) S.hitbox_visible=v end)
addToggle(aimPage,11,"Hitbox Name",function() return S.hitbox_show_name end,function(v) S.hitbox_show_name=v end)
addSlider(aimPage,12,"Hitbox Size",2,25,S.hitbox_size,true,function() return S.hitbox_size end,function(v) S.hitbox_size=v end)
addSlider(aimPage,13,"Hitbox Transp",0.0,0.9,S.hitbox_transp,false,function() return S.hitbox_transp end,function(v) S.hitbox_transp=v end)
addSection(aimPage,14,"PLAYER")
addToggle(aimPage,15,"Hold Right Click",function() return S.aim_hold end,function(v) S.aim_hold=v end)
addToggle(aimPage,16,"Team Check",function() return S.team_check end,function(v) S.team_check=v end)
addSlider(aimPage,17,"Max Distance",200,2000,S.max_dist,true,function() return S.max_dist end,function(v) S.max_dist=v end)

-- ESP PAGE
addSection(espPage,1,"VISUAL")
addToggle(espPage,2,"ESP Master",function() return S.esp end,function(v) S.esp=v end)
addToggle(espPage,3,"Chams",function() return S.chams end,function(v) S.chams=v end)
addDropdown(espPage,4,"Chams Style",{"Strong","Light","Box Only"},function() return S.chams_style end,function(v) S.chams_style=v end)
addToggle(espPage,5,"Box",function() return S.box end,function(v) S.box=v end)
addToggle(espPage,6,"Health Bar",function() return S.health end,function(v) S.health=v end)
addToggle(espPage,7,"Snapline",function() return S.line end,function(v) S.line=v end)
addSection(espPage,8,"TEAM & CORES")
addToggle(espPage,9,"Name + Dist",function() return S.name end,function(v) S.name=v end)
addToggle(espPage,10,"Rainbow",function() return S.rainbow end,function(v) S.rainbow=v end)
addToggle(espPage,11,"NPC / Mobs",function() return S.scan_npcs end,function(v) S.scan_npcs=v end)
addSlider(espPage,12,"Rainbow Speed",0.1,2.0,S.rainbow_speed,false,function() return S.rainbow_speed end,function(v) S.rainbow_speed=v end)

-- PLAYER PAGE
addSection(playerPage,1,"MOVEMENT")
addSlider(playerPage,2,"WalkSpeed",16,300,S.walk_speed,true,function() return S.walk_speed end,function(v) S.walk_speed=v end)
addSlider(playerPage,3,"JumpPower",50,500,S.jump_power,true,function() return S.jump_power end,function(v) S.jump_power=v end)
addToggle(playerPage,4,"Infinite Jump",function() return S.inf_jump end,function(v) S.inf_jump=v end)
addToggle(playerPage,5,"Noclip",function() return S.noclip end,function(v) S.noclip=v end)
addSection(playerPage,6,"DEFENSE")
addToggle(playerPage,7,"God Mode",function() return S.god_mode end,function(v) S.god_mode=v end)
addToggle(playerPage,8,"Anti-Ragdoll",function() return S.anti_ragdoll end,function(v) S.anti_ragdoll=v end)
addToggle(playerPage,9,"Anti-Fling",function() return S.anti_fling end,function(v) S.anti_fling=v end)
addToggle(playerPage,10,"Anti-Void",function() return S.anti_void end,function(v) S.anti_void=v end)
addSection(playerPage,11,"UTILITY")
addToggle(playerPage,12,"Fullbright",function() return S.fullbright end,function(v) S.fullbright=v end)
addToggle(playerPage,13,"Anti-AFK",function() return S.anti_afk end,function(v) S.anti_afk=v end)
addButton(playerPage,14,"RESET PLAYER",function()
    S.walk_speed=16 S.jump_power=50 S.inf_jump=false S.noclip=false S.god_mode=false S.anti_ragdoll=false S.anti_fling=false S.anti_void=false
    local ch=LP.Character
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed=16 hum.JumpPower=50 hum.UseJumpPower=true hum.MaxHealth=100 hum.Health=100 end
    refresh_all_widgets()
end,C.accent,C.black)

-- WORLD PAGE
local worldInfoLabel
addSection(worldPage,1,"SERVER INFO")
worldInfoLabel=Instance.new("TextLabel")
worldInfoLabel.Size=UDim2.new(1,-6,0,44) worldInfoLabel.BackgroundColor3=C.bg2 worldInfoLabel.BackgroundTransparency=0.2
worldInfoLabel.BorderSizePixel=0 worldInfoLabel.LayoutOrder=2 worldInfoLabel.ZIndex=5 worldInfoLabel.Parent=worldPage
Instance.new("UICorner",worldInfoLabel).CornerRadius=UDim.new(0,7)
worldInfoLabel.Text="Players: -- | Ping: --"
worldInfoLabel.TextColor3=C.text worldInfoLabel.Font=Enum.Font.GothamBold worldInfoLabel.TextSize=11
worldInfoLabel.TextXAlignment=Enum.TextXAlignment.Center
addSection(worldPage,3,"LIGHTING")
addSlider(worldPage,4,"Brightness",0,5,S.lighting_brightness,false,function() return S.lighting_brightness end,function(v) S.lighting_brightness=v Lighting.Brightness=v end)
addSlider(worldPage,5,"ClockTime",0,24,S.clock_time,true,function() return S.clock_time end,function(v) S.clock_time=v Lighting.ClockTime=v end)
addSection(worldPage,6,"SOUND")
addToggle(worldPage,7,"Mute All Sounds",function() return S.sound_muted end,function(v)
    S.sound_muted=v
    pcall(function() game:GetService("SoundService").Volume=v and 0 or 1 end)
end)
addButton(worldPage,8,"REJOIN SERVER",function()
    pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId,LP) end)
end,C.neon,C.black)

-- SETTINGS PAGE
local selectedConfig,statusLabel,configListFrame=nil,nil,nil
local function showStatus(lbl,msg,col)
    lbl.Text=msg lbl.TextColor3=col or C.sub
    task.delay(2.5,function() if lbl and lbl.Parent then lbl.Text="" end end)
end
local function refresh_config_list_ui()
    if not configListFrame then return end
    for _,ch in ipairs(configListFrame:GetChildren()) do
        if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
    end
    local list=get_config_list()
    if #list==0 then
        local e=Instance.new("TextLabel")
        e.Size=UDim2.new(1,0,0,22) e.BackgroundTransparency=1
        e.Text="  (no saved configurations)"
        e.TextColor3=C.sub e.Font=Enum.Font.Gotham e.TextSize=11
        e.TextXAlignment=Enum.TextXAlignment.Left
        e.LayoutOrder=1 e.ZIndex=5 e.Parent=configListFrame
        return
    end
    for i,name in ipairs(list) do
        local b=Instance.new("TextButton")
        b.Size=UDim2.new(1,0,0,26)
        b.BackgroundColor3=C.bg2 b.BackgroundTransparency=0.15 b.BorderSizePixel=0
        b.Text="  "..name b.TextColor3=C.text
        b.Font=Enum.Font.Gotham b.TextSize=11
        b.TextXAlignment=Enum.TextXAlignment.Left b.AutoButtonColor=false
        b.LayoutOrder=i b.ZIndex=5 b.Parent=configListFrame
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,6)
        if selectedConfig==name then b.BackgroundColor3=C.accent b.TextColor3=C.black end
        b.MouseButton1Click:Connect(function()
            selectedConfig=name
            for _,ch in ipairs(configListFrame:GetChildren()) do
                if ch:IsA("TextButton") then
                    if ch==b then ch.BackgroundColor3=C.accent ch.TextColor3=C.black
                    else ch.BackgroundColor3=C.bg2 ch.TextColor3=C.text end
                end
            end
        end)
    end
end
local function save_config(name)
    if not HAS_PERSISTENCE then return false,"Executor has no file access" end
    if not name or name=="" then return false,"Enter a configuration name" end
    local sn=sanitize(name)
    if sn=="" then return false,"Invalid name" end
    ensure_folder()
    local data={}
    for k,v in pairs(S) do if type(v)~="function" then data[k]=serialize_value(v) end end
    local ok,enc=pcall(function() return HttpService:JSONEncode(data) end)
    if not ok then return false,"Failed to encode" end
    local ok2=pcall(writefile,CONFIG_FOLDER.."/"..sn..".json",enc)
    if not ok2 then return false,"Failed to write file" end
    return true,sn
end
local function load_config(name)
    if not HAS_PERSISTENCE then return false,"Executor has no file access" end
    if not name or name=="" then return false,"No configuration selected" end
    local path=CONFIG_FOLDER.."/"..sanitize(name)..".json"
    if not isfile(path) then return false,"File not found" end
    local ok,content=pcall(readfile,path)
    if not ok then return false,"Failed to read file" end
    local ok2,data=pcall(function() return HttpService:JSONDecode(content) end)
    if not ok2 then return false,"Corrupted file" end
    for k,v in pairs(data) do if S[k]~=nil then S[k]=deserialize_value(v) end end
    refresh_all_widgets()
    fov_circle.Size=UDim2.new(0,S.fov*2,0,S.fov*2)
    fov_circle.Visible=S.aim
    return true,"Loaded!"
end
local function delete_config(name)
    if not HAS_PERSISTENCE then return false,"Executor has no file access" end
    if not name or name=="" then return false,"No configuration selected" end
    local path=CONFIG_FOLDER.."/"..sanitize(name)..".json"
    local del=delfile or deletefile
    if not del then return false,"Delete not supported" end
    if not isfile(path) then return false,"File not found" end
    local ok=pcall(del,path)
    if not ok then return false,"Failed to delete" end
    return true,"Deleted!"
end

addSection(settingsPage,1,"CONFIGURATION")
local configNameInput=addTextBox(settingsPage,2,"Configuration Name","")
addButton(settingsPage,3,"SAVE CONFIGURATION",function()
    local ok,res=save_config(configNameInput.Text)
    if ok then selectedConfig=res refresh_config_list_ui() showStatus(statusLabel,"Saved as: "..res,C.green)
    else showStatus(statusLabel,res,C.red) end
end,C.accent,C.black)

statusLabel=Instance.new("TextLabel")
statusLabel.Size=UDim2.new(1,-6,0,18) statusLabel.BackgroundTransparency=1
statusLabel.Text="" statusLabel.TextColor3=C.sub
statusLabel.Font=Enum.Font.GothamBold statusLabel.TextSize=11
statusLabel.TextXAlignment=Enum.TextXAlignment.Left
statusLabel.LayoutOrder=4 statusLabel.ZIndex=5 statusLabel.Parent=settingsPage

addSection(settingsPage,5,"SAVED CONFIGURATIONS")
configListFrame=Instance.new("Frame")
configListFrame.Size=UDim2.new(1,-6,0,30)
configListFrame.BackgroundColor3=C.bg2 configListFrame.BackgroundTransparency=0.4
configListFrame.BorderSizePixel=0
configListFrame.LayoutOrder=6 configListFrame.ZIndex=4 configListFrame.Parent=settingsPage
Instance.new("UICorner",configListFrame).CornerRadius=UDim.new(0,7)
local cfgL=Instance.new("UIListLayout")
cfgL.SortOrder=Enum.SortOrder.LayoutOrder
cfgL.Padding=UDim.new(0,3) cfgL.Parent=configListFrame
local cfgP=Instance.new("UIPadding")
cfgP.PaddingTop=UDim.new(0,4) cfgP.PaddingBottom=UDim.new(0,4)
cfgP.PaddingLeft=UDim.new(0,4) cfgP.PaddingRight=UDim.new(0,4)
cfgP.Parent=configListFrame
configListFrame.AutomaticSize=Enum.AutomaticSize.Y
cfgL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    configListFrame.Size=UDim2.new(1,-6,0,cfgL.AbsoluteContentSize.Y+8)
end)

addButton(settingsPage,7,"LOAD",function()
    local ok,res=load_config(selectedConfig)
    if ok then showStatus(statusLabel,"Loaded: "..tostring(selectedConfig),C.green)
    else showStatus(statusLabel,res,C.red) end
end,C.neon,C.black)

addButton(settingsPage,8,"DELETE",function()
    local ok,res=delete_config(selectedConfig)
    if ok then showStatus(statusLabel,"Deleted: "..tostring(selectedConfig),C.yellow) selectedConfig=nil refresh_config_list_ui()
    else showStatus(statusLabel,res,C.red) end
end,C.red,C.white)

local hintLbl=Instance.new("TextLabel")
hintLbl.Size=UDim2.new(1,-6,0,30) hintLbl.BackgroundTransparency=1
hintLbl.Text="Configurations are stored permanently on disk.\nThey persist across sessions."
hintLbl.TextColor3=C.sub hintLbl.Font=Enum.Font.Gotham
hintLbl.TextSize=9 hintLbl.TextXAlignment=Enum.TextXAlignment.Left
hintLbl.TextWrapped=true
hintLbl.LayoutOrder=9 hintLbl.ZIndex=5 hintLbl.Parent=settingsPage

refresh_config_list_ui()

local footer=Instance.new("TextLabel")
footer.Size=UDim2.new(1,-28,0,16) footer.Position=UDim2.new(0,14,1,-20)
footer.BackgroundTransparency=1
footer.Text="♡ RightShift = UI + Mouse  •  ESC = above pause  •  Drag the ★ ♡"
footer.TextColor3=C.sub footer.Font=Enum.Font.Gotham
footer.TextSize=9 footer.TextXAlignment=Enum.TextXAlignment.Left
footer.ZIndex=3 footer.Parent=main

local shootingLayer=Instance.new("Frame")
shootingLayer.Name="ShootingStars"
shootingLayer.Size=UDim2.new(1,0,1,0)
shootingLayer.BackgroundTransparency=1 shootingLayer.ZIndex=3
shootingLayer.ClipsDescendants=true shootingLayer.Parent=main

local function spawnShootingStar(dir)
    local star=Instance.new("Frame")
    star.AnchorPoint=Vector2.new(0.5,0.5)
    star.Size=UDim2.new(0,150,0,3) star.BackgroundTransparency=1
    star.Rotation=dir==1 and 30 or -30
    star.ZIndex=3 star.Parent=shootingLayer
    local trail=Instance.new("Frame")
    trail.Size=UDim2.new(1,0,1,0) trail.BackgroundColor3=Color3.fromRGB(255,245,200)
    trail.BorderSizePixel=0 trail.ZIndex=3 trail.Parent=star
    Instance.new("UICorner",trail).CornerRadius=UDim.new(1,0)
    local grad=Instance.new("UIGradient")
    grad.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(255,200,100))
    if dir==1 then grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)})
    else grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,1)}) end
    grad.Parent=trail
    local headGlow=Instance.new("TextLabel")
    headGlow.AnchorPoint=Vector2.new(0.5,0.5)
    headGlow.Size=UDim2.new(0,30,0,30)
    headGlow.Position=dir==1 and UDim2.new(1,0,0.5,0) or UDim2.new(0,0,0.5,0)
    headGlow.BackgroundTransparency=1 headGlow.Text="★"
    headGlow.TextColor3=Color3.fromRGB(255,200,100) headGlow.TextTransparency=0.7
    headGlow.Font=Enum.Font.GothamBlack headGlow.TextSize=30
    headGlow.ZIndex=4 headGlow.Parent=star
    local head=Instance.new("TextLabel")
    head.AnchorPoint=Vector2.new(0.5,0.5)
    head.Size=UDim2.new(0,18,0,18)
    head.Position=dir==1 and UDim2.new(1,0,0.5,0) or UDim2.new(0,0,0.5,0)
    head.BackgroundTransparency=1 head.Text="★"
    head.TextColor3=Color3.fromRGB(255,250,220)
    head.TextStrokeColor3=Color3.fromRGB(255,200,100) head.TextStrokeTransparency=0.2
    head.Font=Enum.Font.GothamBlack head.TextSize=18
    head.ZIndex=5 head.Parent=star
    local startPos,endPos
    if dir==1 then startPos=UDim2.new(-0.2,0,-0.15,0) endPos=UDim2.new(1.2,0,1.15,0)
    else startPos=UDim2.new(1.2,0,-0.15,0) endPos=UDim2.new(-0.2,0,1.15,0) end
    star.Position=startPos
    local dur=2.2+math.random()*0.8
    TweenService:Create(star,TweenInfo.new(dur,Enum.EasingStyle.Linear,Enum.EasingDirection.Out),{Position=endPos}):Play()
    task.delay(dur+0.15,function() pcall(function() star:Destroy() end) end)
end

task.spawn(function()
    task.wait(6.5)
    while main and main.Parent do
        task.wait(1.3+math.random()*1.8)
        if main and main.Visible then
            local dir=math.random()<0.5 and 1 or -1
            pcall(spawnShootingStar,dir)
            if math.random()<0.35 then task.wait(0.15) pcall(spawnShootingStar,dir*-1) end
        end
    end
end)

function openUIWithMouse()
    uiOpen=true
    main.Visible=true
    pcall(function()
        UserInputService.MouseBehavior=Enum.MouseBehavior.Default
        UserInputService.MouseIconEnabled=true
    end)
end
function closeUIWithLock()
    uiOpen=false
    main.Visible=false
end

GuiService:GetPropertyChangedSignal("MenuIsOpen"):Connect(function()
    if GuiService.MenuIsOpen then
        pcall(function() screen_gui.DisplayOrder=2147483647 end)
        tryProtect()
        pcall(function()
            UserInputService.MouseBehavior=Enum.MouseBehavior.Default
            UserInputService.MouseIconEnabled=true
        end)
    end
end)

local function get_team(p)
    if not p then return nil end
    if p.Team then return p.Team.Name end
    for k,v in pairs(p:GetAttributes()) do
        local kl=string.lower(tostring(k))
        if kl:find("team") or kl:find("side") or kl:find("faction") then return tostring(v) end
    end
    local ch=p.Character
    if ch then
        for _,o in ipairs(ch:GetDescendants()) do
            if o:IsA("StringValue") or o:IsA("IntValue") then
                local n=string.lower(o.Name)
                if n:find("team") or n:find("side") or n:find("faction") then return tostring(o.Value) end
            end
        end
    end
    return nil
end
local function is_ally(p)
    if p==LP then return true end
    if not S.team_check then return false end
    local a,b=get_team(LP),get_team(p)
    if a and b then return a==b end
    return false
end
local function get_hp_color(pct)
    if pct>0.5 then return C.green elseif pct>0.25 then return C.yellow else return C.red end
end

local hitbox_parts={}
local function expand_hitbox(player,char)
    if hitbox_parts[player] then return end
    local hrp=char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local origSize=hrp.Size
    hrp.Size=Vector3.new(S.hitbox_size,S.hitbox_size,S.hitbox_size)
    hrp.CanQuery=true hrp.CanTouch=true
    local vis=Instance.new("Part")
    vis.Name="ST4R_HB_"..player.Name
    vis.Size=Vector3.new(S.hitbox_size,S.hitbox_size,S.hitbox_size)
    vis.Transparency=S.hitbox_visible and S.hitbox_transp or 1
    vis.Color=S.hitbox_color vis.Material=Enum.Material.SmoothPlastic
    vis.CastShadow=false vis.CanCollide=false
    vis.CanQuery=false vis.CanTouch=false vis.Massless=true
    vis.Anchored=false vis.CFrame=hrp.CFrame vis.Parent=char
    local weld=Instance.new("WeldConstraint")
    weld.Part0=hrp weld.Part1=vis weld.Parent=vis
    local bg=Instance.new("BillboardGui")
    bg.Size=UDim2.new(0,200,0,24)
    bg.StudsOffset=Vector3.new(0,(S.hitbox_size/2)+0.5,0)
    bg.AlwaysOnTop=true bg.Adornee=vis
    bg.Enabled=S.hitbox_visible and S.hitbox_show_name
    bg.Parent=vis
    local lbl=Instance.new("TextLabel")
    lbl.Size=UDim2.new(1,0,1,0) lbl.BackgroundTransparency=1
    lbl.Text=player.Name lbl.TextColor3=C.white
    lbl.TextStrokeTransparency=0 lbl.TextStrokeColor3=C.black
    lbl.Font=Enum.Font.GothamBold lbl.TextSize=16 lbl.Parent=bg
    hitbox_parts[player]={hrp=hrp,origSize=origSize,visualPart=vis,nameBg=bg,nameLabel=lbl}
end
local function remove_hitbox(player)
    local d=hitbox_parts[player]
    if not d then return end
    if d.hrp and d.hrp.Parent then d.hrp.Size=d.origSize end
    if d.visualPart then pcall(function() d.visualPart:Destroy() end) end
    hitbox_parts[player]=nil
end
local function update_hitboxes()
    if not S.hitbox then for pl in pairs(hitbox_parts) do remove_hitbox(pl) end return end
    for _,player in ipairs(Players:GetPlayers()) do
        if player~=LP and not is_ally(player) then
            local char=player.Character
            local hrp=char and char:FindFirstChild("HumanoidRootPart")
            local hum=char and char:FindFirstChildOfClass("Humanoid")
            if char and hrp and hum and hum.Health>0 then
                if hitbox_parts[player] and hitbox_parts[player].hrp~=hrp then remove_hitbox(player) end
                if not hitbox_parts[player] then expand_hitbox(player,char)
                else
                    local d=hitbox_parts[player]
                    local ns=Vector3.new(S.hitbox_size,S.hitbox_size,S.hitbox_size)
                    if d.hrp and d.hrp.Parent then d.hrp.Size=ns end
                    if d.visualPart and d.visualPart.Parent then
                        d.visualPart.Size=ns
                        d.visualPart.Transparency=S.hitbox_visible and S.hitbox_transp or 1
                        d.visualPart.Color=S.hitbox_color
                    end
                    if d.nameBg then
                        d.nameBg.Enabled=S.hitbox_visible and S.hitbox_show_name
                        d.nameBg.StudsOffset=Vector3.new(0,(S.hitbox_size/2)+0.5,0)
                    end
                end
            else remove_hitbox(player) end
        else remove_hitbox(player) end
    end
end

-- ESP + CHAMS
local esp_data={}
local function create_esp(model,hrp)
    if esp_data[model] then return end
    local hl=Instance.new("Highlight")
    hl.Name="ST4R_Chams"
    hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee=model
    hl.FillTransparency=0.08
    hl.OutlineTransparency=0
    hl.Enabled=false
    hl.Parent=model
    local bg=Instance.new("BillboardGui")
    bg.Size=UDim2.new(5.0,0,6.2,0)
    bg.StudsOffset=Vector3.new(0.4,0.2,0)
    bg.AlwaysOnTop=true bg.Adornee=hrp bg.Parent=hrp
    local box=Instance.new("Frame")
    box.Position=UDim2.new(0.02,0,0,0) box.Size=UDim2.new(0.80,0,1,0)
    box.BackgroundTransparency=1 box.BorderSizePixel=0 box.Parent=bg
    local stroke=Instance.new("UIStroke")
    stroke.Thickness=2 stroke.Parent=box
    local hpbar=Instance.new("Frame")
    hpbar.Position=UDim2.new(0.86,0,0,0) hpbar.Size=UDim2.new(0.12,0,1,0)
    hpbar.BackgroundColor3=Color3.fromRGB(10,10,12) hpbar.BorderSizePixel=0 hpbar.Parent=bg
    local hs=Instance.new("UIStroke",hpbar)
    hs.Color=Color3.fromRGB(0,0,0) hs.Thickness=1.5
    local hpfill=Instance.new("Frame")
    hpfill.AnchorPoint=Vector2.new(0,1) hpfill.Position=UDim2.new(0,0,1,0)
    hpfill.Size=UDim2.new(1,0,1,0) hpfill.BackgroundColor3=C.green
    hpfill.BorderSizePixel=0 hpfill.Parent=hpbar
    local nm=Instance.new("TextLabel")
    nm.AnchorPoint=Vector2.new(0.5,1) nm.Size=UDim2.new(0,200,0,18)
    nm.BackgroundColor3=Color3.fromRGB(0,0,0) nm.BackgroundTransparency=0.35
    nm.TextColor3=C.white nm.TextStrokeTransparency=0.5
    nm.Font=Enum.Font.GothamBold nm.TextSize=12 nm.Text=model.Name
    nm.Visible=false nm.Parent=screen_gui
    Instance.new("UICorner",nm).CornerRadius=UDim.new(0,4)
    local ln=Instance.new("Frame")
    ln.AnchorPoint=Vector2.new(0.5,0.5) ln.BorderSizePixel=0
    ln.BackgroundColor3=C.white ln.Visible=false ln.ZIndex=10 ln.Parent=screen_gui
    esp_data[model]={hl=hl,bg=bg,box=box,stroke=stroke,hpbar=hpbar,hpfill=hpfill,name_lbl=nm,line=ln}
end
local function remove_esp(model)
    local d=esp_data[model]
    if not d then return end
    for _,o in pairs(d) do pcall(function() o:Destroy() end) end
    esp_data[model]=nil
end
local function clear_all_esp() for m in pairs(esp_data) do remove_esp(m) end end

local npc_list={}
task.spawn(function()
    while task.wait(1.5) do
        if S.scan_npcs then
            local list={}
            for _,obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("Model") and not Players:GetPlayerFromCharacter(obj) then
                    local hum=obj:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health>0 and obj:FindFirstChild("HumanoidRootPart") then table.insert(list,obj) end
                end
            end
            npc_list=list
        else npc_list={} end
    end
end)

local function update_esp()
    fov_circle.Visible=S.aim
    if not S.esp then clear_all_esp() return end
    local cam_pos=Camera.CFrame.Position
    local cam_up=Camera.CFrame.UpVector
    local rcol=Color3.fromHSV((tick()*S.rainbow_speed)%1,1,1)
    local alive={}
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and p.Character then
            local hum=p.Character:FindFirstChildOfClass("Humanoid")
            local hrp=p.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health>0 and hrp then alive[p.Character]={hum=hum,hrp=hrp,player=p} end
        end
    end
    if S.scan_npcs then
        for _,m in ipairs(npc_list) do
            if m and m.Parent then
                local hum=m:FindFirstChildOfClass("Humanoid")
                local hrp=m:FindFirstChild("HumanoidRootPart")
                if hum and hum.Health>0 and hrp then alive[m]={hum=hum,hrp=hrp,player=nil} end
            end
        end
    end
    for m in pairs(esp_data) do if not alive[m] then remove_esp(m) end end
    for m,info in pairs(alive) do
        local d=esp_data[m]
        if not d then create_esp(m,info.hrp) d=esp_data[m] end
        local ally=info.player and is_ally(info.player) or false
        local col=S.rainbow and rcol or (ally and C.green or Color3.fromRGB(255,50,60))
        local hrp_pos=info.hrp.Position
        local dist=(cam_pos-hrp_pos).Magnitude
        local visible=dist<=S.max_dist
        d.hl.Enabled=S.chams and visible
        if S.chams and visible then
            if d.hl.Adornee~=m then d.hl.Adornee=m end
            if d.hl.Parent~=m then d.hl.Parent=m end
            d.hl.FillColor=col
            d.hl.OutlineColor=col
            local ft=0.08
            if S.chams_style=="Light" then ft=0.72
            elseif S.chams_style=="Box Only" then ft=1 end
            d.hl.FillTransparency=ft
            d.hl.OutlineTransparency=0
        end
        d.bg.Enabled=visible and (S.box or S.health or S.name or S.line)
        d.box.Visible=S.box d.stroke.Color=col
        d.hpbar.Visible=S.health
        local maxhp=math.max(info.hum.MaxHealth,1)
        local pct=math.clamp(info.hum.Health/maxhp,0,1)
        d.hpfill.Size=UDim2.new(1,0,pct,0)
        d.hpfill.Position=UDim2.new(0,0,1,0)
        d.hpfill.BackgroundColor3=get_hp_color(pct)
        local top_w=hrp_pos+cam_up*3.3
        local bot_w=hrp_pos-cam_up*2.9
        local top_sp,on_top=Camera:WorldToViewportPoint(top_w)
        local bot_sp,on_bot=Camera:WorldToViewportPoint(bot_w)
        local hrp_sp,on_hrp=Camera:WorldToViewportPoint(hrp_pos)
        if visible and on_hrp and on_top and on_bot and hrp_sp.Z>0 then
            if S.name and not (S.hitbox and S.hitbox_visible and S.hitbox_show_name) then
                d.name_lbl.Position=UDim2.new(0,hrp_sp.X,0,top_sp.Y-4)
                local nm=info.player and info.player.Name or ("[NPC] "..m.Name)
                d.name_lbl.Text=nm.."  ["..math.floor(dist).."m]"
                d.name_lbl.TextColor3=col
                d.name_lbl.Visible=true
            else d.name_lbl.Visible=false end
            if S.line then
                local vp=Camera.ViewportSize
                local sx,sy=vp.X/2,vp.Y
                local dx,dy=hrp_sp.X-sx,bot_sp.Y-sy
                local len=math.sqrt(dx*dx+dy*dy)
                d.line.Visible=true
                d.line.Size=UDim2.new(0,len,0,1.6)
                d.line.Position=UDim2.new(0,(sx+hrp_sp.X)/2,0,(sy+bot_sp.Y)/2)
                d.line.Rotation=math.deg(math.atan2(dy,dx))
                d.line.BackgroundColor3=col
            else d.line.Visible=false end
        else
            d.name_lbl.Visible=false
            d.line.Visible=false
        end
    end
end

-- NOCLIP SUAVE
local noclipConnStep=nil
local noclipConnHeart=nil
local noclipDescConns={}
local noclipMtHooked=false
local lastNoclipPos=nil

local function is_own_char_part(part)
    local ch=LP.Character
    return ch and part and typeof(part)=="Instance" and part:IsDescendantOf(ch)
end

local function hook_noclip_meta()
    if noclipMtHooked then return end
    if type(getrawmetatable)~="function" or type(setreadonly)~="function" then return end
    pcall(function()
        local mt=getrawmetatable(game)
        local oldNew=mt.__newindex
        setreadonly(mt,false)
        mt.__newindex=function(self,k,v)
            if S.noclip and (k=="CanCollide" or k=="CanTouch") and is_own_char_part(self) then
                return oldNew(self,k,false)
            end
            return oldNew(self,k,v)
        end
        setreadonly(mt,true)
        noclipMtHooked=true
    end)
end
hook_noclip_meta()

local function apply_noclip_char(char)
    if not char then return end
    for _,part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            pcall(function()
                if part.CanCollide then part.CanCollide=false end
                if part.CanTouch then part.CanTouch=false end
            end)
        end
    end
end

local function restore_noclip_char(char)
    if not char then return end
    for _,part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            pcall(function()
                local n=part.Name
                if n=="HumanoidRootPart" or n=="Torso" or n=="UpperTorso" or n=="LowerTorso" or n=="Head" then
                    part.CanCollide=true
                end
            end)
        end
    end
end

local function bind_noclip_char(char)
    if not char then return end
    for _,c in ipairs(noclipDescConns) do pcall(function() c:Disconnect() end) end
    noclipDescConns={}
    local descConn=char.DescendantAdded:Connect(function(d)
        if S.noclip and d:IsA("BasePart") then
            pcall(function() d.CanCollide=false d.CanTouch=false end)
        end
    end)
    table.insert(noclipDescConns,descConn)
    if S.noclip then apply_noclip_char(char) end
end

local function noclip_smooth_step(dt)
    if not S.noclip then lastNoclipPos=nil return end
    local ch=LP.Character
    if not ch then return end
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    local hum=ch:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    pcall(apply_noclip_char,ch)
    local moveDir=hum.MoveDirection
    if moveDir.Magnitude>0.1 then
        local dir=moveDir.Unit
        local curPos=hrp.Position
        local blocked=false
        if lastNoclipPos then
            local moved=(curPos-lastNoclipPos).Magnitude
            local expected=math.max(S.walk_speed,16)*dt*0.5
            if moved<math.max(expected,0.02) then blocked=true end
        end
        if not blocked then
            local params=RaycastParams.new()
            params.FilterType=Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances={ch}
            local res=Workspace:Raycast(curPos,dir*2.2,params)
            if res and res.Instance and res.Instance:IsA("BasePart") and res.Instance.CanCollide then
                blocked=true
            end
        end
        if blocked then
            local spd=math.clamp((dt or 0.016)*22,0.25,0.7)
            hrp.CFrame=hrp.CFrame + dir*spd
        end
        lastNoclipPos=hrp.Position
    else
        lastNoclipPos=hrp.Position
    end
end

pcall(function() if noclipConnStep then noclipConnStep:Disconnect() end end)
pcall(function() if noclipConnHeart then noclipConnHeart:Disconnect() end end)
pcall(function() RunService:UnbindFromRenderStep("ST4R_NOCLIP") end)

noclipConnStep=RunService.Stepped:Connect(function() if S.noclip and LP.Character then pcall(apply_noclip_char,LP.Character) end end)
noclipConnHeart=RunService.Heartbeat:Connect(function() if S.noclip and LP.Character then pcall(apply_noclip_char,LP.Character) end end)
RunService:BindToRenderStep("ST4R_NOCLIP",Enum.RenderPriority.Last.Value+3,function(dt) pcall(noclip_smooth_step,dt) end)

if LP.Character then bind_noclip_char(LP.Character) end
LP.CharacterAdded:Connect(function(char)
    task.wait(0.05)
    bind_noclip_char(char)
    if S.noclip then apply_noclip_char(char) end
end)
LP.CharacterRemoving:Connect(function(char)
    if char and not S.noclip then restore_noclip_char(char) end
end)

-- ANTI-VOID
local antiVoidConn=nil
local lastSafePos=nil
local lastSafeCheck=0

local function is_safe_ground(pos)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={LP.Character}
    local res=Workspace:Raycast(pos, Vector3.new(0,-12,0), params)
    return res ~= nil
end

local function anti_void_step()
    if not S.anti_void then return end
    local ch=LP.Character
    if not ch then return end
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    local hum=ch:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    local pos=hrp.Position
    if pos.Y > -20 and hum.FloorMaterial ~= Enum.Material.Air and is_safe_ground(pos) then
        lastSafePos=pos
    end
    local destroyH=Workspace.FallenPartsDestroyHeight
    local voidLimit=math.min(-50, (destroyH or -500)+25)
    if pos.Y < voidLimit then
        if lastSafePos then
            pcall(function()
                hrp.AssemblyLinearVelocity=Vector3.zero
                hrp.AssemblyAngularVelocity=Vector3.zero
                hrp.CFrame=CFrame.new(lastSafePos + Vector3.new(0,5,0))
            end)
        else
            local spawn=Workspace:FindFirstChildOfClass("SpawnLocation")
            if spawn then
                pcall(function()
                    hrp.AssemblyLinearVelocity=Vector3.zero
                    hrp.AssemblyAngularVelocity=Vector3.zero
                    hrp.CFrame=CFrame.new(spawn.Position + Vector3.new(0,6,0))
                end)
            else
                pcall(function()
                    hrp.AssemblyLinearVelocity=Vector3.zero
                    hrp.AssemblyAngularVelocity=Vector3.zero
                    hrp.CFrame=CFrame.new(0,60,0)
                end)
            end
        end
    end
end

pcall(function() if antiVoidConn then antiVoidConn:Disconnect() end end)
antiVoidConn=RunService.Heartbeat:Connect(function() pcall(anti_void_step) end)
if LP.Character then
    local h=LP.Character:FindFirstChild("HumanoidRootPart")
    if h then lastSafePos=h.Position end
end
LP.CharacterAdded:Connect(function(char)
    task.wait(0.1)
    local h=char:FindFirstChild("HumanoidRootPart")
    if h then lastSafePos=h.Position end
end)

-- ANTI-FLING
local antiFlingConn=nil
local function anti_fling_step()
    if not S.anti_fling then return end
    local ch=LP.Character
    if not ch then return end
    local hrp=ch:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then
        pcall(function()
            if hrp.AssemblyLinearVelocity.Magnitude>85 then hrp.AssemblyLinearVelocity=Vector3.zero end
            if hrp.AssemblyAngularVelocity.Magnitude>85 then hrp.AssemblyAngularVelocity=Vector3.zero end
        end)
    end
    for _,d in ipairs(ch:GetDescendants()) do
        if d:IsA("BodyVelocity") or d:IsA("BodyAngularVelocity") or d:IsA("LinearVelocity") or d:IsA("AngularVelocity") or d:IsA("VectorForce") then
            pcall(function() d:Destroy() end)
        end
    end
end
pcall(function() if antiFlingConn then antiFlingConn:Disconnect() end end)
antiFlingConn=RunService.Heartbeat:Connect(function() pcall(anti_fling_step) end)

-- PLAYER MODS + GOD MODE
local lastAFK=0
local healthConns={}
local godAura={}
local function remove_god_aura(char)
    if not char then return end
    local a=godAura[char]
    if a then
        pcall(function() if a.ff then a.ff:Destroy() end end)
        pcall(function() if a.hl then a.hl:Destroy() end end)
        pcall(function() if a.sparkles then a.sparkles:Destroy() end end)
        godAura[char]=nil
    end
    for _,part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then pcall(function() part.CanQuery=true part.CanTouch=true end) end
    end
end
local function apply_god_aura(char,hum)
    if not char or not hum then return end
    local a=godAura[char]
    if not a then
        local ff=Instance.new("ForceField") ff.Name="ST4R_GodForceField" ff.Visible=true ff.Parent=char
        local hl=Instance.new("Highlight") hl.Name="ST4R_GodHighlight" hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
        hl.FillColor=Color3.fromRGB(80,160,255) hl.OutlineColor=Color3.fromRGB(160,220,255)
        hl.FillTransparency=0.65 hl.OutlineTransparency=0.05 hl.Adornee=char hl.Parent=char
        local hrp=char:FindFirstChild("HumanoidRootPart")
        local sparkles=nil
        if hrp then sparkles=Instance.new("Sparkles") sparkles.Name="ST4R_GodSparkles" sparkles.SparkleColor=Color3.fromRGB(170,215,255) sparkles.Enabled=true sparkles.Parent=hrp end
        godAura[char]={ff=ff,hl=hl,sparkles=sparkles}
    end
    for _,part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then pcall(function() if part.CanQuery then part.CanQuery=false end if part.CanTouch then part.CanTouch=false end end) end
    end
end
local function apply_player_mods()
    local ch=LP.Character
    local hum=ch and ch:FindFirstChildOfClass("Humanoid")
    if hum then
        if hum.WalkSpeed~=S.walk_speed then hum.WalkSpeed=S.walk_speed end
        if hum.UseJumpPower~=true then hum.UseJumpPower=true end
        if hum.JumpPower~=S.jump_power then hum.JumpPower=S.jump_power end
        if S.god_mode then
            pcall(function()
                if hum.MaxHealth~=math.huge then hum.MaxHealth=math.huge end
                if hum.Health~=math.huge then hum.Health=math.huge end
                if hum.BreakJointsOnDeath~=false then hum.BreakJointsOnDeath=false end
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead,false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,false)
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false)
            end)
            apply_god_aura(ch,hum)
        else
            pcall(function()
                if hum.MaxHealth==math.huge then hum.MaxHealth=100 end
                if hum.Health>hum.MaxHealth then hum.Health=hum.MaxHealth end
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead,true)
            end)
            remove_god_aura(ch)
        end
        if S.anti_ragdoll then pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,false) hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown,false) end) end
    end
    if S.noclip and ch then apply_noclip_char(ch) else if ch then restore_noclip_char(ch) end end
end
pcall(function() RunService:UnbindFromRenderStep("ST4R_PLAYER_MODS") end)
RunService:BindToRenderStep("ST4R_PLAYER_MODS",Enum.RenderPriority.Last.Value+2,function() pcall(apply_player_mods) end)
task.spawn(function() while task.wait(0.03) do if S.god_mode or S.noclip then pcall(apply_player_mods) end end end)
local function bind_health_guard(hum)
    if not hum then return end
    local function restore()
        if not S.god_mode then return end
        pcall(function()
            if hum.MaxHealth~=math.huge then hum.MaxHealth=math.huge end
            if hum.Health~=math.huge then hum.Health=math.huge end
            hum.BreakJointsOnDeath=false
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead,false)
        end)
    end
    restore()
    local c1=hum:GetPropertyChangedSignal("Health"):Connect(restore)
    local c2=hum:GetPropertyChangedSignal("MaxHealth"):Connect(restore)
    local c3=hum.HealthChanged:Connect(function(h) if S.god_mode and h<=0 then restore() end end)
    table.insert(healthConns,c1) table.insert(healthConns,c2) table.insert(healthConns,c3)
end
LP.CharacterAdded:Connect(function(char)
    task.wait(0.05)
    local hum=char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum.WalkSpeed=S.walk_speed hum.UseJumpPower=true hum.JumpPower=S.jump_power end)
        bind_health_guard(hum)
        if S.god_mode then apply_god_aura(char,hum) end
    end
end)
LP.CharacterRemoving:Connect(function(char) remove_god_aura(char) end)
if LP.Character then
    local hum=LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then bind_health_guard(hum) if S.god_mode then apply_god_aura(LP.Character,hum) end end
end
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            if S.fullbright then if Lighting.Brightness<3 then Lighting.Brightness=3 end else if Lighting.Brightness~=S.lighting_brightness then Lighting.Brightness=S.lighting_brightness end end
            if S.anti_afk and tick()-lastAFK>60 then lastAFK=tick() local vu=game:GetService("VirtualUser") pcall(function() vu:CaptureController() vu:ClickButton2(Vector2.new()) end) end
            if worldInfoLabel then
                local stats=game:GetService("Stats")
                local ping=math.floor(stats.Network.ServerStatsItem["Data Ping"]:GetValue())
                worldInfoLabel.Text=string.format("Players: %d | Ping: %d ms | WalkSpeed: %d | JumpPower: %d",#Players:GetPlayers(),ping,S.walk_speed,S.jump_power)
            end
        end)
    end
end)
UserInputService.JumpRequest:Connect(function() if S.inf_jump then local ch=LP.Character local hum=ch and ch:FindFirstChildOfClass("Humanoid") if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end end end)

-- AIMBOT + NO-RECOIL
local aim_holding=false
local current_aim_target=nil
local function isMenuActive() return uiOpen or GuiService.MenuIsOpen end
local function aim_step()
    current_aim_target=nil
    if isMenuActive() then return end
    if not S.aim then return end
    local cam_cf=Camera.CFrame
    local cam_pos=cam_cf.Position
    local center=Vector2.new(Camera.ViewportSize.X/2,Camera.ViewportSize.Y/2)
    local best_part,best_d=nil,S.fov
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and p.Character and not is_ally(p) then
            local hum=p.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health>0 then
                local part=p.Character:FindFirstChild(S.aim_part) or p.Character:FindFirstChild("Head") or p.Character:FindFirstChild("HumanoidRootPart")
                if part then
                    local d3=(cam_pos-part.Position).Magnitude
                    if d3<=S.max_dist then
                        local sp,on=Camera:WorldToViewportPoint(part.Position)
                        if on and sp.Z>0 then
                            local d2=(Vector2.new(sp.X,sp.Y)-center).Magnitude
                            if d2<best_d then
                                local blocked=false
                                if S.wall_check then
                                    local params=RaycastParams.new()
                                    params.FilterType=Enum.RaycastFilterType.Exclude
                                    params.FilterDescendantsInstances={LP.Character,p.Character}
                                    local res=Workspace:Raycast(cam_pos,part.Position-cam_pos,params)
                                    if res then blocked=true end
                                end
                                if not blocked then best_d=d2 best_part=part end
                            end
                        end
                    end
                end
            end
        end
    end
    if best_part then
        current_aim_target=best_part
        local target_cf=CFrame.new(cam_cf.Position,best_part.Position)
        local d3=(cam_cf.Position-best_part.Position).Magnitude
        local sm=S.smooth
        if IS_TOUCH or S.aggressive then sm=math.clamp(sm*1.8,0.2,1) end
        if S.aggressive and d3<80 then sm=1 end
        Camera.CFrame=cam_cf:Lerp(target_cf,sm)
    end
end
local lastPitch=0
local MAX_CORRECTION=math.rad(0.6)
local function no_recoil_step()
    local currentCF=Camera.CFrame
    local _,currentYaw,currentPitch=currentCF:ToOrientation()
    if isMenuActive() then lastPitch=currentPitch return end
    if not S.no_recoil then lastPitch=currentPitch return end
    if current_aim_target then lastPitch=currentPitch return end
    if not IS_TOUCH then
        local md=UserInputService:GetMouseDelta()
        if md.Magnitude>=2 then lastPitch=currentPitch return end
    end
    local dp=currentPitch-lastPitch
    if math.abs(dp)<math.rad(0.15) or math.abs(dp)>math.rad(12) then lastPitch=currentPitch return end
    local corr=math.clamp(-dp*0.35,-MAX_CORRECTION,MAX_CORRECTION)
    if math.abs(corr)>math.rad(0.02) then
        Camera.CFrame=CFrame.new(currentCF.Position)*CFrame.fromOrientation(currentPitch+corr,currentYaw,0)
        currentCF=Camera.CFrame
    end
    local _,_,newPitch=currentCF:ToOrientation()
    lastPitch=newPitch
end
pcall(function() RunService:UnbindFromRenderStep("ST4R_AIM") end)
pcall(function() RunService:UnbindFromRenderStep("ST4R_NORECOIL") end)
RunService:BindToRenderStep("ST4R_NORECOIL",Enum.RenderPriority.Camera.Value+1,no_recoil_step)
RunService:BindToRenderStep("ST4R_AIM",Enum.RenderPriority.Last.Value+2,aim_step)

close_btn.MouseButton1Click:Connect(function() closeUIWithLock() end)
UserInputService.InputBegan:Connect(function(input,gpe)
    if input.KeyCode==Enum.KeyCode.RightShift then
        if uiOpen then closeUIWithLock() else openUIWithMouse() end
    elseif input.KeyCode==Enum.KeyCode.Home then S.esp=not S.esp refresh_all_widgets()
    elseif input.KeyCode==Enum.KeyCode.Insert then S.aim=not S.aim refresh_all_widgets() end
    if input.UserInputType==Enum.UserInputType.MouseButton2 then aim_holding=true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton2 then aim_holding=false end
end)

local render_conn=RunService.RenderStepped:Connect(function()
    pcall(update_esp) pcall(update_hitboxes)
end)
Players.PlayerRemoving:Connect(function(player)
    remove_hitbox(player)
    if player.Character then remove_esp(player.Character) end
end)

task.spawn(function()
    task.wait(0.2)
    for _,p in ipairs(puffs) do TweenService:Create(p.frame,TweenInfo.new(0.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(p.targetX,0,p.y,0)}):Play() end
    task.wait(0.45)
    local zoomTween=TweenInfo.new(1.8,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
    TweenService:Create(starGroup,zoomTween,{Size=UDim2.new(0,260,0,260)}):Play()
    TweenService:Create(starOuter,zoomTween,{TextTransparency=0.75}):Play()
    TweenService:Create(starInner,zoomTween,{TextTransparency=0.45}):Play()
    TweenService:Create(starCore,zoomTween,{TextTransparency=0}):Play()
    task.wait(1.0)
    TweenService:Create(bootText,TweenInfo.new(0.5,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{TextTransparency=0}):Play()
    task.wait(1.1) task.wait(0.5)
    local fadeOut=TweenInfo.new(0.35,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
    TweenService:Create(starOuter,fadeOut,{TextTransparency=1}):Play()
    TweenService:Create(starInner,fadeOut,{TextTransparency=1}):Play()
    TweenService:Create(starCore,fadeOut,{TextTransparency=1}):Play()
    TweenService:Create(bootText,fadeOut,{TextTransparency=1}):Play()
    task.wait(0.4)
    for _,p in ipairs(puffs) do TweenService:Create(p.frame,TweenInfo.new(1.3,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut),{Position=UDim2.new(p.startX,0,p.y,0)}):Play() end
    task.wait(1.4)
    TweenService:Create(bootLayer,TweenInfo.new(0.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1}):Play()
    task.wait(0.45)
    bootLayer:Destroy()
    toggle_wrap.Visible=true
    main.Visible=true
    uiOpen=true
    pcall(function() UserInputService.MouseBehavior=Enum.MouseBehavior.Default UserInputService.MouseIconEnabled=true end)
    main.Size=UDim2.new(0,400,0,240) main.Position=UDim2.new(0.5,-200,0.5,-120)
    TweenService:Create(main,TweenInfo.new(0.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.new(0,460,0,280),Position=UDim2.new(0.5,-230,0.5,-140)}):Play()
end)

_G.__ST4R_CLEANUP=function()
    pcall(function() render_conn:Disconnect() end)
    pcall(function() RunService:UnbindFromRenderStep("ST4R_AIM") end)
    pcall(function() RunService:UnbindFromRenderStep("ST4R_NORECOIL") end)
    pcall(function() RunService:UnbindFromRenderStep("ST4R_PLAYER_MODS") end)
    pcall(function() RunService:UnbindFromRenderStep("ST4R_NOCLIP") end)
    pcall(function() if noclipConnStep then noclipConnStep:Disconnect() end end)
    pcall(function() if noclipConnHeart then noclipConnHeart:Disconnect() end end)
    pcall(function() if antiFlingConn then antiFlingConn:Disconnect() end end)
    pcall(function() if antiVoidConn then antiVoidConn:Disconnect() end end)
    for _,c in ipairs(noclipDescConns) do pcall(function() c:Disconnect() end) end
    for _,c in ipairs(healthConns) do pcall(function() c:Disconnect() end) end
    clear_all_esp()
    for pl in pairs(hitbox_parts) do remove_hitbox(pl) end
    for ch in pairs(godAura) do remove_god_aura(ch) end
    pcall(function() screen_gui:Destroy() end)
end

print("[ST4R HUB] v3.6 loaded - protected:",protected,"| parent:",guiParentName)
