-- Wind.Lua | LocalScript -> StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Run = game:GetService("RunService")
local Tween = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local plr = Players.LocalPlayer
local playerGui = plr:WaitForChild("PlayerGui")
local old = playerGui:FindFirstChild("WindLua")
if old then old:Destroy() end

local rgb, v2, v3, cfn, ang = Color3.fromRGB, Vector2.new, Vector3.new, CFrame.new, CFrame.Angles
local sin, cos, floor, min, max, clamp = math.sin, math.cos, math.floor, math.min, math.max, math.clamp
local WHITE, BLACK, TAU = Color3.new(1, 1, 1), Color3.new(), math.pi * 2
local LEFT, BOLD = Enum.TextXAlignment.Left, Enum.Font.GothamBold
local W, H = 560, 390

local cfg = {anim=true, blur=true, hud=false, sound=true, neon=false, rainbow=false, trail=true, auto=true,
	cap=60, stars=35, amount=50, dot=4, fx=100, speed=100, size=100, dim=65, blurSize=10, radius=28, hue=210, aura=1}
local accent, base, theme, t = rgb(130,190,255), rgb(130,190,255), 1, 0
local conns, painters, redraws, active = {}, {}, {}, {}

---------------- помощники ----------------
local function on(signal, fn) table.insert(conns, signal:Connect(fn)) end
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function box(parent, size, pos, color, alpha)
	return new("Frame", {Size=size, Position=pos or UDim2.new(), BackgroundColor3=color or WHITE,
		BackgroundTransparency=alpha or 1, BorderSizePixel=0}, parent)
end
local function label(parent, text, textSize, size, pos)
	return new("TextLabel", {Text=text, TextSize=textSize or 14, Size=size or UDim2.fromScale(1,1),
		Position=pos or UDim2.new(), BackgroundTransparency=1, TextColor3=WHITE, Font=BOLD, TextWrapped=true}, parent)
end
local function particle(parent)
	return new("TextLabel", {Text="", Size=UDim2.fromOffset(2,2), BackgroundTransparency=1, Font=BOLD, Visible=false}, parent)
end
local function round(o, r) return new("UICorner", {CornerRadius=UDim.new(0, r or 14)}, o) end
local function tw(o, time, goal, style)
	local tween = Tween:Create(o, TweenInfo.new(time, style or Enum.EasingStyle.Quint), goal)
	tween:Play()
	return tween
end
local function painter(fn) table.insert(painters, fn) fn() end
local function setAccent(c)
	accent = c
	for _, fn in ipairs(painters) do fn() end
end
local function pick(c) base = c setAccent(c) end

local gui = new("ScreenGui", {Name="WindLua", ResetOnSpawn=false, IgnoreGuiInset=true, DisplayOrder=50,
	ZIndexBehavior=Enum.ZIndexBehavior.Sibling}, playerGui)
local screen = box(gui, UDim2.fromScale(1,1))
local click = new("Sound", {SoundId="rbxasset://sounds/clickfast.wav", Volume=0.4}, gui)
local blur = new("BlurEffect", {Name="WindBlur", Size=0}, Lighting)

local function isPress(i)
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end
local function localPos(p) return v2(p.X, p.Y) - screen.AbsolutePosition end
local function ripple(p)
	local q = localPos(p)
	local c = box(screen, UDim2.fromOffset(10,10), UDim2.fromOffset(q.X, q.Y))
	c.AnchorPoint, c.ZIndex = v2(.5,.5), 10
	round(c, 100)
	local s = new("UIStroke", {Color=accent, Thickness=2}, c)
	tw(s, .45, {Transparency=1}, Enum.EasingStyle.Linear)
	tw(c, .45, {Size=UDim2.fromOffset(80,80)}).Completed:Connect(function() c:Destroy() end)
	if cfg.sound then click:Play() end
end

---------------- ввод: окно, капсула, ползунки, след ----------------
local grab
local function grabbable(o, start)
	o.InputBegan:Connect(function(i)
		if isPress(i) and (not grab or grab.input.UserInputState == Enum.UserInputState.End) then
			local move, stop = start(i.Position)
			grab = {input=i, move=move, stop=stop}
		end
	end)
end

local trail, trailNext = {}, 1
for i = 1, 16 do
	local f = box(screen, UDim2.new(), nil, accent, 1)
	f.AnchorPoint, f.ZIndex, f.Visible = v2(.5,.5), 9, false
	round(f, 100)
	trail[i] = {f=f, life=0}
end
painter(function() for _, d in ipairs(trail) do d.f.BackgroundColor3 = accent end end)

local function isMouse(i, kind)
	return grab.input.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == kind
end
on(UIS.InputChanged, function(i)
	if grab and (i == grab.input or isMouse(i, Enum.UserInputType.MouseMovement)) then grab.move(i.Position) end
	if cfg.trail and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d, q = trail[trailNext], localPos(i.Position)
		trailNext = trailNext % #trail + 1
		d.life, d.f.Position, d.f.Visible = 1, UDim2.fromOffset(q.X, q.Y), true
	end
end)
on(UIS.InputEnded, function(i)
	if grab and (i == grab.input or isMouse(i, Enum.UserInputType.MouseButton1)) then
		local stop = grab.stop
		grab = nil
		if stop then stop() end
	end
end)

---------------- виджеты ----------------
local function button(parent, text, cb, size)
	local b = new("TextButton", {Text=text, TextSize=13, Font=BOLD, TextColor3=WHITE, Size=size or UDim2.new(1,0,0,36),
		BackgroundColor3=WHITE, BackgroundTransparency=.88, BorderSizePixel=0, LayoutOrder=#parent:GetChildren()}, parent)
	round(b, 12)
	b.InputBegan:Connect(function(i) if isPress(i) then ripple(i.Position) end end)
	if cb then b.Activated:Connect(cb) end
	return b
end
local function row(page, height)
	local r = box(page, UDim2.new(1,0,0,height or 40), nil, WHITE, .9)
	r.LayoutOrder = #page:GetChildren()
	round(r)
	return r
end
local function rowText(r, text, size)
	local l = label(r, text, 13, size, UDim2.fromOffset(12,0))
	l.TextXAlignment = LEFT
	return l
end
local function grid(page, width)
	local g = box(page, UDim2.new(1,0,0,0))
	g.AutomaticSize, g.LayoutOrder = Enum.AutomaticSize.Y, #page:GetChildren()
	new("UIGridLayout", {CellSize=UDim2.fromOffset(width,34), CellPadding=UDim2.fromOffset(6,6),
		SortOrder=Enum.SortOrder.LayoutOrder}, g)
	return g
end
local function toggle(page, text, key, cb)
	local r = row(page)
	rowText(r, text, UDim2.new(1,-74,1,0))
	local track = box(r, UDim2.fromOffset(44,24), UDim2.new(1,-54,.5,-12), nil, 0)
	local knob = box(track, UDim2.fromOffset(20,20), UDim2.fromOffset(2,2), WHITE, 0)
	round(track, 12) round(knob, 10)
	local function color() track.BackgroundColor3 = cfg[key] and accent or rgb(25,25,35) end
	local function draw() color() tw(knob, .2, {Position=UDim2.fromOffset(cfg[key] and 22 or 2, 2)}) end
	painter(color) draw()
	table.insert(redraws, draw)
	local hit = button(r, "", function() cfg[key] = not cfg[key] draw() if cb then cb() end end, UDim2.fromScale(1,1))
	hit.BackgroundTransparency = 1
end
local function slider(page, text, key, lo, hi, cb)
	local r = row(page, 52)
	local l = rowText(r, "", UDim2.new(1,-24,0,26))
	local bar = box(r, UDim2.new(1,-36,0,8), UDim2.fromOffset(18,34), WHITE, .75)
	local fill = box(bar, UDim2.fromScale(0,1), nil, accent, 0)
	local knob = box(fill, UDim2.fromOffset(22,16), UDim2.new(1,0,.5,0), WHITE, 0)
	knob.AnchorPoint = v2(.5,.5)
	round(bar, 4) round(fill, 4) round(knob, 8)
	painter(function() fill.BackgroundColor3 = accent end)
	local function draw()
		fill.Size = UDim2.fromScale(clamp((cfg[key]-lo)/(hi-lo), 0, 1), 1)
		l.Text = text .. ": " .. cfg[key]
	end
	draw()
	table.insert(redraws, draw)
	local hit = box(r, UDim2.new(1,0,0,30), UDim2.fromOffset(0,22))
	hit.Active = true
	grabbable(hit, function(start)
		-- позиция полосы фиксируется, чтобы ползунок "Размер" не дёргался
		local x0, width = bar.AbsolutePosition.X, max(1, bar.AbsoluteSize.X)
		local function move(p)
			local v = floor(lo + (hi-lo)*clamp((p.X-x0)/width, 0, 1) + .5)
			if v ~= cfg[key] then cfg[key] = v draw() if cb then cb() end end
		end
		page.ScrollingEnabled = false
		tw(knob, .2, {Size=UDim2.fromOffset(32,22)}, Enum.EasingStyle.Back)
		move(start)
		return move, function()
			page.ScrollingEnabled = true
			tw(knob, .3, {Size=UDim2.fromOffset(22,16)}, Enum.EasingStyle.Back)
		end
	end)
end

---------------- окно и капсула ----------------
local win = box(screen, UDim2.fromOffset(W,H), nil, WHITE, .35)
win.AnchorPoint, win.Active, win.ZIndex, win.Visible = v2(.5,.5), true, 5, false
local winScale = new("UIScale", {}, win)
local winCorner = round(win, cfg.radius)
local winGrad = new("UIGradient", {Rotation=35}, win)
local border = new("UIStroke", {Thickness=1.5, Color=WHITE}, win)
local borderGrad = new("UIGradient", {Color=ColorSequence.new({
	ColorSequenceKeypoint.new(0,WHITE), ColorSequenceKeypoint.new(.3,rgb(125,227,255)),
	ColorSequenceKeypoint.new(.6,rgb(255,154,213)), ColorSequenceKeypoint.new(1,WHITE)})}, border)
painter(function()
	borderGrad.Enabled = not cfg.neon
	border.Color = cfg.neon and accent or WHITE
	border.Thickness = cfg.neon and 4 or 1.5
end)
local layer = box(win, UDim2.new(1,-20,1,-20), UDim2.fromOffset(10,10))
layer.ClipsDescendants = true
local title = label(win, "Wind.Lua", 21, UDim2.new(1,-120,0,50), UDim2.fromOffset(18,0))
title.TextXAlignment, title.Font = LEFT, Enum.Font.GothamBlack
local shine = new("UIGradient", {}, title)
painter(function()
	shine.Color = ColorSequence.new({ColorSequenceKeypoint.new(0,WHITE),
		ColorSequenceKeypoint.new(.5,accent), ColorSequenceKeypoint.new(1,rgb(255,154,213))})
end)
local handle = box(win, UDim2.new(1,-100,0,50))
handle.Active = true

local cap = box(screen, UDim2.fromOffset(150,44), nil, rgb(20,32,60), .15)
cap.AnchorPoint, cap.Active, cap.ZIndex, cap.Visible = v2(.5,.5), true, 5, false
round(cap, 22)
new("UIStroke", {Color=WHITE, Transparency=.5}, cap)
local capIcon = label(cap, "☁", 22, UDim2.new(0,44,1,0), UDim2.fromOffset(4,0))
painter(function() capIcon.TextColor3 = accent end)
label(cap, "Wind.Lua", 16, UDim2.new(1,-50,1,0), UDim2.fromOffset(42,0))

local toastLabel = label(screen, "", 14, UDim2.fromOffset(280,36), UDim2.new(.5,0,1,-60))
toastLabel.AnchorPoint, toastLabel.ZIndex, toastLabel.Visible = v2(.5,.5), 10, false
toastLabel.BackgroundColor3, toastLabel.BackgroundTransparency = BLACK, .3
round(toastLabel, 18)
local toastId = 0
local function toast(text)
	toastId = toastId + 1
	local id = toastId
	toastLabel.Text, toastLabel.Visible = text, true
	task.delay(1.8, function() if id == toastId then toastLabel.Visible = false end end)
end
local hud = label(screen, "", 14, UDim2.fromOffset(220,20), UDim2.new(0,12,1,-28))
hud.TextXAlignment, hud.ZIndex, hud.TextStrokeTransparency, hud.Visible = LEFT, 10, .3, false

local winPos, capPos, busy
local function place()
	local s = screen.AbsoluteSize
	if s.X < 1 then return end
	winScale.Scale = min(1, s.X*.94/W, s.Y*.82/H) * cfg.size/100
	local half = H * winScale.Scale / 2
	winPos = winPos or s/2
	winPos = v2(clamp(winPos.X, 40, s.X-40), clamp(winPos.Y, half, s.Y-50+half))
	capPos = capPos or v2(s.X/2, 70)
	capPos = v2(clamp(capPos.X, 75, max(75, s.X-75)), clamp(capPos.Y, 22, max(22, s.Y-22)))
	win.Position = UDim2.fromOffset(winPos.X, winPos.Y)
	cap.Position = UDim2.fromOffset(capPos.X, capPos.Y)
end
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)

local function applyLook()
	win.BackgroundTransparency = 1 - cfg.dim/100 * (theme == 4 and .35 or 1)
	winCorner.CornerRadius = UDim.new(0, cfg.radius)
end
local function applyBlur()
	tw(blur, .25, {Size = (cfg.blur and win.Visible) and cfg.blurSize or 0})
end
local function morph(open) -- капсула <-> капля <-> окно
	if busy or open == win.Visible then return end
	busy = true
	local path = {{capPos, v2(150,44), 22}, {capPos + v2(0,14), v2(46,46), 23},
		{winPos, v2(W,H)*winScale.Scale, cfg.radius}}
	if not open then path[1], path[3] = path[3], path[1] end
	win.Visible, cap.Visible = false, false
	local d = box(screen, UDim2.fromOffset(path[1][2].X, path[1][2].Y),
		UDim2.fromOffset(path[1][1].X, path[1][1].Y), accent, .35)
	d.AnchorPoint, d.ZIndex = v2(.5,.5), 6
	local corner = round(d, path[1][3])
	for i = 2, 3 do
		local k = path[i]
		tw(corner, .22, {CornerRadius=UDim.new(0, k[3])})
		tw(d, .22, {Position=UDim2.fromOffset(k[1].X, k[1].Y), Size=UDim2.fromOffset(k[2].X, k[2].Y)},
			(open and i == 3) and Enum.EasingStyle.Back or Enum.EasingStyle.Quad).Completed:Wait()
	end
	d:Destroy()
	win.Visible, cap.Visible, busy = open, not open, false
	applyBlur()
end

local minimize = button(win, "−", function() morph(false) end, UDim2.fromOffset(34,34))
minimize.Position, minimize.TextSize = UDim2.new(1,-84,0,9), 20
local close = button(win, "×", function() gui:Destroy() end, UDim2.fromOffset(34,34))
close.Position, close.TextSize = UDim2.new(1,-44,0,9), 20

local function draggable(o, get, set, onClick)
	grabbable(o, function(start)
		local origin, moved = get(), false
		return function(p)
			local d = v2(p.X - start.X, p.Y - start.Y)
			moved = moved or d.Magnitude > 6
			if moved then set(origin + d) place() end
		end, function() if not moved and onClick then onClick() end end
	end)
end
draggable(handle, function() return winPos end, function(v) winPos = v end)
draggable(cap, function() return capPos end, function(v) capPos = v end, function() morph(true) end)
on(UIS.InputBegan, function(i, processed)
	if not processed and i.KeyCode == Enum.KeyCode.RightControl then morph(not win.Visible) end
end)

---------------- вкладки ----------------
local pages = {}
local pill = box(win, UDim2.fromOffset(110,36), UDim2.fromOffset(10,54), accent, .65)
round(pill, 18)
painter(function() pill.BackgroundColor3 = accent end)
local function show(n)
	for i, p in ipairs(pages) do p.Visible = i == n end
	tw(pill, .35, {Position=UDim2.fromOffset(10, 12 + 42*n)}, Enum.EasingStyle.Back)
end
for i, name in ipairs({"Главная","Темы","Цвета","Визуалы","Оптимизация","Настройки"}) do
	local b = button(win, name, function() show(i) end, UDim2.fromOffset(110,36))
	b.Position, b.BackgroundTransparency = UDim2.fromOffset(10, 12 + 42*i), 1
	local p = new("ScrollingFrame", {Position=UDim2.fromOffset(128,52), Size=UDim2.new(1,-136,1,-62),
		BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=3, CanvasSize=UDim2.new(),
		AutomaticCanvasSize=Enum.AutomaticSize.Y, ScrollingDirection=Enum.ScrollingDirection.Y, Visible=false}, win)
	new("UIListLayout", {Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder}, p)
	new("UIPadding", {PaddingRight=UDim.new(0,8), PaddingBottom=UDim.new(0,4)}, p)
	pages[i] = p
end

---------------- темы и фон (внутри окна) ----------------
-- имя, значок, акцент, фон1, фон2, частица, движение, размер
local themes = {
	{"Облако","☁",rgb(130,190,255),rgb(20,32,60),rgb(44,90,158),"☁","drift",42},
	{"Звёзды","✦",rgb(255,215,120),rgb(10,10,32),rgb(28,22,80),"•","twinkle",18},
	{"Чёрная дыра","◉",rgb(255,130,60),rgb(5,3,8),rgb(20,8,4),"•","spiral",20},
	{"Жидкое стекло","◈",rgb(143,230,255),rgb(27,32,56),rgb(58,31,92),"●","float",110},
	{"Аврора","❋",rgb(93,255,192),rgb(3,20,32),rgb(11,59,58),"~","drift",70},
	{"Матрица","▦",rgb(61,255,110),rgb(0,8,0),rgb(1,42,12),"1","fall",15},
	{"Закат","◐",rgb(255,154,98),rgb(43,16,85),rgb(194,69,107),"━","drift",22},
	{"Океан","≋",rgb(79,216,255),rgb(2,27,51),rgb(4,106,143),"○","rise",20},
	{"Сакура","❀",rgb(255,158,203),rgb(42,18,48),rgb(107,45,92),"❀","fall",20},
	{"Неон-город","▥",rgb(255,61,242),rgb(10,2,32),rgb(38,10,74),"▮","rise",22},
	{"Вулкан","▲",rgb(255,90,31),rgb(18,3,0),rgb(74,13,0),"•","rise",22},
	{"Метель","❄",rgb(216,241,255),rgb(13,26,43),rgb(59,85,115),"❄","fall",18},
}
local core = box(layer, UDim2.fromOffset(90,90), UDim2.fromScale(.6,.55), BLACK, 0)
core.AnchorPoint, core.ZIndex = v2(.5,.5), 2
round(core, 45)
local coreStroke = new("UIStroke", {Thickness=3}, core)
local stars = {}
for i = 1, 60 do stars[i] = {l=particle(layer), a=math.random(), b=math.random(), s=math.random()} end
local function starCount() return theme == 4 and min(6, cfg.stars) or cfg.stars end
local function scene()
	local motion = themes[theme][7]
	local ratio = layer.AbsoluteSize.Y / max(1, layer.AbsoluteSize.X)
	for i = 1, starCount() do
		local p = stars[i]
		local a, b, s, x, y = p.a, p.b, p.s, p.a, p.b
		if motion == "drift" then
			x = (a + t*(.02+s*.03)) % 1.3 - .15
		elseif motion == "fall" or motion == "rise" then
			y = (b + t*(.05+s*.12)) % 1
			if motion == "rise" then y = 1 - y end
			x = a + sin(t + s*9)*.03
		elseif motion == "float" then
			x, y = .5 + .45*sin(t*.3+a*9), .5 + .45*cos(t*.23+b*9)
		elseif motion == "spiral" then
			local d = .12 + ((b - t*.06*(.3+s)) % 1)*.6
			local an = a*TAU + t*.35/d
			x, y = .6 + cos(an)*d*ratio, .55 + sin(an)*d
		else
			p.l.TextTransparency = .5 - .5*sin(t*(.5+s*2) + s*9)
		end
		p.l.Position = UDim2.fromScale(x, y)
	end
end
local function skin()
	local T = themes[theme]
	for i, p in ipairs(stars) do
		p.l.Visible = i <= starCount()
		p.l.Text = theme == 6 and tostring(i % 2) or T[6]
		p.l.TextSize = floor(T[8]*(.5 + p.s*.8))
		p.l.TextColor3 = (theme == 1 or theme == 2 or theme == 12) and WHITE or T[3]
		p.l.TextTransparency = theme == 4 and .75 or theme == 1 and .7 or .3
	end
	core.Visible = theme == 3 or theme == 7
	core.BackgroundColor3 = theme == 3 and BLACK or rgb(255,196,107)
	coreStroke.Enabled, coreStroke.Color = theme == 3, T[3]
	scene()
end
local function setTheme(n)
	theme = n
	local T = themes[n]
	winGrad.Color = ColorSequence.new(T[4], T[5])
	cap.BackgroundColor3, capIcon.Text = T[4], T[2]
	pick(T[3])
	skin() applyLook()
end

---------------- ауры вокруг меню (пул, без Instance.new в кадре) ----------------
local auraNames = {"Без аур","Орбита","Огонь","Снег","Искры","Пузыри","Сердца","Матрица","Вихрь"}
local glyphs = {"","●","●","❄","✦","○","♥","1","•"}
local menu = {}
for i = 1, 120 do menu[i] = particle(screen) menu[i].ZIndex = 2 end
local function skinMenu()
	local a = cfg.aura
	for i, l in ipairs(menu) do
		local u = (i*.377) % 1
		l.Visible = a > 1 and i <= cfg.amount
		l.Text = a == 8 and tostring(i % 2) or glyphs[a]
		l.TextSize = floor(cfg.dot*(2 + u*3))
		l.TextColor3 = a == 3 and (u < .5 and rgb(255,176,32) or rgb(255,64,32))
			or a == 4 and WHITE or a == 8 and rgb(64,255,128) or accent
	end
end
painter(function()
	if cfg.aura ~= 3 and cfg.aura ~= 4 and cfg.aura ~= 8 then
		for i = 1, cfg.amount do menu[i].TextColor3 = accent end
	end
end)
local function moveMenu()
	local a = cfg.aura
	local el = win.Visible and win or cap
	if a == 1 or not el.Visible then return end
	local c = el.AbsolutePosition + el.AbsoluteSize/2 - screen.AbsolutePosition
	local rx, ry = el.AbsoluteSize.X/2 + 14, el.AbsoluteSize.Y/2 + 14
	for i = 1, cfg.amount do
		local u, v = (i*.618) % 1, (i*.377) % 1
		local q = (t*(.2 + v*.5) + u) % 1
		local an, m, x, y = u*TAU, 1, 0, 0
		if a == 2 then an = an + t*(.3+v)
		elseif a == 9 then an, m = an + t*2 + q*4, 1 + q*.6
		elseif a == 5 then m = 1 + q*.7 end
		if a == 3 or a == 6 then x, y = c.X + (u*2-1)*rx + sin(t*3+i)*8, c.Y + ry - q*ry*2.4
		elseif a == 4 or a == 8 then x, y = c.X + (u*2-1)*rx*1.2, c.Y - ry*1.3 + q*ry*2.6
		else x, y = c.X + cos(an)*rx*m, c.Y + sin(an)*ry*m end
		menu[i].Position = UDim2.fromOffset(x, y)
		menu[i].TextTransparency = a == 2 and .2 or q*.8
	end
end

---------------- ауры персонажа ----------------
local folder = new("Folder", {Name="WindAuras"}, workspace)
local function fx(tex, c1, c2, rate, life, speed, size, spread, glow, accel)
	return {Texture="rbxasset://textures/particles/"..tex..".dds", Color=ColorSequence.new(c1, c2), Rate=rate,
		Lifetime=NumberRange.new(life*.6, life), Speed=NumberRange.new(speed*.5, speed),
		Size=NumberSequence.new(size, 0), Transparency=NumberSequence.new(.2, 1),
		SpreadAngle=v2(spread, spread), LightEmission=glow or 1, Acceleration=accel or v3()}
end
local function orbit(n, r, speed, bob)
	return function(i, time)
		local a = i/n*TAU + time*speed
		return cfn(cos(a)*r, sin(time*2 + i)*bob, sin(a)*r)
	end
end
local auras = {
	{"Огонь", emit=fx("fire_main", rgb(255,180,40), rgb(255,40,20), 45, 1, 4, 2.2, 12), at=cfn(0,-2.5,0), box=v3(3,.5,2)},
	{"Молнии", emit=fx("sparkles_main", rgb(210,245,255), rgb(60,140,255), 40, .25, 18, 1.5, 180), at=cfn(), box=v3(2,4,1)},
	{"Крылья", n=12, size=function(i) return v3(4 - ((i-1)%6)*.4, .28, .12) end, pose=function(i, time)
		local s, k = i <= 6 and 1 or -1, (i-1) % 6
		local len = 4 - k*.4
		return cfn(s*.3, .6, .75) * ang(0, -s*(.4 + sin(time*4)*.3), 0) * ang(0, 0, s*(.7 - k*.24)) * cfn(s*len/2, 0, 0)
	end},
	{"Нимб", n=16, size=v3(.18,.18,.5), color=rgb(255,220,90), pose=function(i, time)
		local a = i/16*TAU + time
		return cfn(cos(a)*1.1, 2.8 + sin(time*3)*.1, sin(a)*1.1) * ang(0, -a, 0)
	end},
	{"Вода", emit=fx("sparkles_main", rgb(130,225,255), rgb(20,90,255), 35, 1.2, 9, 1, 30, .6, v3(0,-14,0)),
		at=cfn(0,-2.5,0), box=v3(3,.5,3)},
	{"Тьма", emit=fx("smoke_main", rgb(70,10,110), BLACK, 18, 1.6, 2, 3.5, 40, 0), at=cfn(0,-1.5,0), box=v3(3,2,2)},
	{"Сакура", n=10, glyph="❀", color=rgb(255,170,205), pose=function(i, time)
		local a = i*2.4 + time*.5
		return cfn(cos(a)*2.6, 3 - ((time*.25 + i*.1) % 1)*6, sin(a)*2.6)
	end},
	{"Звёзды", n=9, glyph="✦", color=rgb(255,242,168), pose=orbit(9, 3, 1, 2)},
	{"Кольца", n=36, size=v3(.15,.15,.6), pose=function(i, time)
		local k, a = i % 3, floor((i-1)/3)/12*TAU
		return ang(time*(k+1)*.7, k*2.1, 0) * cfn(cos(a)*3.2, 0, sin(a)*3.2) * ang(0, -a, 0)
	end},
	{"Сердца", n=8, glyph="♥", color=rgb(255,77,125), pose=orbit(8, 2.5, -1.4, 1)},
	{"Портал", n=32, size=v3(.2,.75,.2), pose=function(i, time)
		local out = i % 2 == 0
		local a = floor((i-1)/2)/16*TAU + time*(out and 1.5 or -2)
		local r = out and 3.5 or 2.8
		return cfn(cos(a)*r, sin(a)*r, 2) * ang(0, 0, a)
	end},
	{"Торнадо", n=30, size=v3(.25,.25,.8), pose=function(i, time)
		local a, r = time*6 + i*.9, 1 + i/30*2.4
		return cfn(cos(a)*r, -3 + i/30*6, sin(a)*r) * ang(0, -a, 0)
	end},
}
local function build(def)
	local au = {def=def, parts={}, model=new("Model", {Name=def[1]}, folder)}
	for i = 1, def.n or 1 do
		local size = type(def.size) == "function" and def.size(i) or def.size or def.box or v3(1,1,1)
		local p = new("Part", {Anchored=true, CanCollide=false, CanQuery=false, CanTouch=false, CastShadow=false,
			Material=Enum.Material.Neon, Size=size, Color=def.color or accent, CFrame=cfn(0,1e5,0)}, au.model)
		if def.emit or def.glyph then p.Transparency = 1 end
		if def.emit then
			au.emitter = new("ParticleEmitter", def.emit, p)
			au.emitter.Rate = def.emit.Rate * cfg.fx/100
		elseif def.glyph then
			local bb = new("BillboardGui", {Size=UDim2.fromScale(1.1,1.1), LightInfluence=0}, p)
			new("TextLabel", {Size=UDim2.fromScale(1,1), BackgroundTransparency=1, TextScaled=true,
				Text=def.glyph, TextColor3=def.color}, bb)
		end
		au.parts[i] = p
	end
	return au
end
painter(function()
	for _, au in pairs(active) do
		if not au.def.color and not au.def.emit then
			for _, p in ipairs(au.parts) do p.Color = accent end
		end
	end
end)
local parts, cframes = {}, {}
local function moveAuras(time)
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	table.clear(parts) table.clear(cframes)
	for _, au in pairs(active) do
		for i, p in ipairs(au.parts) do
			parts[#parts+1] = p
			cframes[#cframes+1] = root and root.CFrame * (au.def.pose and au.def.pose(i, time) or au.def.at) or cfn(0,1e5,0)
		end
	end
	if #parts > 0 then workspace:BulkMoveTo(parts, cframes, Enum.BulkMoveMode.FireCFrameChanged) end
end
local function setFx()
	for _, au in pairs(active) do
		if au.emitter then au.emitter.Rate = au.def.emit.Rate * cfg.fx/100 end
	end
end

---------------- содержимое вкладок ----------------
local function refresh()
	for _, draw in ipairs(redraws) do draw() end
	skin() skinMenu() setFx() applyBlur()
end

local home = pages[1]
rowText(row(home, 34), "«−» свернуть, «×» выгрузить, ПК: RightCtrl")
toggle(home, "Анимация фона", "anim")
toggle(home, "Размытие игры за меню", "blur", applyBlur)
toggle(home, "Часы и FPS на экране", "hud", function() hud.Visible = cfg.hud end)
toggle(home, "Звук нажатия", "sound")
local notes = new("TextBox", {Size=UDim2.new(1,0,0,100), LayoutOrder=99, Text="",
	PlaceholderText="Заметки (хранятся, пока ты в игре)", MultiLine=true, ClearTextOnFocus=false, TextWrapped=true,
	TextXAlignment=LEFT, TextYAlignment=Enum.TextYAlignment.Top, Font=BOLD, TextSize=13, TextColor3=WHITE,
	BackgroundColor3=BLACK, BackgroundTransparency=.5}, home)
round(notes)
new("UIPadding", {PaddingLeft=UDim.new(0,10), PaddingTop=UDim.new(0,8), PaddingRight=UDim.new(0,10)}, notes)

local themeGrid = grid(pages[2], 130)
for i, T in ipairs(themes) do
	button(themeGrid, T[2].."  "..T[1], function() setTheme(i) toast("Тема: "..T[1]) end)
end

local swatches = grid(pages[3], 40)
for _, c in ipairs({rgb(130,190,255), rgb(170,120,255), rgb(255,100,170), rgb(255,80,80),
	rgb(255,180,60), rgb(80,230,150), WHITE}) do
	local b = button(swatches, "", function() pick(c) end)
	b.BackgroundColor3, b.BackgroundTransparency = c, 0
end
slider(pages[3], "Свой цвет (оттенок)", "hue", 0, 360, function() pick(Color3.fromHSV(cfg.hue/360 % 1, .65, 1)) end)

local vis = pages[4]
rowText(row(vis, 30), "Ауры персонажа (можно несколько)")
local auraGrid = grid(vis, 94)
button(auraGrid, "Убрать всё", function()
	for i, au in pairs(active) do au.model:Destroy() active[i] = nil end
	setAccent(accent)
	toast("Ауры убраны")
end)
for i, def in ipairs(auras) do
	local b = button(auraGrid, def[1], function()
		if active[i] then active[i].model:Destroy() active[i] = nil else active[i] = build(def) end
		setAccent(accent)
	end)
	painter(function()
		b.BackgroundColor3 = active[i] and accent or WHITE
		b.BackgroundTransparency = active[i] and .4 or .88
	end)
end
rowText(row(vis, 30), "Ауры вокруг меню")
local menuGrid = grid(vis, 94)
for i, name in ipairs(auraNames) do
	button(menuGrid, name, function() cfg.aura = i skinMenu() toast("Аура: "..name) end)
end
slider(vis, "Много аур", "amount", 0, 120, skinMenu)
slider(vis, "Размер частиц", "dot", 1, 10, skinMenu)
toggle(vis, "Неоновая рамка", "neon", function() setAccent(accent) end)
toggle(vis, "Радуга", "rainbow", function() if not cfg.rainbow then setAccent(base) end end)
toggle(vis, "След за пальцем", "trail")

local opt = pages[5]
local presetGrid = grid(opt, 130)
-- имя, FPS, частицы фона, ауры меню, эффекты %, размытие, анимация
for _, p in ipairs({{"Ultra",60,60,120,100,true,true}, {"Balance",60,35,50,80,true,true},
	{"Medium",45,25,35,60,true,true}, {"Low",40,15,20,40,false,true},
	{"Potato",30,6,0,20,false,false}, {"Ultra potato",20,0,0,10,false,false}}) do
	button(presetGrid, p[1], function()
		cfg.cap, cfg.stars, cfg.amount, cfg.fx, cfg.blur, cfg.anim = p[2], p[3], p[4], p[5], p[6], p[7]
		refresh() toast("Пресет: "..p[1])
	end)
end
toggle(opt, "Авто-оптимизация при лагах", "auto")
slider(opt, "Лимит FPS меню", "cap", 15, 60)
slider(opt, "Частицы фона", "stars", 0, 60, skin)
slider(opt, "Эффекты персонажа, %", "fx", 10, 100, setFx)

local sets = pages[6]
slider(sets, "Размер, %", "size", 60, 110, place)
slider(sets, "Затемнение, %", "dim", 5, 95, applyLook)
slider(sets, "Размытие", "blurSize", 0, 30, applyBlur)
slider(sets, "Скругление", "radius", 8, 50, applyLook)
slider(sets, "Скорость фона, %", "speed", 0, 300)
button(sets, "Вернуть меню в центр", function() winPos = screen.AbsoluteSize/2 place() toast("Меню в центре") end)

---------------- один общий цикл ----------------
local clock, acc, frames, since, low, hueT = 0, 0, 0, os.clock(), 0, 0
on(Run.RenderStepped, function(dt)
	clock, frames = clock + dt, frames + 1
	moveAuras(clock)
	local now = os.clock()
	if now - since >= 1 then
		local fps = floor(frames/(now - since) + .5)
		frames, since = 0, now
		if cfg.hud then hud.Text = os.date("%H:%M:%S").."   FPS "..fps end
		low = (cfg.auto and fps < 30) and low + 1 or 0
		if low >= 3 and (cfg.stars > 6 or cfg.amount > 0 or cfg.fx > 20) then
			low = 0
			cfg.stars, cfg.amount, cfg.fx = floor(cfg.stars*.6), floor(cfg.amount*.5), max(10, floor(cfg.fx*.6))
			refresh() toast("Лагает, убавил эффекты")
		end
	end
	acc = acc + dt
	if acc < 1/cfg.cap - .002 then return end
	local step = min(acc, .1)
	acc = 0
	if cfg.anim then
		t = t + step*cfg.speed/100
		if win.Visible then
			scene()
			borderGrad.Rotation = (t*45) % 360
			shine.Offset = v2(sin(t*1.5)*.5, 0)
		end
	end
	moveMenu()
	for _, d in ipairs(trail) do
		if d.life > 0 then
			d.life = max(0, d.life - step*3)
			d.f.Visible = d.life > 0
			d.f.BackgroundTransparency = 1 - d.life*.7
			d.f.Size = UDim2.fromOffset(16*d.life, 16*d.life)
		end
	end
	if cfg.rainbow then
		hueT = hueT + step
		if hueT > .1 then hueT = 0 setAccent(Color3.fromHSV((clock*.17) % 1, .65, 1)) end
	end
end)

gui.Destroying:Connect(function()
	for _, c in ipairs(conns) do c:Disconnect() end
	folder:Destroy()
	blur:Destroy()
end)

if screen.AbsoluteSize.X < 1 then screen:GetPropertyChangedSignal("AbsoluteSize"):Wait() end
place() setTheme(1) skinMenu() show(1)
morph(true)
