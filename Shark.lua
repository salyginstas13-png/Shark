local WindUI
for _, u in ipairs({
	"https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
	"https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"
}) do
	local ok, lib = pcall(function() return loadstring(game:HttpGet(u))() end)
	if ok and type(lib) == "table" then
		WindUI = lib
		break
	end
end
if not WindUI then return end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LP, PLACE_ID = Players.LocalPlayer, 6961824067

if getgenv and getgenv().ProHubCleanup then pcall(getgenv().ProHubCleanup) end

local alive, conns = true, {}
local activeGrabPart = nil

local function bind(s, f)
	local c = s:Connect(f)
	table.insert(conns, c)
	return c
end

local function make(cls, p, par)
	local i = Instance.new(cls)
	for k, v in pairs(p) do i[k] = v end
	if par then i.Parent = par end
	return i
end

local function getRoot(c)
	return c and (c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") or c.PrimaryPart or c:FindFirstChildWhichIsA("BasePart"))
end

local function extractGrabbedPart(model)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("WeldConstraint") or d:IsA("Weld") then
			for _, p in ipairs({ d.Part0, d.Part1 }) do
				if p and p:IsA("BasePart") and not p:IsDescendantOf(model) and (not LP.Character or not p:IsDescendantOf(LP.Character)) then
					return p
				end
			end
		end
	end
	return nil
end

local function parseCol(c, fb)
	if typeof(c) == "Color3" then return c end
	if type(c) == "table" then
		if typeof(c.Color) == "Color3" then return c.Color end
		if typeof(c.Value) == "Color3" then return c.Value end
		if typeof(c[1]) == "Color3" then return c[1] end
		local r, g, b = c.R or c.r, c.G or c.g, c.B or c.b
		if type(r) == "number" and type(g) == "number" and type(b) == "number" then
			return (r > 1 or g > 1 or b > 1) and Color3.fromRGB(r, g, b) or Color3.new(r, g, b)
		end
	end
	return fb
end

local hudParent = (function()
	if type(gethui) == "function" then
		local ok, u = pcall(gethui)
		if ok and typeof(u) == "Instance" then return u end
	end
	local ok = pcall(function()
		local p = Instance.new("Folder")
		p.Parent = CoreGui
		p:Destroy()
	end)
	return ok and CoreGui or LP:WaitForChild("PlayerGui")
end)()

for _, r in ipairs({ hudParent, CoreGui, LP:FindFirstChild("PlayerGui") }) do
	if r then
		for _, n in ipairs({ "ProHubEspOverlay", "ProHubSearchOverlay" }) do
			local o = r:FindFirstChild(n)
			if o then o:Destroy() end
		end
	end
end

do
	for _, n in ipairs({ "ProHub_WinterSnowEmitter", "ProHub_RainEmitter" }) do
		local old = workspace:FindFirstChild(n)
		if old then old:Destroy() end
	end
	for _, n in ipairs({
		"ProHubPalletBloom", "ProHubWinterCC", "ProHubWinterAtmosphere",
		"ProHubShaderCC", "ProHubShaderBloom", "ProHubShaderSunRays", "ProHubShaderDOF"
	}) do
		local o = Lighting:FindFirstChild(n)
		if o then o:Destroy() end
	end
end

local execName = (function()
	for _, fn in ipairs({ identifyexecutor, getexecutorname, get_executor_name }) do
		if type(fn) == "function" then
			local ok, n = pcall(fn)
			if ok and type(n) == "string" and n ~= "" then
				local t = n:match("^%s*(.-)%s*$")
				return t:lower():find("arceus", 1, true) and "Arceus X" or t
			end
		end
	end
	return "Unknown"
end)()

local hubExecTitle = (function()
	local lo = execName:lower()
	if lo:find("arceus", 1, true) then return "Arceus" end
	if lo:find("delta", 1, true) then return "Delta" end
	if lo:find("codex", 1, true) then return "Codex" end
	if lo:find("real", 1, true) then return "Real" end
	return execName
end)()

local WHITE = Color3.fromRGB(255, 255, 255)
local TINT_DEFAULT = Color3.fromRGB(117, 82, 148)

local st = {
	language = "English",
	showComments = false,
	notifications = true,
	useExecutorName = false,
	winterWallpaper = false,
	pinMenuBar = false,
	freezeGraphics = false,
	coinChanger = false,
	coinValue = "999999",
	spectate = false,
	spectateTarget = "",
	powerFling = false,
	powerFlingPower = 500,
	silentGrab = false,
	silentGrabRadius = 32,
	antiGrab = false,
	antiRagdoll = false,
	antiBurn = false,
	antiKill = false,
	antiKick = false,
	antiLag = false,
	antiBlackHole = false,
	dildo = false,
	dildoLength = 12,
	fpsBoost = false,
	fullbright = false,
	noFog = false,
	customFov = false,
	fov = 70,
	thirdPerson = false,
	shaders = false,
	shadersType = "Realistic",
	rain = false,
	aura = false,
	auraColor = WHITE,
	jumpCircle = false,
	jumpCircleColor = WHITE,
	worldTint = false,
	worldTintColor = TINT_DEFAULT,
	winterMap = false,
	customGrabTrail = false,
	grabTrailColor = WHITE,
	customPallet = false,
	palletColor = WHITE,
	espBox = false,
	espStyle = "Corner",
	espColor = WHITE,
	espOpacity = 100,
	espFill = false,
	espHealth = true,
	espNames = false,
	espDistance = false,
	espMaxDist = 500,
	espLines = false,
	lineColor = WHITE,
	lineThickness = 1.5,
	lineOpacity = 85,
	fly = false,
	flySpeed = 60,
	walkSpeed = 16,
	jumpPower = 50,
	infJump = false,
	noclip = false
}

-- Multi-language dictionary (5 languages: English, Русский, 中文, 한국어, العربية)
local LangPack = {
	English = {
		Main = "Main", Combat = "Combat", Visuals = "Visuals", Misc = "Misc", Defense = "Defense", Player = "Player", Settings = "Settings",
		SearchPlaceholder = "Search features...", NoSearchResults = "No matching features", Go = "Go", Run = "Run",
		ExecutorInfo = "Executor Info", PlayerInfo = "Player Info", PlaceInfo = "Place Info", ServerInfo = "Server Info", PingInfo = "Ping Info", FpsInfo = "Fps Info", TimeInfo = "Time Info",
		PowerFling = "Power Fling", FlingPower = "Fling Power", SilentGrab = "Silent Grab", SilentGrabRadius = "Silent Grab Radius",
		FpsBoost = "Fps Boost", Aura = "Aura", AuraColor = "Aura Color", JumpCircles = "Jump Circles", JumpCirclesColor = "Jump Circles Color",
		WorldBloomTint = "World Bloom & Tint", WorldTintColor = "World Tint Color", WinterMap = "Winter Map",
		Shaders = "Shaders", ShadersType = "Shaders Type", Rain = "Rain",
		CustomGrabTrail = "Custom Grab Trail", GrabTrail = "Grab Trail", CustomPallet = "Custom Pallet", PalletColor = "Pallet Color",
		Dildo = "Dildo", DildoLength = "Dildo Length",
		EspBox = "ESP Box", BoxStyle = "Box Style", BoxColor = "Box Color", BoxOpacity = "Box Opacity", FillBox = "Fill Box",
		HealthBar = "Health Bar", ShowNames = "Show Names", ShowDistance = "Show Distance",
		EspLines = "ESP Lines", LineColor = "Line Color", LineThickness = "Line Thickness", LineOpacity = "Line Opacity", EspMaxDist = "ESP Max Distance",
		Fullbright = "Fullbright", NoFog = "No Fog", CustomFov = "Custom Fov", Fov = "Fov",
		PinMenuBar = "Pin Menu Bar", Spectate = "Spectate", SpectatePlayer = "Spectate Player",
		FreezeGraphics = "FreezeGraphics", CoinChanger = "Coin Changer", CoinAmount = "Coin Amount",
		ThirdPerson = "Third Person", UseExecutorName = "Use Executor Name", WinterWallpaper = "Winter Wallpaper",
		AntiGrab = "Anti Grab", AntiRagdoll = "Anti Ragdoll", AntiBurn = "Anti Burn", AntiKill = "Anti Kill",
		AntiKick = "Anti Kick", AntiLag = "Anti Lag", AntiBlackHole = "Anti Black Hole",
		Fly = "Fly", FlySpeed = "Fly Speed", WalkSpeed = "WalkSpeed", JumpPower = "Jump Power", InfinityJump = "Infinity Jump", Noclip = "Noclip",
		Language = "Language", ScriptNotifications = "Script Notifications", ShowComments = "Show Comments On Functions",
		ConfigName = "Config Name", SelectConfig = "Select Config", SaveConfig = "Save Config", LoadConfig = "Load Config",
		DeleteConfig = "Delete Config", RefreshConfigs = "Refresh Configs", AutoLoadConfig = "Auto Load Config"
	},
	["Русский"] = {
		Main = "Главная", Combat = "Бой", Visuals = "Визуалы", Misc = "Разное", Defense = "Защита", Player = "Игрок", Settings = "Настройки",
		SearchPlaceholder = "Поиск функций...", NoSearchResults = "Ничего не найдено", Go = "Перейти", Run = "Запуск",
		ExecutorInfo = "Инфо об инжекторе", PlayerInfo = "Инфо об игроке", PlaceInfo = "Инфо о плейсе", ServerInfo = "Инфо о сервере", PingInfo = "Пинг", FpsInfo = "FPS", TimeInfo = "Время",
		PowerFling = "Power Fling", FlingPower = "Сила отброса", SilentGrab = "Silent Grab", SilentGrabRadius = "Радиус Silent Grab",
		FpsBoost = "Fps Boost", Aura = "Аура", AuraColor = "Цвет ауры", JumpCircles = "Круги прыжка", JumpCirclesColor = "Цвет кругов прыжка",
		WorldBloomTint = "Блум и оттенок мира", WorldTintColor = "Цвет оттенка мира", WinterMap = "Зимняя карта",
		Shaders = "Шейдеры", ShadersType = "Тип шейдеров", Rain = "Дождь",
		CustomGrabTrail = "Свой след захвата", GrabTrail = "Цвет следа захвата", CustomPallet = "Свои палеты", PalletColor = "Цвет палет",
		Dildo = "Дилдо", DildoLength = "Длина дилдо",
		EspBox = "ESP Боксы", BoxStyle = "Стиль бокса", BoxColor = "Цвет бокса", BoxOpacity = "Прозрачность бокса", FillBox = "Заливка бокса",
		HealthBar = "Полоска здоровья", ShowNames = "Показывать имена", ShowDistance = "Показывать дистанцию",
		EspLines = "ESP Линии", LineColor = "Цвет линий", LineThickness = "Толщина линий", LineOpacity = "Прозрачность линий", EspMaxDist = "Макс. дистанция ESP",
		Fullbright = "Полная яркость", NoFog = "Без тумана", CustomFov = "Свой FOV", Fov = "Поле зрения (FOV)",
		PinMenuBar = "Закрепить панель меню", Spectate = "Наблюдение", SpectatePlayer = "Игрок для спека",
		FreezeGraphics = "Заморозка графики", CoinChanger = "Счётчик монет", CoinAmount = "Количество монет",
		ThirdPerson = "От 3-го лица", UseExecutorName = "Имя инжектора в заголовке", WinterWallpaper = "Зимние обои",
		AntiGrab = "Анти-захват", AntiRagdoll = "Анти-рэгдолл", AntiBurn = "Анти-огонь", AntiKill = "Анти-смерть",
		AntiKick = "Анти-кик", AntiLag = "Анти-лаг", AntiBlackHole = "Анти-чёрная дыра",
		Fly = "Полёт", FlySpeed = "Скорость полёта", WalkSpeed = "Скорость ходьбы", JumpPower = "Сила прыжка", InfinityJump = "Бесконечный прыжок", Noclip = "Ноуклип",
		Language = "Язык", ScriptNotifications = "Уведомления скрипта", ShowComments = "Показывать описания функций",
		ConfigName = "Имя конфига", SelectConfig = "Выбрать конфиг", SaveConfig = "Сохранить конфиг", LoadConfig = "Загрузить конфиг",
		DeleteConfig = "Удалить конфиг", RefreshConfigs = "Обновить конфиги", AutoLoadConfig = "Автозагрузка конфига"
	},
	["中文"] = {
		Main = "主页", Combat = "战斗", Visuals = "视觉", Misc = "杂项", Defense = "防御", Player = "玩家", Settings = "设置",
		SearchPlaceholder = "搜索功能...", NoSearchResults = "未找到匹配功能", Go = "前往", Run = "执行",
		ExecutorInfo = "注入器信息", PlayerInfo = "玩家信息", PlaceInfo = "地图信息", ServerInfo = "服务器信息", PingInfo = "延迟", FpsInfo = "帧率", TimeInfo = "当前时间",
		PowerFling = "强力投掷", FlingPower = "投掷力度", SilentGrab = "静默抓取", SilentGrabRadius = "静默抓取范围",
		FpsBoost = "帧率优化", Aura = "光环", AuraColor = "光环颜色", JumpCircles = "跳跃光环", JumpCirclesColor = "跳跃光环颜色",
		WorldBloomTint = "泛光与色调", WorldTintColor = "色调颜色", WinterMap = "冬季地图",
		Shaders = "着色器", ShadersType = "着色器类型", Rain = "下雨特效",
		CustomGrabTrail = "自定义抓取轨迹", GrabTrail = "抓取轨迹颜色", CustomPallet = "自定义托盘", PalletColor = "托盘颜色",
		Dildo = "假阳具", DildoLength = "长度节数",
		EspBox = "方框透视", BoxStyle = "方框样式", BoxColor = "方框颜色", BoxOpacity = "方框不透明度", FillBox = "填充方框",
		HealthBar = "生命条", ShowNames = "显示名称", ShowDistance = "显示距离",
		EspLines = "射线透视", LineColor = "射线颜色", LineThickness = "射线粗细", LineOpacity = "射线不透明度", EspMaxDist = "透视最大距离",
		Fullbright = "全局高亮", NoFog = "去雾", CustomFov = "自定义视野", Fov = "视野角度",
		PinMenuBar = "固定菜单栏", Spectate = "观察视角", SpectatePlayer = "观察玩家",
		FreezeGraphics = "锁定画质", CoinChanger = "金币修改显示", CoinAmount = "金币数量",
		ThirdPerson = "第三人称", UseExecutorName = "使用注入器名称", WinterWallpaper = "冬季壁纸",
		AntiGrab = "防抓取", AntiRagdoll = "防布娃娃", AntiBurn = "防火烧", AntiKill = "防秒杀",
		AntiKick = "防踢出", AntiLag = "防卡顿轰炸", AntiBlackHole = "防黑洞",
		Fly = "飞行", FlySpeed = "飞行速度", WalkSpeed = "移动速度", JumpPower = "跳跃力度", InfinityJump = "无限跳跃", Noclip = "穿墙模式",
		Language = "语言", ScriptNotifications = "脚本通知", ShowComments = "显示功能说明",
		ConfigName = "配置名称", SelectConfig = "选择配置", SaveConfig = "保存配置", LoadConfig = "加载配置",
		DeleteConfig = "删除配置", RefreshConfigs = "刷新配置", AutoLoadConfig = "自动加载配置"
	},
	["한국어"] = {
		Main = "메인", Combat = "전투", Visuals = "비주얼", Misc = "기타", Defense = "방어", Player = "플레이어", Settings = "설정",
		SearchPlaceholder = "기능 검색...", NoSearchResults = "일치하는 기능 없음", Go = "이동", Run = "실행",
		ExecutorInfo = "익스큐터 정보", PlayerInfo = "플레이어 정보", PlaceInfo = "맵 정보", ServerInfo = "서버 정보", PingInfo = "핑", FpsInfo = "FPS", TimeInfo = "현재 시간",
		PowerFling = "파워 플링", FlingPower = "플링 위력", SilentGrab = "사일런트 그랩", SilentGrabRadius = "사일런트 그랩 반경",
		FpsBoost = "FPS 부스트", Aura = "오라", AuraColor = "오라 색상", JumpCircles = "점프 링", JumpCirclesColor = "점프 링 색상",
		WorldBloomTint = "블룸 및 색조", WorldTintColor = "색조 색상", WinterMap = "겨울 맵",
		Shaders = "셰이더", ShadersType = "셰이더 유형", Rain = "비 효과",
		CustomGrabTrail = "커스텀 그랩 궤적", GrabTrail = "그랩 궤적 색상", CustomPallet = "커스텀 팔레트", PalletColor = "팔레트 색상",
		Dildo = "딜도", DildoLength = "딜도 길이",
		EspBox = "ESP 박스", BoxStyle = "박스 스타일", BoxColor = "박스 색상", BoxOpacity = "박스 불투명도", FillBox = "박스 채우기",
		HealthBar = "체력 바", ShowNames = "이름 표시", ShowDistance = "거리 표시",
		EspLines = "ESP 라인", LineColor = "라인 색상", LineThickness = "라인 두께", LineOpacity = "라인 불투명도", EspMaxDist = "ESP 최대 거리",
		Fullbright = "풀브라이트", NoFog = "안개 제거", CustomFov = "커스텀 FOV", Fov = "시야각(FOV)",
		PinMenuBar = "메뉴 바 고정", Spectate = "관전", SpectatePlayer = "관전 대상",
		FreezeGraphics = "그래픽 고정", CoinChanger = "코인 표시 변경", CoinAmount = "코인 수량",
		ThirdPerson = "3인칭 시점", UseExecutorName = "익스큐터 이름 사용", WinterWallpaper = "겨울 배경화면",
		AntiGrab = "안티 그랩", AntiRagdoll = "안티 래그돌", AntiBurn = "안티 화상", AntiKill = "안티 킬",
		AntiKick = "안티 킥", AntiLag = "안티 렉", AntiBlackHole = "안티 블랙홀",
		Fly = "플라이", FlySpeed = "비행 속도", WalkSpeed = "이동 속도", JumpPower = "점프력", InfinityJump = "무한 점프", Noclip = "노클립",
		Language = "언어", ScriptNotifications = "스크립트 알림", ShowComments = "기능 설명 표시",
		ConfigName = "설정 이름", SelectConfig = "설정 선택", SaveConfig = "설정 저장", LoadConfig = "설정 불러오기",
		DeleteConfig = "설정 삭제", RefreshConfigs = "설정 새로고침", AutoLoadConfig = "설정 자동 로드"
	},
	["العربية"] = {
		Main = "الرئيسية", Combat = "القتال", Visuals = "المظهر", Misc = "متنوع", Defense = "الدفاع", Player = "اللاعب", Settings = "الإعدادات",
		SearchPlaceholder = "ابحث عن ميزة...", NoSearchResults = "لا توجد نتائج", Go = "انتقال", Run = "تشغيل",
		ExecutorInfo = "معلومات المحقن", PlayerInfo = "معلومات اللاعب", PlaceInfo = "معلومات المكان", ServerInfo = "معلومات الخادم", PingInfo = "البينغ", FpsInfo = "الإطارات", TimeInfo = "الوقت",
		PowerFling = "قوة القذف", FlingPower = "قوة الدفع", SilentGrab = "إمساك صامت", SilentGrabRadius = "نطاق الإمساك الصامت",
		FpsBoost = "تحسين الإطارات", Aura = "هالة", AuraColor = "لون الهالة", JumpCircles = "حلقات القفز", JumpCirclesColor = "لون حلقات القفز",
		WorldBloomTint = "توهج وتلوين العالم", WorldTintColor = "لون التلوين", WinterMap = "خريطة الشتاء",
		Shaders = "المظلات الضوئية", ShadersType = "نوع المظللات", Rain = "مطر",
		CustomGrabTrail = "أثر الإمساك المخصص", GrabTrail = "لون أثر الإمساك", CustomPallet = "منصات مخصصة", PalletColor = "لون المنصات",
		Dildo = "ديلدو", DildoLength = "الطول",
		EspBox = "صناديق ESP", BoxStyle = "نمط الصندوق", BoxColor = "لون الصندوق", BoxOpacity = "شفافية الصندوق", FillBox = "تعبئة الصندوق",
		HealthBar = "شريط الصحة", ShowNames = "إظهار الأسماء", ShowDistance = "إظهار المسافة",
		EspLines = "خطوط ESP", LineColor = "لون الخط", LineThickness = "سماكة الخط", LineOpacity = "شفافية الخط", EspMaxDist = "أقصى مسافة ESP",
		Fullbright = "إضاءة كاملة", NoFog = "إزالة الضباب", CustomFov = "مجال رؤية مخصص", Fov = "مجال الرؤية",
		PinMenuBar = "تثبيت شريط القائمة", Spectate = "مراقبة", SpectatePlayer = "لاعب للمراقبة",
		FreezeGraphics = "تثبيت الرسومات", CoinChanger = "مغير العملات", CoinAmount = "عدد العملات",
		ThirdPerson = "منظور الشخص الثالث", UseExecutorName = "اسم المحقن للعنوان", WinterWallpaper = "خلفية شتوية",
		AntiGrab = "مضاد الإمساك", AntiRagdoll = "مضاد السقوط", AntiBurn = "مضاد الحرق", AntiKill = "مضاد القتل",
		AntiKick = "مضاد الطرد", AntiLag = "مضاد التقطيع", AntiBlackHole = "مضاد الثقب الأسود",
		Fly = "طيران", FlySpeed = "سرعة الطيران", WalkSpeed = "سرعة المشي", JumpPower = "قوة القفز", InfinityJump = "قفز لا نهائي", Noclip = "اختراق الجدران",
		Language = "اللغة", ScriptNotifications = "إشعارات السكربت", ShowComments = "إظهار وصف الوظائف",
		ConfigName = "اسم الإعداد", SelectConfig = "اختر إعدادًا", SaveConfig = "حفظ الإعداد", LoadConfig = "تحميل الإعداد",
		DeleteConfig = "حذف الإعداد", RefreshConfigs = "تحديث الإعدادات", AutoLoadConfig = "تحميل تلقائي"
	}
}

local function L(key)
	local pack = LangPack[st.language] or LangPack.English
	return pack[key] or LangPack.English[key] or key
end

pcall(function()
	if type(hookmetamethod) == "function" then
		local oldIdx
		oldIdx = hookmetamethod(game, "__index", function(self, k)
			if not checkcaller() and typeof(self) == "Instance" and self:IsA("Humanoid") and LP.Character and self:IsDescendantOf(LP.Character) then
				if k == "WalkSpeed" and st.walkSpeed ~= 16 then return 16 end
				if k == "JumpPower" and st.jumpPower ~= 50 then return 50 end
				if k == "PlatformStand" and st.fly then return false end
			end
			return oldIdx(self, k)
		end)
	end
end)

pcall(function()
	if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
		local oldNc
		oldNc = hookmetamethod(game, "__namecall", function(self, ...)
			if st.antiKick and not (type(checkcaller) == "function" and checkcaller()) and self == LP then
				local m = getnamecallmethod()
				if m == "Kick" or m == "kick" then return end
			end
			return oldNc(self, ...)
		end)
	end
end)

pcall(function()
	if type(hookfunction) == "function" and type(LP.Kick) == "function" then
		local oldKick
		oldKick = hookfunction(LP.Kick, function(self, ...)
			if st.antiKick and self == LP then return end
			return oldKick(self, ...)
		end)
	end
end)

pcall(function()
	WindUI:AddTheme({
		Name = "ProHubDark",
		Accent = "#FFFFFF",
		Dialog = "#0A0A0D",
		Outline = "#22222A",
		Text = "#F2F2F7",
		Placeholder = "#8A8A98",
		Background = "#07070A",
		Button = "#131318",
		Icon = "#FFFFFF"
	})
end)

local Window = WindUI:CreateWindow({
	Title = "ProHub",
	Icon = "zap",
	Author = "Fling Things And People",
	Folder = "ProHub",
	Size = UDim2.fromOffset(560, 400),
	MinSize = Vector2.new(440, 300),
	Transparent = true,
	Theme = "ProHubDark",
	SideBarWidth = 160,
	HasOutline = true
})

pcall(function()
	Window:EditOpenButton({
		Title = "ProHub",
		Icon = "zap",
		CornerRadius = UDim.new(1, 0),
		StrokeThickness = 1.5,
		Color = ColorSequence.new(Color3.fromRGB(8, 8, 10), Color3.fromRGB(18, 18, 22)),
		OnlyMobile = false,
		Enabled = true,
		Draggable = true
	})
end)

local function notify(m, d)
	if st.notifications then
		pcall(function()
			WindUI:Notify({ Title = (st.useExecutorName and hubExecTitle or "ProHub"), Content = m, Duration = d or 2 })
		end)
	end
end

local MainTab = Window:Tab({ Title = "Main", Icon = "house" })
local CombatTab = Window:Tab({ Title = "Combat", Icon = "swords" })
local VisualsTab = Window:Tab({ Title = "Visuals", Icon = "eye" })
local MiscTab = Window:Tab({ Title = "Misc", Icon = "layers" })
local DefenseTab = Window:Tab({ Title = "Defense", Icon = "shield" })
local PlayerTab = Window:Tab({ Title = "Player", Icon = "user" })
local SettingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })

local tabRefs = {
	{ tab = MainTab, key = "Main", defaultTitle = "Main" },
	{ tab = CombatTab, key = "Combat", defaultTitle = "Combat" },
	{ tab = VisualsTab, key = "Visuals", defaultTitle = "Visuals" },
	{ tab = MiscTab, key = "Misc", defaultTitle = "Misc" },
	{ tab = DefenseTab, key = "Defense", defaultTitle = "Defense" },
	{ tab = PlayerTab, key = "Player", defaultTitle = "Player" },
	{ tab = SettingsTab, key = "Settings", defaultTitle = "Settings" }
}

local regItems, cfgControls, searchableFeatures = {}, {}, {}
local refreshSearchView = nil

local function findCard(t)
	local roots = { CoreGui, LP:FindFirstChild("PlayerGui") }
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and typeof(h) == "Instance" then table.insert(roots, 1, h) end
	end
	for _, r in ipairs(roots) do
		if r then
			for _, o in ipairs(r:GetDescendants()) do
				if o:IsA("TextLabel") and o.Text == t then
					local cur = o.Parent
					while cur and cur.Parent do
						if cur.Parent:IsA("ScrollingFrame") then return cur, o end
						cur = cur.Parent
					end
				end
			end
		end
	end
end

local function applyLocalizedTitle(it)
	local lblText = it.langKey and L(it.langKey) or it.title
	pcall(function()
		if it.elem and it.elem.SetTitle then it.elem:SetTitle(lblText) end
	end)
	if it.card and it.card.Parent and it.lbl and it.lbl.Parent then
		it.lbl.Text = lblText
	elseif it.elem then
		local card, lbl = findCard(it.title)
		if not card and it.langKey then
			for _, pack in pairs(LangPack) do
				if pack[it.langKey] then
					card, lbl = findCard(pack[it.langKey])
					if card then break end
				end
			end
		end
		if card then
			it.card, it.lbl = card, lbl
			if lbl then lbl.Text = lblText end
		end
	end
end

local function updateCard(it)
	applyLocalizedTitle(it)
	local el = it.elem
	if not it.desc then return end
	if st.showComments then pcall(function() if el.SetDesc then el:SetDesc(it.desc) end end) end
	local card, lbl = it.card, it.lbl
	if not card or not card.Parent then
		card, lbl = findCard(it.langKey and L(it.langKey) or it.title) or findCard(it.title)
		it.card, it.lbl = card, lbl
	end
	if not card then return end
	local usc = card:FindFirstChildOfClass("UISizeConstraint")
	if it.minY == nil then
		it.minY = usc and usc.MinSize.Y or 0
		it.auto = card.AutomaticSize
		it.sz = card.Size
	end
	local uiD = type(el) == "table" and type(el.UIElements) == "table" and el.UIElements.Desc or nil
	if typeof(uiD) == "Instance" and uiD:IsA("TextLabel") then
		uiD.Visible = st.showComments
	else
		for _, d in ipairs(card:GetDescendants()) do
			if d:IsA("TextLabel") and d ~= lbl and not d:FindFirstAncestorWhichIsA("GuiButton") and (d.Text == "" or d.Text == it.desc) then
				d.Visible = st.showComments
			end
		end
	end
	if st.showComments then
		if usc then usc.MinSize = Vector2.new(usc.MinSize.X, it.minY) end
		card.AutomaticSize, card.Size = it.auto, it.sz
	else
		if usc then usc.MinSize = Vector2.new(usc.MinSize.X, 0) end
		card.AutomaticSize = Enum.AutomaticSize.Y
	end
end

local function reg(e, t, d, langKey)
	local it = { elem = e, title = t, desc = d, langKey = langKey }
	table.insert(regItems, it)
	return it
end

local function registerSearchItem(meta)
	table.insert(searchableFeatures, meta)
end

local function refreshUI()
	for _, tr in ipairs(tabRefs) do
		local loc = L(tr.key)
		pcall(function()
			if tr.tab and tr.tab.SetTitle then tr.tab:SetTitle(loc) end
		end)
	end
	for _, it in ipairs(regItems) do
		updateCard(it)
	end
	if refreshSearchView then pcall(refreshSearchView) end
end

local function numVal(v, fb)
	return type(v) == "number" and v or (type(v) == "table" and tonumber(v.Value or v.Default or v.Current) or fb)
end

local function addTog(tab, tabKey, k, t, langKey, d, def, fn, noCfg)
	local toggleFn = nil
	local el = tab:Toggle({
		Title = t,
		Value = def,
		Callback = function(v)
			local b = v and true or false
			if k then st[k] = b end
			if fn then fn(b) end
		end
	})
	toggleFn = function()
		local nextVal = not (k and st[k] or false)
		if k then st[k] = nextVal end
		pcall(function() el:Set(nextVal) end)
		if fn then fn(nextVal) end
	end
	reg(el, t, d, langKey)
	registerSearchItem({
		key = k or t,
		tab = tab,
		tabKey = tabKey,
		langKey = langKey or t,
		fallbackTitle = t,
		desc = d,
		kind = "toggle",
		getState = function() return k and st[k] or false end,
		action = toggleFn
	})
	if k and not noCfg then
		cfgControls[k] = {
			kind = "bool",
			get = function() return st[k] end,
			set = function(v)
				st[k] = v
				pcall(function() el:Set(v) end)
				if fn then fn(v) end
			end
		}
	end
	return el
end

local function addSld(tab, tabKey, k, t, langKey, d, mn, mx, df, sp, fn)
	local el = tab:Slider({
		Title = t,
		Step = sp,
		Value = { Min = mn, Max = mx, Default = df },
		Callback = function(v)
			local n = numVal(v, df)
			st[k] = n
			if fn then fn(n) end
		end
	})
	reg(el, t, d, langKey)
	registerSearchItem({
		key = k,
		tab = tab,
		tabKey = tabKey,
		langKey = langKey or t,
		fallbackTitle = t,
		desc = d,
		kind = "slider",
		getValue = function() return st[k] end
	})
	cfgControls[k] = {
		kind = "num",
		get = function() return st[k] end,
		set = function(v)
			st[k] = v
			pcall(function() el:Set(v) end)
			if fn then fn(v) end
		end
	}
	return el
end

local function addCol(tab, tabKey, k, t, langKey, d, dc, fn)
	local el = tab:Colorpicker({
		Title = t,
		Default = dc,
		Value = dc,
		Callback = function(c)
			local col = parseCol(c, st[k])
			st[k] = col
			if fn then fn(col) end
		end
	})
	reg(el, t, d, langKey)
	registerSearchItem({
		key = k,
		tab = tab,
		tabKey = tabKey,
		langKey = langKey or t,
		fallbackTitle = t,
		desc = d,
		kind = "color"
	})
	cfgControls[k] = {
		kind = "col",
		get = function() return { r = st[k].R, g = st[k].G, b = st[k].B } end,
		set = function(v)
			local c = Color3.new(v.r, v.g, v.b)
			st[k] = c
			pcall(function()
				if el.Set then el:Set(c) elseif el.SetValue then el:SetValue(c) end
			end)
			if fn then fn(c) end
		end
	}
	return el
end

local function addDrp(tab, tabKey, k, t, langKey, d, vals, df, fn)
	local el = tab:Dropdown({
		Title = t,
		Values = vals,
		Value = df,
		Callback = function(v)
			local p = type(v) == "table" and (v.Value or v[1]) or v
			if type(p) == "string" and p ~= "" then
				if k then st[k] = p end
				if fn then fn(p) end
			end
		end
	})
	pcall(function() if el.Set then el:Set(df) end end)
	reg(el, t, d, langKey)
	registerSearchItem({
		key = k or t,
		tab = tab,
		tabKey = tabKey,
		langKey = langKey or t,
		fallbackTitle = t,
		desc = d,
		kind = "dropdown",
		getValue = function() return k and st[k] or df end
	})
	if k then
		cfgControls[k] = {
			kind = "str",
			get = function() return st[k] end,
			set = function(v)
				st[k] = v
				pcall(function() el:Set(v) end)
				if fn then fn(v) end
			end
		}
	end
	return el
end

local function addBtn(tab, tabKey, t, langKey, d, fn)
	local el = tab:Button({ Title = t, Callback = fn })
	reg(el, t, d, langKey)
	registerSearchItem({
		key = t,
		tab = tab,
		tabKey = tabKey,
		langKey = langKey or t,
		fallbackTitle = t,
		desc = d,
		kind = "button",
		action = fn
	})
	return el
end

-- Main Tab
local ExecutorInfo = MainTab:Paragraph({ Title = "Executor Info", Desc = "Executor: " .. execName })
local PlayerInfo = MainTab:Paragraph({ Title = "Player Info", Desc = string.format("Account Age: %d days", LP.AccountAge) })
local lastOnline = tostring(#Players:GetPlayers())
local PlaceInfo = MainTab:Paragraph({ Title = "Place Info", Desc = "FTAP Online: " .. lastOnline })
local ServerInfo = MainTab:Paragraph({ Title = "Server Info", Desc = string.format("Online: %d/%d", #Players:GetPlayers(), Players.MaxPlayers) })
local PingInfo = MainTab:Paragraph({ Title = "Ping Info", Desc = "Ping: 0 ms" })
local FpsInfo = MainTab:Paragraph({ Title = "Fps Info", Desc = "FPS: 60" })
local TimeInfo = MainTab:Paragraph({ Title = "Time Info", Desc = "Time: " .. os.date("%H:%M") })

reg(ExecutorInfo, "Executor Info", nil, "ExecutorInfo")
reg(PlayerInfo, "Player Info", nil, "PlayerInfo")
reg(PlaceInfo, "Place Info", nil, "PlaceInfo")
reg(ServerInfo, "Server Info", nil, "ServerInfo")
reg(PingInfo, "Ping Info", nil, "PingInfo")
reg(FpsInfo, "Fps Info", nil, "FpsInfo")
reg(TimeInfo, "Time Info", nil, "TimeInfo")

-- Shared Visual / Gameplay Helpers
local fpsCache = {
	active = false,
	q = nil,
	sh = Lighting.GlobalShadows,
	sf = Lighting.ShadowSoftness,
	w = nil,
	ef = setmetatable({}, { __mode = "k" }),
	sd = setmetatable({}, { __mode = "k" }),
	pe = setmetatable({}, { __mode = "k" })
}

local function isProHub(o)
	if not o then return true end
	if o.Name:find("ProHub", 1, true) then return true end
	local p = o.Parent
	while p and p ~= workspace and p ~= game do
		if p.Name:find("ProHub", 1, true) then return true end
		p = p.Parent
	end
	return false
end

local function isInPlayerChar(o)
	local cur = o
	while cur and cur ~= workspace and cur ~= game do
		if cur:IsA("Model") and Players:GetPlayerFromCharacter(cur) then return true end
		cur = cur.Parent
	end
	return false
end

local function isPalletName(name)
	if type(name) ~= "string" then return false end
	local ln = name:lower()
	return ln:find("pallet", 1, true) ~= nil and ln:find("palette", 1, true) == nil
end

local function isPalletContainer(o)
	if not o or isProHub(o) then return false end
	return (o:IsA("Model") or o:IsA("Folder") or o:IsA("Tool")) and isPalletName(o.Name) and not isInPlayerChar(o)
end

local function hasPalletAncestor(o)
	local p = o
	while p and p ~= workspace and p ~= game do
		if isPalletContainer(p) then return true end
		p = p.Parent
	end
	return false
end

local function isPalletProtected(o)
	if not o then return false end
	if o.Name:find("ProHub_Pallet", 1, true) then return true end
	if isInPlayerChar(o) then return false end
	if isPalletName(o.Name) then return true end
	local p = o.Parent
	while p and p ~= workspace and p ~= game do
		if isPalletName(p.Name) then return true end
		p = p.Parent
	end
	return false
end

-- Custom Grab Trail Engine (FTAP, includes small grab sphere & live color refresh)
local isGrabVisual, setCustomGrabTrail, updateGrabTrail, onGrabTrailColorChanged, stopGrabTrail, bindCharGrab
do
	local grabTrailObjs = setmetatable({}, { __mode = "k" })
	local origGrabCols = setmetatable({}, { __mode = "k" })
	local watchedGrabContainers = setmetatable({}, { __mode = "k" })
	local charGrabConn, camGrabConn, camPropConn = nil, nil, nil
	local activeGrabContainer = nil
	local lastDeepGrabScan = 0
	local cachedGrabCol, cachedGrabSeq = nil, nil
	local lpNameLower = LP.Name:lower()

	local function getGrabSeq(col)
		if cachedGrabCol ~= col or not cachedGrabSeq then
			cachedGrabCol = col
			cachedGrabSeq = ColorSequence.new(col)
		end
		return cachedGrabSeq
	end

	local function isGrabContainer(o)
		if not o or isProHub(o) then return false end
		local ln = o.Name:lower()
		return ln == "grabparts" or ln == "dragpart" or ln == "beampart" or ln == "grabbeam"
			or ln == "grabline" or ln == "grabtrail" or ln == "linepart" or ln == "grablines"
			or ln == "grablinepart" or ln == "grabsphere" or ln == "grabball" or ln == "grabdot"
	end

	local function hasGrabContainerAncestor(inst)
		local p = inst
		while p and p ~= workspace and p ~= game do
			if isGrabContainer(p) then return true end
			p = p.Parent
		end
		return false
	end

	local function isSmallGrabSpherePart(o)
		if not o or not o:IsA("BasePart") or o == activeGrabPart then return false end
		if o:FindFirstAncestorWhichIsA("Accessory") or o:FindFirstAncestorWhichIsA("Tool") then return false end
		local parentModel = o:FindFirstAncestorOfClass("Model")
		if parentModel and Players:GetPlayerFromCharacter(parentModel) then return false end
		local ln = o.Name:lower()
		local isBall = (o:IsA("Part") and o.Shape == Enum.PartType.Ball)
		local looksLikeSphere = isBall or ln:find("sphere", 1, true) or ln:find("ball", 1, true)
			or ln:find("orb", 1, true) or ln:find("dot", 1, true) or ln:find("grab", 1, true) or ln:find("drag", 1, true)
		if not looksLikeSphere then return false end
		if o.Size.Magnitude > 4.5 then return false end
		if activeGrabContainer ~= nil then
			if workspace.CurrentCamera and o:IsDescendantOf(workspace.CurrentCamera) then return true end
			if LP.Character and o:IsDescendantOf(LP.Character) then return true end
			if isBall and not o.Anchored then return true end
		end
		return false
	end

	isGrabVisual = function(o, fromGrabContainer)
		if not o or isProHub(o) then return false end
		if not fromGrabContainer and (o:FindFirstAncestorWhichIsA("Accessory") or o:FindFirstAncestorWhichIsA("Tool")) then
			return false
		end
		if o:IsA("Beam") or o:IsA("Trail") or o:IsA("ParticleEmitter") or o:IsA("SelectionBox")
			or o:IsA("Highlight") or o:IsA("LineHandleAdornment") or o:IsA("CylinderHandleAdornment") or o:IsA("SphereHandleAdornment") then
			if fromGrabContainer or hasGrabContainerAncestor(o.Parent) then return true end
			local ln = o.Name:lower()
			if ln:find("grab", 1, true) or ln:find("drag", 1, true) or ln:find("sphere", 1, true) or ln:find("ball", 1, true) then return true end
			local pName = o.Parent and o.Parent.Name:lower() or ""
			if pName:find(lpNameLower, 1, true) and (pName:find("line", 1, true) or pName:find("beam", 1, true) or pName:find("grab", 1, true) or pName:find("sphere", 1, true) or pName:find("ball", 1, true)) then return true end
			if o:IsA("Beam") or o:IsA("Trail") then
				local a0, a1 = o.Attachment0, o.Attachment1
				for _, a in ipairs({ a0, a1 }) do
					if a and a.Parent then
						if hasGrabContainerAncestor(a.Parent) then return true end
						if activeGrabPart and (a.Parent == activeGrabPart or a.Parent:IsDescendantOf(activeGrabPart)) then return true end
						if workspace.CurrentCamera and a.Parent:IsDescendantOf(workspace.CurrentCamera) then return true end
					end
				end
				if (ln:find("line", 1, true) or ln:find("beam", 1, true)) and (a0 or a1) then
					for _, a in ipairs({ a0, a1 }) do
						if a and a.Parent and LP.Character and a.Parent:IsDescendantOf(LP.Character) then return true end
					end
				end
			end
		elseif o:IsA("BasePart") then
			local ln = o.Name:lower()
			if ln:find("grabline", 1, true) or ln:find("grabbeam", 1, true) or ln:find("grabsphere", 1, true)
				or ln:find("grabball", 1, true) or ln:find("grabdot", 1, true) then return true end
			if (fromGrabContainer or hasGrabContainerAncestor(o.Parent)) and o ~= activeGrabPart then
				return true
			end
			if isSmallGrabSpherePart(o) then return true end
		elseif o:IsA("Color3Value") then
			local ln = o.Name:lower()
			if (fromGrabContainer or hasGrabContainerAncestor(o.Parent)) and ln:find("color", 1, true) then return true end
			if ln:find("grabcolor", 1, true) or ln:find("grablinecolor", 1, true)
				or ln:find("grabbeamcolor", 1, true) or ln:find("grabspherecolor", 1, true) then return true end
		end
		return false
	end

	local function applyGrabColor(obj, col, forceRefresh)
		if not obj or not obj.Parent then return end
		local seq = getGrabSeq(col)
		pcall(function()
			if obj:IsA("Trail") then
				if origGrabCols[obj] == nil then origGrabCols[obj] = { prop = "Color", val = obj.Color } end
				obj.Color = seq
				if forceRefresh then pcall(function() obj:Clear() end) end
			elseif obj:IsA("Beam") then
				if origGrabCols[obj] == nil then origGrabCols[obj] = { prop = "Color", val = obj.Color } end
				obj.Color = seq
				if forceRefresh and obj.Enabled then
					obj.Enabled = false
					obj.Enabled = true
				end
			elseif obj:IsA("ParticleEmitter") then
				if origGrabCols[obj] == nil then origGrabCols[obj] = { prop = "Color", val = obj.Color } end
				obj.Color = seq
				if forceRefresh and obj.Enabled then
					obj.Enabled = false
					obj.Enabled = true
				end
			elseif obj:IsA("SelectionBox") or obj:IsA("LineHandleAdornment") or obj:IsA("CylinderHandleAdornment") or obj:IsA("SphereHandleAdornment") then
				if origGrabCols[obj] == nil then origGrabCols[obj] = { prop = "Color3", val = obj.Color3 } end
				obj.Color3 = col
			elseif obj:IsA("Highlight") then
				if origGrabCols[obj] == nil then origGrabCols[obj] = { prop = "Highlight", f = obj.FillColor, o = obj.OutlineColor } end
				obj.FillColor, obj.OutlineColor = col, col
			elseif obj:IsA("BasePart") then
				if origGrabCols[obj] == nil then origGrabCols[obj] = { prop = "Color", val = obj.Color } end
				obj.Color = col
			elseif obj:IsA("Color3Value") then
				if origGrabCols[obj] == nil then origGrabCols[obj] = { prop = "Value", val = obj.Value } end
				obj.Value = col
			end
		end)
	end

	local function trackGrabObj(obj, fromGrabContainer, forceRefresh)
		if not st.customGrabTrail or not isGrabVisual(obj, fromGrabContainer) then return end
		local isNew = not grabTrailObjs[obj]
		grabTrailObjs[obj] = true
		applyGrabColor(obj, st.grabTrailColor, forceRefresh or isNew)
	end

	local function disconnectGrabWatchers()
		for _, cs in pairs(watchedGrabContainers) do
			for _, c in ipairs(cs) do if c and c.Connected then c:Disconnect() end end
		end
		table.clear(watchedGrabContainers)
		activeGrabContainer = nil
		activeGrabPart = nil
	end

	local function restoreGrabColors()
		disconnectGrabWatchers()
		for obj, rec in pairs(origGrabCols) do
			if obj and obj.Parent then
				pcall(function()
					if rec.prop == "Highlight" then obj.FillColor, obj.OutlineColor = rec.f, rec.o
					else obj[rec.prop] = rec.val end
				end)
			end
		end
		table.clear(origGrabCols)
		table.clear(grabTrailObjs)
		cachedGrabCol, cachedGrabSeq = nil, nil
	end

	local function watchGrabContainer(container)
		if not container or not container.Parent or watchedGrabContainers[container] then return end
		local list = {}
		watchedGrabContainers[container] = list
		activeGrabContainer = container
		trackGrabObj(container, true, true)
		for _, d in ipairs(container:GetDescendants()) do trackGrabObj(d, true, true) end
		table.insert(list, container.DescendantAdded:Connect(function(d)
			if alive and st.customGrabTrail then trackGrabObj(d, true, true) end
		end))
		table.insert(list, container.AncestryChanged:Connect(function(_, parent)
			if parent == nil then
				for _, c in ipairs(list) do if c and c.Connected then c:Disconnect() end end
				watchedGrabContainers[container] = nil
				if activeGrabContainer == container then
					activeGrabContainer = nil
					activeGrabPart = nil
				end
			end
		end))
		task.spawn(function()
			local tEnd = tick() + 0.8
			while container.Parent and watchedGrabContainers[container] == list and tick() < tEnd and st.customGrabTrail do
				local gp = extractGrabbedPart(container)
				if gp then
					activeGrabPart = gp
					if not gp:FindFirstAncestorWhichIsA("Accessory") and not gp:FindFirstAncestorWhichIsA("Tool") then
						for _, d in ipairs(gp:GetDescendants()) do
							if d:IsA("Trail") or d:IsA("Beam") or d:IsA("ParticleEmitter") or d:IsA("SphereHandleAdornment") or isSmallGrabSpherePart(d) then
								trackGrabObj(d, true, true)
							end
						end
						table.insert(list, gp.DescendantAdded:Connect(function(d)
							if alive and st.customGrabTrail and (d:IsA("Trail") or d:IsA("Beam") or d:IsA("ParticleEmitter") or d:IsA("SphereHandleAdornment") or isSmallGrabSpherePart(d)) then
								trackGrabObj(d, true, true)
							end
						end))
					end
					break
				end
				task.wait(0.03)
			end
		end)
	end

	local function inspectDescendant(d, forceRefresh)
		if not alive or not st.customGrabTrail or not d or isProHub(d) then return end
		if isGrabContainer(d) then
			watchGrabContainer(d)
		elseif isGrabVisual(d, false) then
			trackGrabObj(d, false, forceRefresh)
		elseif d:IsA("Beam") or d:IsA("Trail") or d:IsA("BasePart") then
			task.delay(0.04, function()
				if alive and st.customGrabTrail and d and d.Parent and isGrabVisual(d, false) then
					trackGrabObj(d, false, true)
				end
			end)
		end
	end

	local function scanNode(node, forceRefresh)
		if not node or not st.customGrabTrail then return end
		for _, d in ipairs(node:GetDescendants()) do
			if isGrabContainer(d) then watchGrabContainer(d)
			elseif isGrabVisual(d, false) then trackGrabObj(d, false, forceRefresh) end
		end
	end

	local function scanAllGrabTrails(forceRefresh, forceDeep)
		if not st.customGrabTrail then return end
		for c in pairs(watchedGrabContainers) do
			if c and c.Parent then
				for _, d in ipairs(c:GetDescendants()) do trackGrabObj(d, true, forceRefresh) end
			end
		end
		for _, o in ipairs(workspace:GetChildren()) do
			if isGrabContainer(o) then watchGrabContainer(o)
			elseif isGrabVisual(o, false) then trackGrabObj(o, false, forceRefresh) end
		end
		if activeGrabPart and activeGrabPart.Parent then
			for _, d in ipairs(activeGrabPart:GetDescendants()) do
				if d:IsA("Trail") or d:IsA("Beam") or d:IsA("ParticleEmitter") or d:IsA("SphereHandleAdornment") or isSmallGrabSpherePart(d) then
					trackGrabObj(d, true, forceRefresh)
				end
			end
		end
		if workspace.CurrentCamera then scanNode(workspace.CurrentCamera, forceRefresh) end
		if LP.Character then scanNode(LP.Character, forceRefresh) end
		local tr = workspace:FindFirstChildOfClass("Terrain")
		if tr then
			for _, d in ipairs(tr:GetChildren()) do
				if isGrabVisual(d, false) then trackGrabObj(d, false, forceRefresh) end
			end
		end
		if forceDeep or (tick() - lastDeepGrabScan) >= 0.25 then
			lastDeepGrabScan = tick()
			for _, d in ipairs(workspace:GetDescendants()) do
				if isGrabContainer(d) then watchGrabContainer(d)
				elseif isGrabVisual(d, false) then trackGrabObj(d, false, forceRefresh) end
			end
		end
	end

	bindCharGrab = function(c)
		if charGrabConn and charGrabConn.Connected then charGrabConn:Disconnect() end
		charGrabConn = nil
		if not c then return end
		if st.customGrabTrail then scanNode(c, true) end
		charGrabConn = c.DescendantAdded:Connect(function(d)
			inspectDescendant(d, true)
		end)
	end

	local function bindCamGrab(cam)
		if camGrabConn and camGrabConn.Connected then camGrabConn:Disconnect() end
		camGrabConn = nil
		if not cam then return end
		if st.customGrabTrail then scanNode(cam, true) end
		camGrabConn = cam.DescendantAdded:Connect(function(d)
			inspectDescendant(d, true)
		end)
	end

	bind(workspace.ChildAdded, function(obj) inspectDescendant(obj, true) end)
	bind(workspace.DescendantAdded, function(obj)
		if not alive or not st.customGrabTrail then return end
		if obj:IsA("Beam") or obj:IsA("Trail") or obj:IsA("ParticleEmitter") or obj:IsA("SelectionBox")
			or obj:IsA("Highlight") or obj:IsA("LineHandleAdornment") or obj:IsA("CylinderHandleAdornment")
			or obj:IsA("SphereHandleAdornment") or obj:IsA("BasePart") or obj:IsA("Color3Value") or isGrabContainer(obj) then
			inspectDescendant(obj, true)
		end
	end)
	bindCamGrab(workspace.CurrentCamera)
	camPropConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		if alive then bindCamGrab(workspace.CurrentCamera) end
	end)
	if LP.Character then bindCharGrab(LP.Character) end

	setCustomGrabTrail = function(on)
		st.customGrabTrail = on
		if on then
			lastDeepGrabScan = 0
			scanAllGrabTrails(true, true)
		else
			restoreGrabColors()
		end
	end

	updateGrabTrail = function(forceRefresh)
		if not st.customGrabTrail then return end
		local col = st.grabTrailColor
		for obj in pairs(grabTrailObjs) do
			if obj and obj.Parent then applyGrabColor(obj, col, forceRefresh)
			else grabTrailObjs[obj] = nil end
		end
	end

	onGrabTrailColorChanged = function(col)
		cachedGrabCol = col
		cachedGrabSeq = ColorSequence.new(col)
		if not st.customGrabTrail then return end
		scanAllGrabTrails(true, false)
		updateGrabTrail(true)
	end

	stopGrabTrail = function()
		if charGrabConn and charGrabConn.Connected then charGrabConn:Disconnect() end
		if camGrabConn and camGrabConn.Connected then camGrabConn:Disconnect() end
		if camPropConn and camPropConn.Connected then camPropConn:Disconnect() end
		charGrabConn, camGrabConn, camPropConn = nil, nil, nil
		restoreGrabColors()
	end
end

-- Custom Pallet Engine (Video 6917 style: smooth glowing gradient on pallets, NO outer outline/border stroke)
local setCustomPallet, updateCustomPallet, onPalletColorChanged, stopCustomPallet
do
	local palletObjs = setmetatable({}, { __mode = "k" })
	local origPalletProps = setmetatable({}, { __mode = "k" })
	local watchedPallets = setmetatable({}, { __mode = "k" })
	local palletEffects = setmetatable({}, { __mode = "k" })
	local palletHighlights = setmetatable({}, { __mode = "k" })
	local palletHighlightInstances = setmetatable({}, { __mode = "k" })
	local palletLights = setmetatable({}, { __mode = "k" })
	local palletGradients = setmetatable({}, { __mode = "k" })
	local palletGuiApplied = setmetatable({}, { __mode = "k" })
	local lastPalletScan = 0
	local lastPalletGuard = 0

	local function computePalletPalette(col)
		local h, s, v = col:ToHSV()
		local deep = Color3.fromHSV(h, math.clamp(s * 1.1, 0, 1), math.clamp(v * 0.52, 0.06, 1))
		local bright = (s < 0.08 and v > 0.85) and WHITE or col:Lerp(WHITE, 0.65)
		return deep, col, bright
	end

	local function buildPalletGradSeq(deep, main, bright)
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, deep),
			ColorSequenceKeypoint.new(0.28, main),
			ColorSequenceKeypoint.new(0.52, bright),
			ColorSequenceKeypoint.new(0.76, main),
			ColorSequenceKeypoint.new(1, deep)
		})
	end

	local function countLiveInstances(tbl)
		local c = 0
		for k in pairs(tbl) do
			if k and k.Parent then c += 1 else tbl[k] = nil end
		end
		return c
	end

	local function isPalletVisual(o, fromContainer)
		if not o or isProHub(o) or isInPlayerChar(o) then return false end
		if o:IsA("BasePart") then
			if o.Transparency >= 1 and not origPalletProps[o] then return false end
			if o.Transparency >= 0.99 and o.Name:lower():find("sound", 1, true) then return false end
			return fromContainer or isPalletName(o.Name) or hasPalletAncestor(o.Parent)
		elseif o:IsA("Decal") or o:IsA("Texture") or o:IsA("SurfaceAppearance") or o:IsA("SpecialMesh") then
			local par = o.Parent
			if par and par:IsA("BasePart") and par.Transparency >= 1 and not origPalletProps[par] then return false end
			return fromContainer or hasPalletAncestor(o.Parent) or (par ~= nil and isPalletName(par.Name))
		end
		return false
	end

	local function ensurePalletBloom()
		if not st.customPallet then return end
		local pb = Lighting:FindFirstChild("ProHubPalletBloom")
		if not pb then
			make("BloomEffect", { Name = "ProHubPalletBloom", Intensity = 0.75, Size = 28, Threshold = 0.80, Enabled = true }, Lighting)
		else
			pb.Enabled = true
		end
	end

	local function ensurePalletHighlightAndLight(target, lightPart, main, bright)
		if target and target.Parent and not palletHighlights[target] then
			if countLiveInstances(palletHighlightInstances) < 24 then
				local ok, hl = pcall(function()
					return make("Highlight", {
						Name = "ProHub_PalletHighlight",
						Adornee = target,
						DepthMode = Enum.HighlightDepthMode.Occluded,
						FillColor = main,
						FillTransparency = 0.42,
						OutlineColor = bright,
						OutlineTransparency = 1,
						Enabled = true
					}, target)
				end)
				if ok and hl then
					palletHighlights[target] = hl
					palletHighlightInstances[hl] = true
					palletEffects[hl] = true
				end
			end
		end
		if lightPart and lightPart.Parent and not palletLights[target] then
			local ok, pl = pcall(function()
				return make("PointLight", {
					Name = "ProHub_PalletLight",
					Color = main,
					Brightness = 2.5,
					Range = 14,
					Shadows = false,
					Enabled = true
				}, lightPart)
			end)
			if ok and pl then
				palletLights[target] = pl
				palletEffects[pl] = true
			end
		end
	end

	local function applyPalletColor(obj, col, deep, bright)
		if not obj or not obj.Parent then return end
		if not deep or not bright then deep, col, bright = computePalletPalette(col) end
		pcall(function()
			if obj:IsA("BasePart") then
				if origPalletProps[obj] == nil then
					local rec = { kind = "part", col = obj.Color, mat = obj.Material, trans = obj.Transparency, refl = obj.Reflectance, shadow = obj.CastShadow }
					if obj:IsA("MeshPart") then rec.tex = obj.TextureID end
					origPalletProps[obj] = rec
				end
				obj.Color = col
				obj.Material = Enum.Material.Neon
				obj.Transparency = math.max(origPalletProps[obj].trans or 0, 0.12)
				obj.CastShadow = false
				if obj:IsA("MeshPart") and obj.TextureID ~= "" and not obj:FindFirstChildOfClass("SurfaceAppearance") then
					pcall(function() obj.TextureID = "" end)
				end
				if not palletGuiApplied[obj] then
					palletGuiApplied[obj] = true
					local sz = obj.Size
					local faces
					if sz.Y <= sz.X and sz.Y <= sz.Z then
						faces = { Enum.NormalId.Top, Enum.NormalId.Bottom }
					elseif sz.X <= sz.Y and sz.X <= sz.Z then
						faces = { Enum.NormalId.Right, Enum.NormalId.Left }
					else
						faces = { Enum.NormalId.Front, Enum.NormalId.Back }
					end
					local seq = buildPalletGradSeq(deep, col, bright)
					for _, fc in ipairs(faces) do
						local sg = make("SurfaceGui", {
							Name = "ProHub_PalletGrad",
							Face = fc,
							AlwaysOnTop = false,
							LightInfluence = 0,
							Brightness = 2.4,
							SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
							PixelsPerStud = 32,
							ClipsDescendants = true,
							Adornee = obj
						}, obj)
						local fr = make("Frame", {
							Size = UDim2.fromScale(1, 1),
							BackgroundColor3 = WHITE,
							BackgroundTransparency = 0.08,
							BorderSizePixel = 0
						}, sg)
						local ug = make("UIGradient", {
							Color = seq,
							Rotation = 26,
							Transparency = NumberSequence.new({
								NumberSequenceKeypoint.new(0, 0.55),
								NumberSequenceKeypoint.new(0.5, 0.08),
								NumberSequenceKeypoint.new(1, 0.55)
							})
						}, fr)
						palletGradients[ug] = true
						palletEffects[sg] = true
					end
				end
			elseif obj:IsA("SurfaceAppearance") then
				if origPalletProps[obj] == nil then origPalletProps[obj] = { kind = "sa", col = obj.Color } end
				obj.Color = col
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				if origPalletProps[obj] == nil then origPalletProps[obj] = { kind = "tex", col = obj.Color3 } end
				obj.Color3 = col
			elseif obj:IsA("SpecialMesh") then
				if origPalletProps[obj] == nil then origPalletProps[obj] = { kind = "sm", vc = obj.VertexColor } end
				obj.VertexColor = Vector3.new(col.R, col.G, col.B)
			end
		end)
	end

	local function trackPalletObj(obj, fromContainer)
		if not st.customPallet or not isPalletVisual(obj, fromContainer) then return end
		palletObjs[obj] = true
		local deep, main, bright = computePalletPalette(st.palletColor)
		applyPalletColor(obj, main, deep, bright)
		if obj:IsA("BasePart") and not fromContainer and not hasPalletAncestor(obj.Parent) then
			ensurePalletHighlightAndLight(obj, obj, main, bright)
		end
	end

	local function disconnectPalletWatchers()
		for _, cs in pairs(watchedPallets) do
			for _, c in ipairs(cs) do if c and c.Connected then c:Disconnect() end end
		end
		table.clear(watchedPallets)
	end

	local function restorePalletColors()
		disconnectPalletWatchers()
		for eff in pairs(palletEffects) do
			if eff and eff.Parent then pcall(function() eff:Destroy() end) end
		end
		table.clear(palletEffects)
		table.clear(palletHighlights)
		table.clear(palletHighlightInstances)
		table.clear(palletLights)
		table.clear(palletGradients)
		table.clear(palletGuiApplied)
		local pb = Lighting:FindFirstChild("ProHubPalletBloom")
		if pb then pb:Destroy() end
		for obj, rec in pairs(origPalletProps) do
			if obj and obj.Parent then
				pcall(function()
					if rec.kind == "part" then
						obj.Color = rec.col
						obj.Material = rec.mat
						obj.Transparency = rec.trans
						obj.Reflectance = rec.refl
						obj.CastShadow = rec.shadow
						if rec.tex ~= nil then pcall(function() obj.TextureID = rec.tex end) end
					elseif rec.kind == "sa" then
						obj.Color = rec.col
					elseif rec.kind == "tex" then
						obj.Color3 = rec.col
					elseif rec.kind == "sm" then
						obj.VertexColor = rec.vc
					end
				end)
			end
		end
		table.clear(origPalletProps)
		table.clear(palletObjs)
	end

	local function watchPalletContainer(container)
		if not container or not container.Parent or watchedPallets[container] then return end
		local list = {}
		watchedPallets[container] = list
		local deep, main, bright = computePalletPalette(st.palletColor)
		local bestLightPart, bestVol = -1, 0
		for _, d in ipairs(container:GetDescendants()) do
			trackPalletObj(d, true)
			if d:IsA("BasePart") and d.Transparency < 1 and not isProHub(d) then
				local vol = d.Size.X * d.Size.Y * d.Size.Z
				if not bestLightPart or vol > bestVol then
					bestLightPart = d
					bestVol = vol
				end
			end
		end
		ensurePalletHighlightAndLight(container, bestLightPart, main, bright)
		table.insert(list, container.DescendantAdded:Connect(function(d)
			if alive and st.customPallet then
				trackPalletObj(d, true)
				if not palletLights[container] and d:IsA("BasePart") and d.Transparency < 1 and not isProHub(d) then
					local dm, mn, br = computePalletPalette(st.palletColor)
					ensurePalletHighlightAndLight(container, d, mn, br)
				end
			end
		end))
		table.insert(list, container.AncestryChanged:Connect(function(_, parent)
			if parent == nil then
				for _, c in ipairs(list) do if c and c.Connected then c:Disconnect() end end
				watchedPallets[container] = nil
			end
		end))
	end

	local function scanAllPallets()
		if not st.customPallet then return end
		lastPalletScan = tick()
		ensurePalletBloom()
		for _, d in ipairs(workspace:GetDescendants()) do
			if isPalletContainer(d) then watchPalletContainer(d)
			elseif isPalletVisual(d, false) then trackPalletObj(d, false) end
		end
	end

	bind(workspace.DescendantAdded, function(obj)
		if not alive or not st.customPallet or not obj or isProHub(obj) then return end
		if isPalletContainer(obj) then watchPalletContainer(obj)
		elseif isPalletVisual(obj, false) then trackPalletObj(obj, false) end
	end)

	setCustomPallet = function(on)
		st.customPallet = on
		if on then scanAllPallets() else restorePalletColors() end
	end

	updateCustomPallet = function()
		if not alive or not st.customPallet then return end
		local t = tick()
		local sweepOffset = Vector2.new(math.sin(t * 1.1) * 0.35, math.cos(t * 0.75) * 0.1)
		local rot = 26 + math.sin(t * 0.6) * 12
		for ug in pairs(palletGradients) do
			if ug and ug.Parent then
				ug.Offset = sweepOffset
				ug.Rotation = rot
			else
				palletGradients[ug] = nil
			end
		end
		local pulse = 2.1 + math.sin(t * 2.3) * 0.45
		for _, pl in pairs(palletLights) do
			if pl and pl.Parent then
				if not pl.Enabled then pl.Enabled = true end
				pl.Brightness = pulse
			end
		end
		if (t - lastPalletGuard) >= 0.25 then
			lastPalletGuard = t
			ensurePalletBloom()
			local col = st.palletColor
			for obj in pairs(palletObjs) do
				if obj and obj.Parent then
					if obj:IsA("BasePart") then
						local orig = origPalletProps[obj]
						local wantTrans = math.max((orig and orig.trans) or 0, 0.12)
						if obj.Color ~= col then obj.Color = col end
						if obj.Material ~= Enum.Material.Neon then obj.Material = Enum.Material.Neon end
						if obj.CastShadow then obj.CastShadow = false end
						if math.abs(obj.Transparency - wantTrans) > 0.02 then obj.Transparency = wantTrans end
					end
				else
					palletObjs[obj] = nil
				end
			end
			for _, hl in pairs(palletHighlights) do
				if hl and hl.Parent then
					if not hl.Enabled then hl.Enabled = true end
					hl.OutlineTransparency = 1
				end
			end
		end
	end

	onPalletColorChanged = function(col)
		if not st.customPallet then return end
		if next(palletObjs) == nil and (tick() - lastPalletScan) >= 0.5 then scanAllPallets() end
		local deep, main, bright = computePalletPalette(col)
		local seq = buildPalletGradSeq(deep, main, bright)
		for obj in pairs(palletObjs) do
			if obj and obj.Parent then applyPalletColor(obj, main, deep, bright)
			else palletObjs[obj] = nil end
		end
		for ug in pairs(palletGradients) do
			if ug and ug.Parent then ug.Color = seq else palletGradients[ug] = nil end
		end
		for _, hl in pairs(palletHighlights) do
			if hl and hl.Parent then
				hl.FillColor = main
				hl.OutlineColor = bright
				hl.OutlineTransparency = 1
			end
		end
		for _, pl in pairs(palletLights) do
			if pl and pl.Parent then pl.Color = main end
		end
	end

	stopCustomPallet = restorePalletColors
end

-- FreezeGraphics Engine
local setFreezeGraphics, updateFreezeGraphics, stopFreezeGraphics
do
	local frozenQuality = nil
	local frozenLighting = nil

	setFreezeGraphics = function(on)
		st.freezeGraphics = on
		if on then
			pcall(function() frozenQuality = settings().Rendering.QualityLevel end)
			frozenLighting = {
				GlobalShadows = Lighting.GlobalShadows,
				ShadowSoftness = Lighting.ShadowSoftness,
				Brightness = Lighting.Brightness,
				FogStart = Lighting.FogStart,
				FogEnd = Lighting.FogEnd,
				FogColor = Lighting.FogColor,
				Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient
			}
		else
			frozenQuality = nil
			frozenLighting = nil
		end
	end

	updateFreezeGraphics = function()
		if not alive or not st.freezeGraphics then return end
		if frozenQuality ~= nil then
			pcall(function()
				local r = settings().Rendering
				if r.QualityLevel ~= frozenQuality then r.QualityLevel = frozenQuality end
			end)
		end
		if frozenLighting then
			if not st.fpsBoost and not st.fullbright then
				if Lighting.GlobalShadows ~= frozenLighting.GlobalShadows then Lighting.GlobalShadows = frozenLighting.GlobalShadows end
				if math.abs(Lighting.ShadowSoftness - frozenLighting.ShadowSoftness) > 0.01 then Lighting.ShadowSoftness = frozenLighting.ShadowSoftness end
			end
			if not st.fullbright and not st.winterMap and not st.worldTint and not st.shaders then
				if math.abs(Lighting.Brightness - frozenLighting.Brightness) > 0.01 then Lighting.Brightness = frozenLighting.Brightness end
				if Lighting.Ambient ~= frozenLighting.Ambient then Lighting.Ambient = frozenLighting.Ambient end
				if Lighting.OutdoorAmbient ~= frozenLighting.OutdoorAmbient then Lighting.OutdoorAmbient = frozenLighting.OutdoorAmbient end
			end
			if not st.noFog and not st.winterMap then
				if math.abs(Lighting.FogStart - frozenLighting.FogStart) > 0.5 then Lighting.FogStart = frozenLighting.FogStart end
				if math.abs(Lighting.FogEnd - frozenLighting.FogEnd) > 0.5 then Lighting.FogEnd = frozenLighting.FogEnd end
				if Lighting.FogColor ~= frozenLighting.FogColor then Lighting.FogColor = frozenLighting.FogColor end
			end
		end
	end

	stopFreezeGraphics = function()
		st.freezeGraphics = false
		frozenQuality = nil
		frozenLighting = nil
	end
end

-- Optimized Coin Changer Engine (cached targets, NO RenderStepped GetDescendants)
local setCoinChanger, applyCoinValue, stopCoinChanger
do
	local origCoinLabels = setmetatable({}, { __mode = "k" })
	local origCoinStats = setmetatable({}, { __mode = "k" })
	local cachedLabels = {}
	local cachedStats = {}
	local lastCacheBuild = 0
	local lastAppliedStr = nil
	local lastAppliedNum = nil

	local function getNumericCoin()
		local digits = tostring(st.coinValue or ""):gsub("%D", "")
		return tonumber(digits) or 999999
	end

	local function rebuildCoinCache()
		table.clear(cachedLabels)
		table.clear(cachedStats)
		local ls = LP:FindFirstChild("leaderstats")
		if ls then
			for _, v in ipairs(ls:GetChildren()) do
				if v:IsA("IntValue") or v:IsA("NumberValue") then
					local nl = v.Name:lower()
					if nl:find("coin", 1, true) or nl:find("money", 1, true) or nl:find("cash", 1, true) then
						table.insert(cachedStats, v)
					end
				end
			end
		end
		local pg = LP:FindFirstChild("PlayerGui")
		if pg then
			for _, o in ipairs(pg:GetDescendants()) do
				if o:IsA("TextLabel") and not isProHub(o) then
					local nl = o.Name:lower()
					local pn = o.Parent and o.Parent.Name:lower() or ""
					if (nl:find("coin", 1, true) or pn:find("coin", 1, true) or nl:find("currency", 1, true) or pn:find("currency", 1, true))
						and o.Text:match("^%s*[%d,%.]+%s*$") then
						table.insert(cachedLabels, o)
					end
				end
			end
		end
		lastCacheBuild = tick()
	end

	local function restoreCoins()
		for lbl, txt in pairs(origCoinLabels) do
			if lbl and lbl.Parent then pcall(function() lbl.Text = txt end) end
		end
		table.clear(origCoinLabels)
		for obj, val in pairs(origCoinStats) do
			if obj and obj.Parent then pcall(function() obj.Value = val end) end
		end
		table.clear(origCoinStats)
		lastAppliedStr = nil
		lastAppliedNum = nil
	end

	applyCoinValue = function(force)
		if not alive or not st.coinChanger then return end
		local displayStr = tostring(st.coinValue or "999999")
		if displayStr == "" then displayStr = "0" end
		local numVal = getNumericCoin()
		if not force and displayStr == lastAppliedStr and numVal == lastAppliedNum and (tick() - lastCacheBuild) < 3 then
			return
		end
		if force or #cachedLabels == 0 or (tick() - lastCacheBuild) >= 3 then
			rebuildCoinCache()
		end
		for _, v in ipairs(cachedStats) do
			if v and v.Parent then
				if origCoinStats[v] == nil then origCoinStats[v] = v.Value end
				if v.Value ~= numVal then pcall(function() v.Value = numVal end) end
			end
		end
		for _, o in ipairs(cachedLabels) do
			if o and o.Parent and o.Visible then
				if origCoinLabels[o] == nil then origCoinLabels[o] = o.Text end
				if o.Text ~= displayStr then o.Text = displayStr end
			end
		end
		lastAppliedStr = displayStr
		lastAppliedNum = numVal
	end

	task.spawn(function()
		while alive do
			if st.coinChanger then
				pcall(applyCoinValue, true)
			end
			task.wait(1.5)
		end
	end)

	setCoinChanger = function(on)
		st.coinChanger = on
		if on then
			rebuildCoinCache()
			applyCoinValue(true)
		else
			restoreCoins()
		end
	end

	stopCoinChanger = restoreCoins
end

-- Shaders Engine (Visuals tab: Shaders + Shaders Type)
local setShaders, updateShaders, stopShaders
do
	local origShaderLight = nil

	local presets = {
		Realistic = {
			sat = 0.08, con = 0.14, tint = Color3.fromRGB(252, 248, 242),
			bloomInt = 0.42, bloomSize = 24, bloomTh = 1.1,
			sunSpread = 0.04, bright = 2.15, amb = Color3.fromRGB(130, 136, 146), outAmb = Color3.fromRGB(165, 172, 184)
		},
		Vibrant = {
			sat = 0.35, con = 0.18, tint = Color3.fromRGB(255, 245, 252),
			bloomInt = 0.65, bloomSize = 26, bloomTh = 0.92,
			sunSpread = 0.08, bright = 2.35, amb = Color3.fromRGB(145, 138, 165), outAmb = Color3.fromRGB(185, 175, 205)
		},
		Cinematic = {
			sat = -0.06, con = 0.24, tint = Color3.fromRGB(255, 232, 205),
			bloomInt = 0.55, bloomSize = 30, bloomTh = 1.0,
			sunSpread = 0.12, bright = 1.95, amb = Color3.fromRGB(110, 118, 135), outAmb = Color3.fromRGB(155, 148, 140)
		},
		["Cold Frost"] = {
			sat = -0.15, con = 0.12, tint = Color3.fromRGB(215, 236, 255),
			bloomInt = 0.48, bloomSize = 22, bloomTh = 1.05,
			sunSpread = 0.05, bright = 2.05, amb = Color3.fromRGB(120, 148, 178), outAmb = Color3.fromRGB(155, 185, 215)
		}
	}

	local function destroyShaderEffects()
		for _, n in ipairs({ "ProHubShaderCC", "ProHubShaderBloom", "ProHubShaderSunRays", "ProHubShaderDOF" }) do
			local o = Lighting:FindFirstChild(n)
			if o then o:Destroy() end
		end
	end

	local function restoreShaderLighting()
		if origShaderLight then
			if not st.fullbright then
				Lighting.Brightness = origShaderLight.Brightness
				Lighting.Ambient = origShaderLight.Ambient
				Lighting.OutdoorAmbient = origShaderLight.OutdoorAmbient
			end
			origShaderLight = nil
		end
	end

	applyShadersInternal = function()
		if not alive or not st.shaders then return end
		local cfg = presets[st.shadersType] or presets.Realistic
		if not origShaderLight then
			origShaderLight = {
				Brightness = Lighting.Brightness,
				Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient
			}
		end
		local cc = Lighting:FindFirstChild("ProHubShaderCC") or make("ColorCorrectionEffect", { Name = "ProHubShaderCC" }, Lighting)
		cc.Saturation = cfg.sat
		cc.Contrast = cfg.con
		cc.TintColor = cfg.tint
		cc.Enabled = true

		local bl = Lighting:FindFirstChild("ProHubShaderBloom") or make("BloomEffect", { Name = "ProHubShaderBloom" }, Lighting)
		bl.Intensity = cfg.bloomInt
		bl.Size = cfg.bloomSize
		bl.Threshold = cfg.bloomTh
		bl.Enabled = true

		local sr = Lighting:FindFirstChild("ProHubShaderSunRays") or make("SunRaysEffect", { Name = "ProHubShaderSunRays" }, Lighting)
		sr.Intensity = 0.14
		sr.Spread = cfg.sunSpread
		sr.Enabled = true

		if not st.fullbright then
			Lighting.Brightness = cfg.bright
			Lighting.Ambient = cfg.amb
			Lighting.OutdoorAmbient = cfg.outAmb
		end
	end

	setShaders = function(on)
		st.shaders = on
		if on then
			applyShadersInternal()
		else
			destroyShaderEffects()
			restoreShaderLighting()
		end
	end

	updateShaders = function()
		if alive and st.shaders then
			applyShadersInternal()
		end
	end

	stopShaders = function()
		st.shaders = false
		destroyShaderEffects()
		restoreShaderLighting()
	end
end

-- Rain Engine (Visuals tab: Rain)
local setRain, updateRain, stopRain
do
	local rainEmitter = nil

	local function createRain()
		if rainEmitter and rainEmitter.Parent then return rainEmitter end
		local old = workspace:FindFirstChild("ProHub_RainEmitter")
		if old then old:Destroy() end
		local cam = workspace.CurrentCamera
		local cp = cam and cam.CFrame.Position or Vector3.new(0, 40, 0)
		rainEmitter = make("Part", {
			Name = "ProHub_RainEmitter",
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Transparency = 1,
			Size = Vector3.new(170, 1, 170),
			CFrame = CFrame.new(cp.X, cp.Y + 40, cp.Z)
		}, workspace)
		make("ParticleEmitter", {
			Name = "ProHub_RainDrops",
			Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Color = ColorSequence.new(Color3.fromRGB(185, 218, 245)),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.14),
				NumberSequenceKeypoint.new(1, 0.08)
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.35),
				NumberSequenceKeypoint.new(0.85, 0.45),
				NumberSequenceKeypoint.new(1, 1)
			}),
			EmissionDirection = Enum.NormalId.Bottom,
			Speed = NumberRange.new(55, 75),
			SpreadAngle = Vector2.new(5, 5),
			Acceleration = Vector3.new(0, -18, 0),
			Lifetime = NumberRange.new(1.1, 1.8),
			Rate = 420,
			LightEmission = 0.15,
			LightInfluence = 0.4
		}, rainEmitter)
		return rainEmitter
	end

	local function destroyRain()
		if rainEmitter and rainEmitter.Parent then rainEmitter:Destroy() end
		rainEmitter = nil
		local left = workspace:FindFirstChild("ProHub_RainEmitter")
		if left then left:Destroy() end
	end

	setRain = function(on)
		st.rain = on
		if on then createRain() else destroyRain() end
	end

	updateRain = function()
		if not alive or not st.rain then return end
		if not rainEmitter or not rainEmitter.Parent then createRain() end
		local cam = workspace.CurrentCamera
		if rainEmitter and cam then
			local cp = cam.CFrame.Position
			rainEmitter.CFrame = CFrame.new(cp.X, cp.Y + 40, cp.Z)
		end
	end

	stopRain = function()
		st.rain = false
		destroyRain()
	end
end

-- Winter Wallpaper Engine (Fixed rounded corners & no harsh white square bottom corners)
local setWinterWallpaper, updateWinterWallpaper, stopWinterWallpaper
do
	local wpFrame = nil
	local wpWinRoot = nil
	local wpBackdrops = setmetatable({}, { __mode = "k" })
	local wpSnow = {}
	local wpBulbs = {}
	local wpStars = {}
	local lastWpRetry = 0

	local function isLayoutHost(obj)
		return obj:FindFirstChildOfClass("UIListLayout") ~= nil or obj:FindFirstChildOfClass("UIGridLayout") ~= nil
	end

	local function findWindowRoot()
		if type(Window) == "table" and type(Window.UIElements) == "table" then
			local m = Window.UIElements.Main
			if typeof(m) == "Instance" and m:IsA("GuiObject") and not isLayoutHost(m) then
				return m
			elseif type(m) == "table" and typeof(m.Main) == "Instance" and m.Main:IsA("GuiObject") and not isLayoutHost(m.Main) then
				return m.Main
			end
		end
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local roots = { CoreGui, LP:FindFirstChild("PlayerGui") }
		if type(gethui) == "function" then
			local ok, h = pcall(gethui)
			if ok and typeof(h) == "Instance" then table.insert(roots, 1, h) end
		end
		for _, r in ipairs(roots) do
			if r then
				for _, o in ipairs(r:GetDescendants()) do
					if o:IsA("TextLabel") and (o.Text == "Fling Things And People" or o.Text == "99 Nights In The Forest") and not isProHub(o) then
						local cur = o.Parent
						local best = nil
						while cur and not cur:IsA("ScreenGui") and cur ~= game do
							if cur:IsA("GuiObject") and not isLayoutHost(cur) then
								local sz = cur.AbsoluteSize
								if sz.X >= 360 and sz.Y >= 240 and sz.X <= vp.X * 0.95 and sz.Y <= vp.Y * 0.95 then
									best = cur
								end
							end
							cur = cur.Parent
						end
						if best then return best end
					end
				end
			end
		end
		return nil
	end

	local function resolveCornerRadius(winRoot)
		local uc = winRoot and winRoot:FindFirstChildOfClass("UICorner")
		if uc and uc.CornerRadius.Offset > 0 then
			return UDim.new(0, uc.CornerRadius.Offset)
		end
		if uc and uc.CornerRadius.Scale > 0 then
			return uc.CornerRadius
		end
		return UDim.new(0, 12)
	end

	local function buildPineTree(parent, anchorX, scale, zBase, hasTopStar)
		local treeH = math.floor(104 * scale)
		local treeW = math.floor(84 * scale)
		local tf = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(anchorX, 0, 1, -math.floor(14 * scale)),
			Size = UDim2.fromOffset(treeW, treeH),
			BackgroundTransparency = 1,
			Active = false,
			Selectable = false,
			ZIndex = zBase
		}, parent)
		make("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.fromOffset(math.max(6, math.floor(11 * scale)), math.floor(16 * scale)),
			BackgroundColor3 = Color3.fromRGB(58, 36, 24),
			BorderSizePixel = 0,
			Active = false,
			ZIndex = zBase
		}, tf)
		local tiers = {
			{ w = 0.94, h = 0.21, y = 0.85, c = Color3.fromRGB(16, 58, 56) },
			{ w = 0.76, h = 0.20, y = 0.67, c = Color3.fromRGB(20, 72, 66) },
			{ w = 0.58, h = 0.19, y = 0.50, c = Color3.fromRGB(24, 86, 76) },
			{ w = 0.40, h = 0.18, y = 0.34, c = Color3.fromRGB(30, 98, 86) },
			{ w = 0.24, h = 0.16, y = 0.20, c = Color3.fromRGB(36, 112, 96) }
		}
		for i, tr in ipairs(tiers) do
			local tier = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, tr.y, 0),
				Size = UDim2.new(tr.w, 0, tr.h, 0),
				BackgroundColor3 = tr.c,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = zBase + 1
			}, tf)
			make("UICorner", { CornerRadius = UDim.new(0, math.max(4, math.floor(8 * scale))) }, tier)
			local snow = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 0),
				Size = UDim2.new(0.82, 0, 0, math.max(2, math.floor(3 * scale))),
				BackgroundColor3 = Color3.fromRGB(185, 215, 242),
				BackgroundTransparency = 0.35,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = zBase + 2
			}, tier)
			make("UICorner", { CornerRadius = UDim.new(1, 0) }, snow)
			if i <= 4 then
				local oColors = { Color3.fromRGB(255, 95, 105), Color3.fromRGB(255, 216, 105), Color3.fromRGB(115, 225, 255) }
				for k = 1, 2 do
					local ox = (k == 1) and (0.24 + (i % 2) * 0.08) or (0.76 - (i % 2) * 0.08)
					local oc = oColors[((i + k) % #oColors) + 1]
					local orb = make("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(ox, 0, 0.62, 0),
						Size = UDim2.fromOffset(math.max(3, math.floor(5 * scale)), math.max(3, math.floor(5 * scale))),
						BackgroundColor3 = oc,
						BackgroundTransparency = 0.1,
						BorderSizePixel = 0,
						Active = false,
						ZIndex = zBase + 3
					}, tier)
					make("UICorner", { CornerRadius = UDim.new(1, 0) }, orb)
					table.insert(wpBulbs, { f = orb, phase = (i * 1.3 + k * 2.1) })
				end
			end
		end
		if hasTopStar then
			local star = make("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.03, 0),
				Size = UDim2.fromOffset(math.floor(18 * scale), math.floor(18 * scale)),
				BackgroundTransparency = 1,
				Text = "★",
				TextColor3 = Color3.fromRGB(255, 224, 115),
				Font = Enum.Font.GothamBold,
				TextSize = math.max(12, math.floor(17 * scale)),
				Active = false,
				ZIndex = zBase + 3
			}, tf)
			table.insert(wpBulbs, { lbl = star, phase = 0.5 })
		end
	end

	local function destroyWallpaper()
		if wpFrame and wpFrame.Parent then wpFrame:Destroy() end
		wpFrame = nil
		table.clear(wpSnow)
		table.clear(wpBulbs)
		table.clear(wpStars)
		for obj, origTr in pairs(wpBackdrops) do
			if obj and obj.Parent then
				pcall(function() obj.BackgroundTransparency = origTr end)
			end
		end
		table.clear(wpBackdrops)
		wpWinRoot = nil
	end

	local function buildWallpaper()
		if wpFrame and wpFrame.Parent then return true end
		local winRoot = findWindowRoot()
		if not winRoot then return false end
		wpWinRoot = winRoot

		local sg = winRoot:FindFirstAncestorOfClass("ScreenGui")
		local baseZ = 0
		if sg and sg.ZIndexBehavior == Enum.ZIndexBehavior.Global then
			local minZ = winRoot.ZIndex
			for _, d in ipairs(winRoot:GetDescendants()) do
				if d:IsA("GuiObject") and d.ZIndex < minZ then minZ = d.ZIndex end
			end
			baseZ = math.max(-50, minZ - 10)
		end

		local rsz = winRoot.AbsoluteSize
		for _, ch in ipairs(winRoot:GetChildren()) do
			if ch:IsA("GuiObject") and ch.Name ~= "ProHub_WinterWallpaper"
				and ch:FindFirstChildOfClass("TextLabel") == nil and ch:FindFirstChildOfClass("TextButton") == nil then
				local csz = ch.AbsoluteSize
				if (ch.Name == "Background" or (rsz.X > 0 and csz.X >= rsz.X - 10 and csz.Y >= rsz.Y - 10)) and ch.BackgroundTransparency < 0.45 then
					if wpBackdrops[ch] == nil then wpBackdrops[ch] = ch.BackgroundTransparency end
					ch.BackgroundTransparency = 0.58
				end
			end
		end

		local rad = resolveCornerRadius(winRoot)

		wpFrame = make("Frame", {
			Name = "ProHub_WinterWallpaper",
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0, 0),
			BackgroundColor3 = Color3.fromRGB(10, 24, 52),
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Active = false,
			Selectable = false,
			ZIndex = baseZ
		}, winRoot)
		make("UICorner", { CornerRadius = rad }, wpFrame)
		make("UIGradient", {
			Rotation = 125,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(11, 26, 58)),
				ColorSequenceKeypoint.new(0.45, Color3.fromRGB(22, 52, 96)),
				ColorSequenceKeypoint.new(0.8, Color3.fromRGB(18, 46, 84)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 20, 42))
			})
		}, wpFrame)

		local aurora = make("Frame", {
			Position = UDim2.new(0.02, 0, 0.08, 0),
			Size = UDim2.new(0.96, 0, 0.34, 0),
			BackgroundColor3 = Color3.fromRGB(90, 220, 210),
			BackgroundTransparency = 0.84,
			Rotation = -5,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = baseZ + 1
		}, wpFrame)
		make("UICorner", { CornerRadius = UDim.new(0, 12) }, aurora)
		make("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(65, 170, 255)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(105, 240, 195)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 120, 255))
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.45, 0.2),
				NumberSequenceKeypoint.new(0.7, 0.35),
				NumberSequenceKeypoint.new(1, 1)
			})
		}, aurora)

		local moonHalo = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.86, 0, 0.22, 0),
			Size = UDim2.fromOffset(110, 110),
			BackgroundColor3 = Color3.fromRGB(205, 232, 255),
			BackgroundTransparency = 0.88,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = baseZ + 1
		}, wpFrame)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, moonHalo)

		local moon = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.86, 0, 0.22, 0),
			Size = UDim2.fromOffset(48, 48),
			BackgroundColor3 = Color3.fromRGB(238, 247, 255),
			BackgroundTransparency = 0.14,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = baseZ + 2
		}, wpFrame)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, moon)

		local starCoords = {
			{ 0.10, 0.16 }, { 0.19, 0.28 }, { 0.27, 0.14 }, { 0.36, 0.22 }, { 0.44, 0.12 },
			{ 0.52, 0.26 }, { 0.61, 0.15 }, { 0.68, 0.24 }, { 0.74, 0.11 }, { 0.92, 0.36 },
			{ 0.15, 0.40 }, { 0.58, 0.38 }, { 0.78, 0.42 }, { 0.31, 0.36 }
		}
		for i, sc in ipairs(starCoords) do
			local big = (i % 4 == 1)
			local sl = make("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(sc[1], 0, sc[2], 0),
				Size = UDim2.fromOffset(big and 14 or 8, big and 14 or 8),
				BackgroundTransparency = 1,
				Text = big and "✦" or "•",
				TextColor3 = Color3.fromRGB(232, 244, 255),
				TextTransparency = 0.25,
				Font = Enum.Font.GothamBold,
				TextSize = big and 12 or 10,
				Active = false,
				ZIndex = baseZ + 2
			}, wpFrame)
			table.insert(wpStars, { lbl = sl, phase = i * 1.1 })
		end

		local bulbColors = {
			Color3.fromRGB(255, 95, 105),
			Color3.fromRGB(255, 216, 102),
			Color3.fromRGB(108, 224, 255),
			Color3.fromRGB(98, 240, 162)
		}
		local bulbCount = 11
		for i = 1, bulbCount do
			local frac = (i - 0.5) / bulbCount
			local sag = math.sin(frac * math.pi * 2) * 0.035 + 0.05
			local yPos = math.abs(sag) + 0.025
			local bc = bulbColors[((i - 1) % #bulbColors) + 1]
			local glow = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(frac, 0, yPos, 0),
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = bc,
				BackgroundTransparency = 0.72,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = baseZ + 2
			}, wpFrame)
			make("UICorner", { CornerRadius = UDim.new(1, 0) }, glow)
			local bulb = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(frac, 0, yPos, 0),
				Size = UDim2.fromOffset(7, 7),
				BackgroundColor3 = bc,
				BackgroundTransparency = 0.05,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = baseZ + 3
			}, wpFrame)
			make("UICorner", { CornerRadius = UDim.new(1, 0) }, bulb)
			table.insert(wpBulbs, { f = bulb, glow = glow, phase = i * 0.85 })
		end

		-- Soft winter snowbanks tucked cleanly inside bottom corners (no white square edges)
		local hills = {
			{ x = 0.22, y = 1.0, w = 0.68, h = 0.22, c = Color3.fromRGB(130, 165, 205), tr = 0.58 },
			{ x = 0.80, y = 1.0, w = 0.66, h = 0.20, c = Color3.fromRGB(145, 180, 218), tr = 0.54 },
			{ x = 0.50, y = 1.0, w = 0.88, h = 0.17, c = Color3.fromRGB(165, 198, 232), tr = 0.48 }
		}
		for _, hl in ipairs(hills) do
			local hf = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(hl.x, 0, hl.y, 0),
				Size = UDim2.new(hl.w, 0, hl.h, 0),
				BackgroundColor3 = hl.c,
				BackgroundTransparency = hl.tr,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = baseZ + 2
			}, wpFrame)
			make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, hf)
		end

		buildPineTree(wpFrame, 0.14, 0.86, baseZ + 2, true)
		buildPineTree(wpFrame, 0.88, 0.94, baseZ + 2, true)
		buildPineTree(wpFrame, 0.74, 0.64, baseZ + 2, false)

		local glyphs = { "❄", "❄", "•", "✦", "•" }
		for i = 1, 20 do
			local g = glyphs[((i - 1) % #glyphs) + 1]
			local x0 = math.random() * 0.92 + 0.04
			local y0 = math.random() * 0.92
			local sz = (g == "❄") and math.random(10, 15) or math.random(7, 10)
			local sf = make("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(x0, 0, y0, 0),
				Size = UDim2.fromOffset(sz + 4, sz + 4),
				BackgroundTransparency = 1,
				Text = g,
				TextColor3 = Color3.fromRGB(232, 244, 255),
				TextTransparency = 0.20 + math.random() * 0.36,
				Font = Enum.Font.GothamBold,
				TextSize = sz,
				Active = false,
				ZIndex = baseZ + 3
			}, wpFrame)
			table.insert(wpSnow, {
				lbl = sf,
				baseX = x0,
				y = y0,
				speed = 0.06 + math.random() * 0.10,
				swayAmp = 0.012 + math.random() * 0.018,
				swayFreq = 0.8 + math.random() * 1.2,
				phase = math.random() * 6.28
			})
		end

		local scrim = make("Frame", {
			Name = "ProHub_WinterScrim",
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0, 0),
			BackgroundColor3 = Color3.fromRGB(5, 10, 20),
			BackgroundTransparency = 0.44,
			BorderSizePixel = 0,
			Active = false,
			Selectable = false,
			ZIndex = baseZ + 4
		}, wpFrame)
		make("UICorner", { CornerRadius = rad }, scrim)

		return true
	end

	setWinterWallpaper = function(on)
		st.winterWallpaper = on
		if on then buildWallpaper() else destroyWallpaper() end
	end

	updateWinterWallpaper = function(dt)
		if not alive or not st.winterWallpaper then return end
		local t = tick()
		if not wpFrame or not wpFrame.Parent then
			if (t - lastWpRetry) >= 0.5 then
				lastWpRetry = t
				buildWallpaper()
			end
			return
		end
		if wpWinRoot and not wpWinRoot.Visible then return end
		local step = math.clamp(dt or 0.016, 0.005, 0.05)

		for i = 1, #wpSnow do
			local s = wpSnow[i]
			s.y += s.speed * step
			if s.y > 0.96 then
				s.y = -0.05
				s.baseX = math.random() * 0.92 + 0.04
			end
			local x = math.clamp(s.baseX + math.sin(t * s.swayFreq + s.phase) * s.swayAmp, 0.04, 0.96)
			s.lbl.Position = UDim2.new(x, 0, s.y, 0)
		end

		for i = 1, #wpBulbs do
			local b = wpBulbs[i]
			local wave = 0.5 + 0.5 * math.sin(t * 2.8 + b.phase)
			if b.f and b.f.Parent then b.f.BackgroundTransparency = 0.05 + (1 - wave) * 0.45 end
			if b.glow and b.glow.Parent then b.glow.BackgroundTransparency = 0.60 + (1 - wave) * 0.32 end
			if b.lbl and b.lbl.Parent then b.lbl.TextTransparency = 0.05 + (1 - wave) * 0.35 end
		end

		for i = 1, #wpStars do
			local sr = wpStars[i]
			sr.lbl.TextTransparency = 0.18 + (0.5 + 0.5 * math.sin(t * 2.1 + sr.phase)) * 0.62
		end
	end

	stopWinterWallpaper = destroyWallpaper
end

-- Winter Map Engine
local setWinterMap, updateWinterMap, stopWinterMap
do
	local origWinterParts = setmetatable({}, { __mode = "k" })
	local origTerrainCols = {}
	local origWaterColor = nil
	local origWinterLight = nil
	local origWinterAtms = setmetatable({}, { __mode = "k" })
	local snowEmitter = nil
	local winterScanTok = 0

	local snowMats = {
		[Enum.Material.Grass] = Color3.fromRGB(238, 245, 255),
		[Enum.Material.LeafyGrass] = Color3.fromRGB(228, 239, 252),
		[Enum.Material.Ground] = Color3.fromRGB(222, 233, 248),
		[Enum.Material.Mud] = Color3.fromRGB(210, 224, 242),
		[Enum.Material.Sand] = Color3.fromRGB(235, 243, 253),
		[Enum.Material.Sandstone] = Color3.fromRGB(220, 232, 248),
		[Enum.Material.Rock] = Color3.fromRGB(190, 206, 226),
		[Enum.Material.Slate] = Color3.fromRGB(196, 212, 232),
		[Enum.Material.Concrete] = Color3.fromRGB(214, 226, 242),
		[Enum.Material.Asphalt] = Color3.fromRGB(190, 205, 222),
		[Enum.Material.Cobblestone] = Color3.fromRGB(205, 220, 238),
		[Enum.Material.Brick] = Color3.fromRGB(205, 218, 236)
	}

	local function createSnowEmitter()
		if snowEmitter and snowEmitter.Parent then return snowEmitter end
		local old = workspace:FindFirstChild("ProHub_WinterSnowEmitter")
		if old then old:Destroy() end
		local cam = workspace.CurrentCamera
		local cp = cam and cam.CFrame.Position or Vector3.new(0, 40, 0)
		snowEmitter = make("Part", {
			Name = "ProHub_WinterSnowEmitter",
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			CastShadow = false,
			Transparency = 1,
			Size = Vector3.new(190, 1, 190),
			CFrame = CFrame.new(cp.X, cp.Y + 42, cp.Z)
		}, workspace)
		make("ParticleEmitter", {
			Name = "ProHub_MainSnow",
			Texture = "rbxasset://textures/particles/smoke_main.dds",
			Color = ColorSequence.new(Color3.fromRGB(246, 251, 255)),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.42),
				NumberSequenceKeypoint.new(0.8, 0.36),
				NumberSequenceKeypoint.new(1, 0)
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.88),
				NumberSequenceKeypoint.new(0.12, 0.12),
				NumberSequenceKeypoint.new(0.82, 0.18),
				NumberSequenceKeypoint.new(1, 1)
			}),
			EmissionDirection = Enum.NormalId.Bottom,
			Speed = NumberRange.new(12, 22),
			SpreadAngle = Vector2.new(22, 22),
			Acceleration = Vector3.new(1.5, -1.2, 0.8),
			Lifetime = NumberRange.new(5.5, 9),
			Rate = 240,
			RotSpeed = NumberRange.new(-60, 60),
			Rotation = NumberRange.new(0, 360),
			LightEmission = 0.25,
			LightInfluence = 0.35
		}, snowEmitter)
		make("ParticleEmitter", {
			Name = "ProHub_SparkleSnow",
			Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Color = ColorSequence.new(WHITE),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.28),
				NumberSequenceKeypoint.new(1, 0.12)
			}),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.7),
				NumberSequenceKeypoint.new(0.15, 0.08),
				NumberSequenceKeypoint.new(0.85, 0.2),
				NumberSequenceKeypoint.new(1, 1)
			}),
			EmissionDirection = Enum.NormalId.Bottom,
			Speed = NumberRange.new(18, 28),
			SpreadAngle = Vector2.new(18, 18),
			Acceleration = Vector3.new(2.0, -2.0, 1.0),
			Lifetime = NumberRange.new(4, 7),
			Rate = 180,
			LightEmission = 0.45,
			LightInfluence = 0.2
		}, snowEmitter)
		return snowEmitter
	end

	local function destroySnowEmitter()
		if snowEmitter and snowEmitter.Parent then snowEmitter:Destroy() end
		snowEmitter = nil
		local leftover = workspace:FindFirstChild("ProHub_WinterSnowEmitter")
		if leftover then leftover:Destroy() end
	end

	local function applyWinterToPart(pt)
		if not alive or not st.winterMap or not pt or not pt:IsA("BasePart") or isProHub(pt) then return end
		if pt.Transparency >= 0.95 then return end
		if isInPlayerChar(pt) or isPalletProtected(pt) then return end
		if pt:FindFirstAncestorWhichIsA("Tool") or pt:FindFirstAncestorWhichIsA("Accessory") then return end
		if activeGrabPart and (pt == activeGrabPart or pt:IsDescendantOf(activeGrabPart)) then return end
		if not pt.Anchored and pt.Size.Magnitude < 16 then return end

		local nl = pt.Name:lower()
		local mat = pt.Material
		local col = pt.Color
		local newMat, newCol, newRefl = nil, nil, nil

		if mat == Enum.Material.Water or nl == "water" or nl:find("ocean", 1, true) or nl:find("sea", 1, true) or nl:find("lake", 1, true) or nl:find("river", 1, true) or nl:find("pool", 1, true) then
			newMat, newCol, newRefl = Enum.Material.Ice, Color3.fromRGB(165, 212, 240), 0.18
		elseif mat == Enum.Material.Grass or mat == Enum.Material.LeafyGrass or mat == Enum.Material.Ground or mat == Enum.Material.Mud or mat == Enum.Material.Sand or mat == Enum.Material.Sandstone
			or (col.G > col.R + 0.05 and col.G > col.B + 0.05)
			or nl:find("grass", 1, true) or nl:find("ground", 1, true) or nl:find("field", 1, true) or nl:find("lawn", 1, true)
			or nl:find("leaf", 1, true) or nl:find("leaves", 1, true) or nl:find("foliage", 1, true) or nl:find("bush", 1, true)
			or nl:find("canopy", 1, true) or nl:find("hedge", 1, true) or nl:find("sand", 1, true) or nl:find("beach", 1, true)
			or nl:find("dirt", 1, true) or nl:find("soil", 1, true) or nl:find("hill", 1, true) or nl:find("baseplate", 1, true) or nl:find("roof", 1, true) then
			newMat, newCol = Enum.Material.Snow, Color3.fromRGB(238, 245, 255)
		elseif mat == Enum.Material.Rock or mat == Enum.Material.Slate or mat == Enum.Material.Concrete or mat == Enum.Material.Cobblestone
			or mat == Enum.Material.Granite or mat == Enum.Material.Basalt or mat == Enum.Material.Limestone or mat == Enum.Material.Asphalt or mat == Enum.Material.Brick
			or nl:find("rock", 1, true) or nl:find("cliff", 1, true) or nl:find("mountain", 1, true) or nl:find("stone", 1, true) or nl:find("ledge", 1, true) or nl:find("cave", 1, true) then
			newMat, newCol = Enum.Material.Snow, Color3.fromRGB(205, 222, 242)
		elseif (nl:find("trunk", 1, true) or nl:find("bark", 1, true) or nl:find("tree", 1, true)) and col.R > col.B then
			newCol = col:Lerp(Color3.fromRGB(190, 212, 235), 0.38)
		end

		if newCol or newMat then
			if origWinterParts[pt] == nil then
				origWinterParts[pt] = { col = pt.Color, mat = pt.Material, refl = pt.Reflectance }
			end
			pcall(function()
				if newMat then pt.Material = newMat end
				if newCol then pt.Color = newCol end
				if newRefl ~= nil then pt.Reflectance = newRefl end
			end)
		end
	end

	local function applyWinterTerrain()
		local tr = workspace:FindFirstChildOfClass("Terrain")
		if not tr then return end
		if origWaterColor == nil then pcall(function() origWaterColor = tr.WaterColor end) end
		pcall(function() tr.WaterColor = Color3.fromRGB(145, 200, 235) end)
		for mat, wCol in pairs(snowMats) do
			if origTerrainCols[mat] == nil then
				local ok, oc = pcall(function() return tr:GetMaterialColor(mat) end)
				if ok then origTerrainCols[mat] = oc end
			end
			pcall(function() tr:SetMaterialColor(mat, wCol) end)
		end
	end

	local function restoreWinterTerrain()
		local tr = workspace:FindFirstChildOfClass("Terrain")
		if not tr then return end
		if origWaterColor ~= nil then
			pcall(function() tr.WaterColor = origWaterColor end)
			origWaterColor = nil
		end
		for mat, oc in pairs(origTerrainCols) do
			pcall(function() tr:SetMaterialColor(mat, oc) end)
		end
		table.clear(origTerrainCols)
	end

	local function applyWinterAtmosphere()
		if not origWinterLight then
			origWinterLight = {
				FogColor = Lighting.FogColor,
				FogStart = Lighting.FogStart,
				FogEnd = Lighting.FogEnd,
				Ambient = Lighting.Ambient,
				OutdoorAmbient = Lighting.OutdoorAmbient
			}
		end
		local hasAtm = false
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("Atmosphere") and not v.Name:find("ProHub", 1, true) then
				hasAtm = true
				if origWinterAtms[v] == nil then
					origWinterAtms[v] = { Color = v.Color, Decay = v.Decay, Density = v.Density, Haze = v.Haze }
				end
				v.Color = Color3.fromRGB(215, 232, 250)
				v.Decay = Color3.fromRGB(165, 190, 225)
				v.Density = st.noFog and 0 or 0.28
				v.Haze = 1.2
			end
		end
		if not hasAtm and not Lighting:FindFirstChild("ProHubWinterAtmosphere") then
			make("Atmosphere", {
				Name = "ProHubWinterAtmosphere",
				Color = Color3.fromRGB(215, 232, 250),
				Decay = Color3.fromRGB(165, 190, 225),
				Density = st.noFog and 0 or 0.28,
				Haze = 1.2
			}, Lighting)
		end
		if not st.noFog then
			Lighting.FogColor = Color3.fromRGB(215, 230, 248)
			Lighting.FogStart = 60
			Lighting.FogEnd = 420
		end
		if not st.fullbright and not st.worldTint and not st.shaders then
			Lighting.Ambient = Color3.fromRGB(145, 162, 185)
			Lighting.OutdoorAmbient = Color3.fromRGB(175, 195, 220)
		end
		if not st.worldTint and not st.shaders and not Lighting:FindFirstChild("ProHubWinterCC") then
			make("ColorCorrectionEffect", {
				Name = "ProHubWinterCC",
				TintColor = Color3.fromRGB(228, 240, 255),
				Contrast = 0.04,
				Saturation = -0.14,
				Enabled = true
			}, Lighting)
		end
	end

	local function restoreWinterAtmosphere()
		local wa = Lighting:FindFirstChild("ProHubWinterAtmosphere")
		if wa then wa:Destroy() end
		local wc = Lighting:FindFirstChild("ProHubWinterCC")
		if wc then wc:Destroy() end
		for atm, rec in pairs(origWinterAtms) do
			if atm and atm.Parent then
				pcall(function()
					atm.Color = rec.Color
					atm.Decay = rec.Decay
					atm.Density = st.noFog and 0 or rec.Density
					atm.Haze = rec.Haze
				end)
			end
		end
		table.clear(origWinterAtms)
		if origWinterLight then
			if not st.noFog then
				Lighting.FogColor = origWinterLight.FogColor
				Lighting.FogStart = origWinterLight.FogStart
				Lighting.FogEnd = origWinterLight.FogEnd
			end
			if not st.fullbright then
				Lighting.Ambient = origWinterLight.Ambient
				Lighting.OutdoorAmbient = origWinterLight.OutdoorAmbient
			end
			origWinterLight = nil
		end
	end

	local function restoreWinterParts()
		for pt, rec in pairs(origWinterParts) do
			if pt and pt.Parent and not isPalletProtected(pt) then
				pcall(function()
					pt.Color = rec.col
					pt.Material = rec.mat
					pt.Reflectance = rec.refl
				end)
			end
		end
		table.clear(origWinterParts)
	end

	bind(workspace.DescendantAdded, function(o)
		if alive and st.winterMap and o:IsA("BasePart") then
			task.defer(function() applyWinterToPart(o) end)
		end
	end)

	setWinterMap = function(on)
		st.winterMap = on
		winterScanTok += 1
		local myTok = winterScanTok
		if on then
			applyWinterTerrain()
			applyWinterAtmosphere()
			createSnowEmitter()
			task.spawn(function()
				local all = workspace:GetDescendants()
				for i = 1, #all do
					if winterScanTok ~= myTok or not alive or not st.winterMap then break end
					applyWinterToPart(all[i])
					if i % 600 == 0 then task.wait() end
				end
			end)
		else
			destroySnowEmitter()
			restoreWinterParts()
			restoreWinterTerrain()
			restoreWinterAtmosphere()
		end
	end

	updateWinterMap = function()
		if not alive or not st.winterMap then return end
		local cam = workspace.CurrentCamera
		if not snowEmitter or not snowEmitter.Parent then createSnowEmitter() end
		if snowEmitter and cam then
			local cp = cam.CFrame.Position
			snowEmitter.CFrame = CFrame.new(cp.X, cp.Y + 42, cp.Z)
		end
		local wa = Lighting:FindFirstChild("ProHubWinterAtmosphere")
		if wa and wa:IsA("Atmosphere") then
			wa.Density = st.noFog and 0 or 0.28
		end
		if not st.noFog then
			Lighting.FogColor = Color3.fromRGB(215, 230, 248)
			Lighting.FogStart = 60
			Lighting.FogEnd = 420
		end
		if st.worldTint or st.shaders then
			local wc = Lighting:FindFirstChild("ProHubWinterCC")
			if wc then wc:Destroy() end
		elseif not Lighting:FindFirstChild("ProHubWinterCC") then
			make("ColorCorrectionEffect", {
				Name = "ProHubWinterCC",
				TintColor = Color3.fromRGB(228, 240, 255),
				Contrast = 0.04,
				Saturation = -0.14,
				Enabled = true
			}, Lighting)
		end
	end

	stopWinterMap = function()
		winterScanTok += 1
		st.winterMap = false
		destroySnowEmitter()
		restoreWinterParts()
		restoreWinterTerrain()
		restoreWinterAtmosphere()
	end
end

-- Third Person Engine
local setThirdPerson, updateThirdPerson, stopThirdPerson
do
	local origCamMode = LP.CameraMode
	local origMinZoom = LP.CameraMinZoomDistance
	local origMaxZoom = LP.CameraMaxZoomDistance
	local tpActive = false
	local tpSnapping = false
	local tpSnapToken = 0
	local tpConns = {}
	local tpCharParts = setmetatable({}, { __mode = "k" })

	local function disconnectTpConns()
		for _, c in ipairs(tpConns) do if c and c.Connected then c:Disconnect() end end
		table.clear(tpConns)
	end

	local function enforceTpProps()
		if not alive or not st.thirdPerson then return end
		if LP.CameraMode ~= Enum.CameraMode.Classic then
			pcall(function() LP.CameraMode = Enum.CameraMode.Classic end)
		end
		if LP.CameraMaxZoomDistance < 128 then
			pcall(function() LP.CameraMaxZoomDistance = 128 end)
		end
		if tpSnapping then
			if LP.CameraMinZoomDistance ~= 12 then
				pcall(function() LP.CameraMinZoomDistance = 12 end)
			end
		elseif LP.CameraMinZoomDistance > 0.5 then
			pcall(function() LP.CameraMinZoomDistance = 0.5 end)
		end
	end

	local function snapZoomOut()
		tpSnapToken += 1
		local myTok = tpSnapToken
		tpSnapping = true
		pcall(function()
			LP.CameraMode = Enum.CameraMode.Classic
			LP.CameraMaxZoomDistance = 128
			LP.CameraMinZoomDistance = 12
		end)
		task.delay(0.1, function()
			if tpSnapToken ~= myTok then return end
			tpSnapping = false
			if alive and st.thirdPerson then
				pcall(function()
					LP.CameraMinZoomDistance = 0.5
					LP.CameraMaxZoomDistance = 128
				end)
			end
		end)
	end

	local function restoreCharTransparency()
		for obj in pairs(tpCharParts) do
			if obj and obj.Parent then
				pcall(function() obj.LocalTransparencyModifier = 0 end)
			end
		end
		table.clear(tpCharParts)
	end

	updateThirdPerson = function()
		if not alive or not st.thirdPerson then return end
		enforceTpProps()
		local ch = LP.Character
		local cam = workspace.CurrentCamera
		if not ch or not cam then return end
		if (cam.CFrame.Position - cam.Focus.Position).Magnitude > 1.8 then
			for _, d in ipairs(ch:GetDescendants()) do
				if (d:IsA("BasePart") or d:IsA("Decal")) and d.Name ~= "HumanoidRootPart" then
					if d.LocalTransparencyModifier ~= 0 then
						tpCharParts[d] = true
						d.LocalTransparencyModifier = 0
					end
				end
			end
		end
	end

	setThirdPerson = function(on)
		st.thirdPerson = on
		if on then
			if not tpActive then
				tpActive = true
				origCamMode = LP.CameraMode
				origMinZoom = LP.CameraMinZoomDistance
				origMaxZoom = LP.CameraMaxZoomDistance
				disconnectTpConns()
				table.insert(tpConns, LP:GetPropertyChangedSignal("CameraMode"):Connect(enforceTpProps))
				table.insert(tpConns, LP:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(enforceTpProps))
				table.insert(tpConns, LP:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(enforceTpProps))
			end
			snapZoomOut()
		elseif tpActive then
			tpActive = false
			tpSnapToken += 1
			tpSnapping = false
			disconnectTpConns()
			restoreCharTransparency()
			pcall(function()
				LP.CameraMinZoomDistance = 0.5
				LP.CameraMaxZoomDistance = origMaxZoom
				LP.CameraMinZoomDistance = origMinZoom
				LP.CameraMode = origCamMode
			end)
		end
	end

	stopThirdPerson = function()
		if tpActive then
			st.thirdPerson = false
			setThirdPerson(false)
		else
			disconnectTpConns()
		end
	end
end

-- FPS Boost: disables shadows and removes heavy effects without affecting script features or light/base elements
local function isScriptManagedVisual(o)
	if not o then return true end
	if isProHub(o) or isPalletProtected(o) then return true end
	if o:FindFirstAncestor("ProHub_WinterSnowEmitter") or o:FindFirstAncestor("ProHub_RainEmitter")
		or o:FindFirstAncestor("ProHub_JumpRing") or o:FindFirstAncestor("ProHub_Dildo") then
		return true
	end
	if o.Name == "ProHub_WinterSnowEmitter" or o.Name == "ProHub_RainEmitter" or o.Name:find("ProHub_", 1, true) then
		return true
	end
	if st.customGrabTrail and isGrabVisual(o, false) then return true end
	return false
end

local function boostObj(o)
	if not st.fpsBoost or isScriptManagedVisual(o) then return end
	if o:IsA("BasePart") then
		if o.Size.Magnitude >= 8 and o.CastShadow then
			if fpsCache.sd[o] == nil then fpsCache.sd[o] = o.CastShadow end
			o.CastShadow = false
		end
	elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Smoke") or o:IsA("Fire") or o:IsA("Sparkles") then
		if o.Enabled then
			if fpsCache.ef[o] == nil then fpsCache.ef[o] = o.Enabled end
			o.Enabled = false
		end
	end
end

bind(workspace.DescendantAdded, function(o)
	if alive and st.fpsBoost then boostObj(o) end
end)

local function setFpsBoost(on)
	st.fpsBoost = on
	local tr = workspace:FindFirstChildOfClass("Terrain")
	if on then
		if not fpsCache.active then
			fpsCache.active = true
			fpsCache.sh, fpsCache.sf = Lighting.GlobalShadows, Lighting.ShadowSoftness
			pcall(function() fpsCache.q = settings().Rendering.QualityLevel end)
			if tr then
				fpsCache.w = { ws = tr.WaterWaveSize, sp = tr.WaterWaveSpeed, wr = tr.WaterReflectance, wt = tr.WaterTransparency }
			end
		end
		Lighting.GlobalShadows, Lighting.ShadowSoftness = false, 0
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
		if tr then
			tr.WaterWaveSize, tr.WaterWaveSpeed, tr.WaterReflectance, tr.WaterTransparency = 0, 0, 0, 0
			if type(sethiddenproperty) == "function" then pcall(sethiddenproperty, tr, "Decoration", false) end
		end
		for _, p in ipairs(Lighting:GetChildren()) do
			if (p:IsA("BlurEffect") or p:IsA("DepthOfFieldEffect") or p:IsA("SunRaysEffect")) and not p.Name:find("ProHub", 1, true) then
				if fpsCache.pe[p] == nil then fpsCache.pe[p] = p.Enabled end
				p.Enabled = false
			end
		end
		task.spawn(function()
			local all = workspace:GetDescendants()
			for i = 1, #all do
				if not st.fpsBoost then break end
				boostObj(all[i])
				if i % 900 == 0 then task.wait() end
			end
		end)
	elseif fpsCache.active then
		fpsCache.active = false
		if not st.fullbright then Lighting.GlobalShadows, Lighting.ShadowSoftness = fpsCache.sh, fpsCache.sf end
		if fpsCache.q then pcall(function() settings().Rendering.QualityLevel = fpsCache.q end) end
		if tr and fpsCache.w then
			tr.WaterWaveSize, tr.WaterWaveSpeed, tr.WaterReflectance, tr.WaterTransparency = fpsCache.w.ws, fpsCache.w.sp, fpsCache.w.wr, fpsCache.w.wt
			if type(sethiddenproperty) == "function" then pcall(sethiddenproperty, tr, "Decoration", true) end
		end
		for p, w in pairs(fpsCache.pe) do if p and p.Parent then p.Enabled = w end end
		for e, w in pairs(fpsCache.ef) do if e and e.Parent and not isScriptManagedVisual(e) then e.Enabled = w end end
		for s, w in pairs(fpsCache.sd) do if s and s.Parent and not isScriptManagedVisual(s) then s.CastShadow = w end end
		table.clear(fpsCache.pe)
		table.clear(fpsCache.ef)
		table.clear(fpsCache.sd)
	end
end

local origLight = { b = Lighting.Brightness, t = Lighting.ClockTime, s = Lighting.GlobalShadows, a = Lighting.Ambient, o = Lighting.OutdoorAmbient }
local function setFullbright(on)
	st.fullbright = on
	if on then
		origLight = { b = Lighting.Brightness, t = Lighting.ClockTime, s = Lighting.GlobalShadows, a = Lighting.Ambient, o = Lighting.OutdoorAmbient }
		Lighting.Brightness, Lighting.ClockTime, Lighting.GlobalShadows = 2, 14, false
		Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178), Color3.fromRGB(178, 178, 178)
	else
		Lighting.Brightness, Lighting.ClockTime, Lighting.GlobalShadows, Lighting.Ambient, Lighting.OutdoorAmbient =
			origLight.b, origLight.t, st.fpsBoost and false or origLight.s, origLight.a, origLight.o
	end
end

local origFog, origAtm = { e = Lighting.FogEnd, s = Lighting.FogStart }, setmetatable({}, { __mode = "k" })
local function setNoFog(on)
	st.noFog = on
	if on then
		origFog = { e = Lighting.FogEnd, s = Lighting.FogStart }
		Lighting.FogEnd, Lighting.FogStart = 100000, 0
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("Atmosphere") then
				if origAtm[v] == nil then origAtm[v] = v.Density end
				v.Density = 0
			end
		end
	else
		Lighting.FogEnd, Lighting.FogStart = origFog.e, origFog.s
		for a, d in pairs(origAtm) do if a and a.Parent then a.Density = d end end
		table.clear(origAtm)
	end
end

local origFov = (workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView) or 70
local function setCustomFov(on)
	st.customFov = on
	local cam = workspace.CurrentCamera
	if cam then
		if on then
			origFov = cam.FieldOfView
			cam.FieldOfView = st.fov
		else
			cam.FieldOfView = origFov
		end
	end
end

local function clearTint()
	for _, n in ipairs({ "ProHubColorCorrection", "ProHubBloom" }) do
		local o = Lighting:FindFirstChild(n)
		if o then o:Destroy() end
	end
end

local function spawnJumpCircle()
	local ch = LP.Character
	local hrp = getRoot(ch)
	if not hrp then return end
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { ch }
	local res = workspace:Raycast(hrp.Position, Vector3.new(0, -6, 0), rp)
	local pos = res and res.Position or (hrp.Position - Vector3.new(0, 2.8, 0))
	local col = st.jumpCircleColor
	pcall(function()
		local p = make("Part", {
			Name = "ProHub_JumpRing",
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Transparency = 1,
			Size = Vector3.new(1, 0.05, 1),
			CFrame = CFrame.new(pos + Vector3.new(0, 0.06, 0))
		}, workspace)
		for _, fc in ipairs({ Enum.NormalId.Top, Enum.NormalId.Bottom }) do
			local sg = make("SurfaceGui", { Face = fc, CanvasSize = Vector2.new(256, 256), LightInfluence = 0 }, p)
			local fr = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.88, 0.88),
				BackgroundColor3 = col,
				BackgroundTransparency = 0.74
			}, sg)
			make("UICorner", { CornerRadius = UDim.new(1, 0) }, fr)
			local s = make("UIStroke", { Color = col, Thickness = 7, Transparency = 0.05 }, fr)
			TweenService:Create(fr, TweenInfo.new(0.55), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(s, TweenInfo.new(0.55), { Transparency = 1, Thickness = 1 }):Play()
		end
		TweenService:Create(p, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(8.2, 0.05, 8.2) }):Play()
		task.delay(0.6, function() if p and p.Parent then p:Destroy() end end)
	end)
end

local auraObjs = {}
local function clearAura()
	for _, v in ipairs(auraObjs) do pcall(function() v:Destroy() end) end
	table.clear(auraObjs)
end

local function ensureAura(ch)
	local hrp, head = getRoot(ch), ch and ch:FindFirstChild("Head")
	if not hrp or not head or (hrp:FindFirstChild("ProHub_AuraLight") and ch:FindFirstChild("ProHub_AuraFloor")) then return end
	clearAura()
	local ac = st.auraColor
	local acL, acB = ac:Lerp(Color3.new(1, 1, 1), 0.35), ac:Lerp(Color3.new(1, 1, 1), 0.65)
	pcall(function()
		table.insert(auraObjs, make("PointLight", { Name = "ProHub_AuraLight", Color = ac, Brightness = 2.5, Range = 11, Enabled = not st.jumpCircle }, hrp))
		local fp = make("Part", {
			Name = "ProHub_AuraFloor",
			Anchored = false,
			CanCollide = false,
			CanQuery = false,
			Massless = true,
			Transparency = 1,
			Size = Vector3.new(6.8, 0.05, 6.8),
			CFrame = hrp.CFrame * CFrame.new(0, -2.85, 0)
		}, ch)
		make("WeldConstraint", { Part0 = hrp, Part1 = fp }, fp)
		for _, fc in ipairs({ Enum.NormalId.Top, Enum.NormalId.Bottom }) do
			local fsg = make("SurfaceGui", { Face = fc, CanvasSize = Vector2.new(320, 320), LightInfluence = 0 }, fp)
			local gl = make("Frame", {
				Name = "AuraGlow",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.65, 0.65),
				BackgroundColor3 = ac,
				BackgroundTransparency = 0.62,
				Visible = not st.jumpCircle
			}, fsg)
			make("UICorner", { CornerRadius = UDim.new(1, 0) }, gl)
			for i = 1, 4 do
				local sc = 0.94 - (i - 1) * 0.19
				local r = make("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(sc, sc),
					BackgroundTransparency = 1
				}, fsg)
				make("UICorner", { CornerRadius = UDim.new(1, 0) }, r)
				local rs = make("UIStroke", { Thickness = 7 - i, Color = acL }, r)
				make("UIGradient", {
					Color = ColorSequence.new(ac, Color3.new(1, 1, 1)),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.45, 0.15),
						NumberSequenceKeypoint.new(0.8, 0.75),
						NumberSequenceKeypoint.new(1, 0.95)
					})
				}, rs)
			end
		end
		table.insert(auraObjs, fp)
		local hp = make("Part", {
			Name = "ProHub_AuraHalo",
			Anchored = false,
			CanCollide = false,
			CanQuery = false,
			Massless = true,
			Transparency = 1,
			Size = Vector3.new(3.1, 0.05, 3.1),
			CFrame = head.CFrame * CFrame.new(0, 1.15, 0) * CFrame.Angles(math.rad(15), 0, math.rad(-15))
		}, ch)
		make("WeldConstraint", { Part0 = head, Part1 = hp }, hp)
		for _, fc in ipairs({ Enum.NormalId.Top, Enum.NormalId.Bottom }) do
			local hsg = make("SurfaceGui", { Face = fc, AlwaysOnTop = false, CanvasSize = Vector2.new(240, 240), LightInfluence = 0 }, hp)
			for i = 1, 2 do
				local sc = i == 1 and 0.84 or 0.72
				local hr = make("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(sc, sc),
					BackgroundTransparency = 1
				}, hsg)
				make("UICorner", { CornerRadius = UDim.new(1, 0) }, hr)
				local hs = make("UIStroke", { Thickness = i == 1 and 8 or 4, Color = i == 1 and acB or ac }, hr)
				make("UIGradient", {
					Color = ColorSequence.new(ac, Color3.new(1, 1, 1)),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.7, 0.1),
						NumberSequenceKeypoint.new(1, 0.65)
					})
				}, hs)
			end
		end
		table.insert(auraObjs, hp)
	end)
end

-- Player-only ESP Overlay
local EspGui = make("ScreenGui", {
	Name = "ProHubEspOverlay",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, hudParent)
local EspFolder = make("Folder", { Name = "Boxes" }, EspGui)
local LinesFolder = make("Folder", { Name = "Lines" }, EspGui)
local espEntries, lineEntries, origHumNames = {}, {}, setmetatable({}, { __mode = "k" })

local function cleanupEsp(plr)
	if espEntries[plr] and espEntries[plr].root then espEntries[plr].root:Destroy() end
	espEntries[plr] = nil
	if lineEntries[plr] then lineEntries[plr]:Destroy() end
	lineEntries[plr] = nil
end

local function restoreNicks()
	for h, p in pairs(origHumNames) do
		if h and h.Parent then pcall(function() h.DisplayDistanceType, h.HealthDisplayType = p.D, p.H end) end
	end
	table.clear(origHumNames)
end

local function getEspBox(plr)
	local e = espEntries[plr]
	if e and e.root and e.root.Parent then return e end
	local root = make("Frame", { Name = plr.Name .. "_ESP", BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 3 }, EspFolder)
	local fill = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3 }, root)
	local fc = make("UICorner", {}, fill)
	local out = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, root)
	local oc = make("UICorner", {}, out)
	local strk = make("UIStroke", { Thickness = 1.5 }, out)
	local corners = {}
	for idx, d in ipairs({
		{ Vector2.new(0, 0), UDim2.fromScale(0, 0), true }, { Vector2.new(0, 0), UDim2.fromScale(0, 0), false },
		{ Vector2.new(1, 0), UDim2.fromScale(1, 0), true }, { Vector2.new(1, 0), UDim2.fromScale(1, 0), false },
		{ Vector2.new(0, 1), UDim2.fromScale(0, 1), true }, { Vector2.new(0, 1), UDim2.fromScale(0, 1), false },
		{ Vector2.new(1, 1), UDim2.fromScale(1, 1), true }, { Vector2.new(1, 1), UDim2.fromScale(1, 1), false }
	}) do
		corners[idx] = { f = make("Frame", { AnchorPoint = d[1], Position = d[2], BorderSizePixel = 0, ZIndex = 5 }, root), h = d[3] }
	end
	local hpBg = make("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(0, -4, 0, 0),
		Size = UDim2.new(0, 3, 1, 0),
		BackgroundColor3 = Color3.fromRGB(12, 12, 16),
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		ZIndex = 4
	}, root)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, hpBg)
	local hpFill = make("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		ZIndex = 5
	}, hpBg)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, hpFill)
	local nLbl = make("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -3),
		Size = UDim2.fromOffset(160, 14),
		BackgroundTransparency = 1,
		Text = plr.DisplayName,
		TextColor3 = Color3.new(1, 1, 1),
		TextStrokeColor3 = Color3.fromRGB(10, 10, 14),
		TextStrokeTransparency = 0.35,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		ZIndex = 6
	}, root)
	local dLbl = make("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 3),
		Size = UDim2.fromOffset(120, 13),
		BackgroundTransparency = 1,
		TextColor3 = Color3.fromRGB(220, 220, 230),
		TextStrokeColor3 = Color3.fromRGB(10, 10, 14),
		TextStrokeTransparency = 0.35,
		Font = Enum.Font.GothamBold,
		TextSize = 9,
		Visible = false,
		ZIndex = 6
	}, root)
	e = { root = root, fill = fill, fc = fc, out = out, oc = oc, strk = strk, corners = corners, hpBg = hpBg, hpFill = hpFill, nLbl = nLbl, dLbl = dLbl }
	espEntries[plr] = e
	return e
end

bind(Players.PlayerRemoving, cleanupEsp)

local function drawPlayerEsp(plr, cam, cPos, hideN, sTr, fTr, isC, rad, o2D, lTr)
	local ch = plr.Character
	local hum, hrp = ch and ch:FindFirstChildOfClass("Humanoid"), getRoot(ch)
	if hum then
		if hideN then
			if not origHumNames[hum] then origHumNames[hum] = { D = hum.DisplayDistanceType, H = hum.HealthDisplayType } end
			if hum.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
			if hum.HealthDisplayType ~= Enum.HumanoidHealthDisplayType.AlwaysOff then hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff end
		elseif origHumNames[hum] then
			local p = origHumNames[hum]
			pcall(function() hum.DisplayDistanceType, hum.HealthDisplayType = p.D, p.H end)
			origHumNames[hum] = nil
		end
	end

	local ok = hum and hum.Health > 0 and hrp
	local dist = ok and (hrp.Position - cPos).Magnitude or 9e9

	if st.espBox then
		local e = espEntries[plr]
		if ok and dist <= st.espMaxDist then
			local head = ch:FindFirstChild("Head")
			local tW = head and (head.Position + Vector3.new(0, 0.75, 0)) or (hrp.Position + Vector3.new(0, 2.7, 0))
			local tSp, onT = cam:WorldToViewportPoint(tW)
			local bSp, onB = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.0, 0))
			if (onT or onB) and tSp.Z > 0.1 and bSp.Z > 0.1 then
				e = getEspBox(plr)
				local h = math.max(14, math.abs(bSp.Y - tSp.Y))
				local w = math.max(9, h * 0.58)
				e.root.Position, e.root.Size, e.root.Visible = UDim2.fromOffset((tSp.X + bSp.X) * 0.5 - w * 0.5, math.min(tSp.Y, bSp.Y)), UDim2.fromOffset(w, h), true
				e.fill.BackgroundColor3, e.fill.BackgroundTransparency, e.fc.CornerRadius = st.espColor, fTr, rad
				e.out.Visible = not isC
				if not isC then e.oc.CornerRadius, e.strk.Color, e.strk.Transparency = rad, st.espColor, sTr end
				local sl = math.clamp(math.floor(w * 0.28), 4, 16)
				for _, c in ipairs(e.corners) do
					c.f.Visible = isC
					if isC then
						c.f.BackgroundColor3, c.f.BackgroundTransparency, c.f.Size = st.espColor, sTr, c.h and UDim2.fromOffset(sl, 1.5) or UDim2.fromOffset(1.5, sl)
					end
				end
				e.hpBg.Visible = st.espHealth
				if st.espHealth then
					local fr = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
					e.hpFill.Size, e.hpFill.BackgroundColor3 = UDim2.fromScale(1, fr), Color3.fromHSV(fr * 0.33, 0.85, 0.95)
				end
				e.nLbl.Visible = st.espNames
				if st.espNames then e.nLbl.Text = plr.DisplayName end
				e.dLbl.Visible = st.espDistance
				if st.espDistance then e.dLbl.Text = tostring(math.floor(dist)) .. "M" end
			elseif e and e.root then
				e.root.Visible = false
			end
		elseif e and e.root then
			e.root.Visible = false
		end
	end

	if st.espLines then
		local ln = lineEntries[plr]
		if ok and dist <= st.espMaxDist then
			local sp, onS = cam:WorldToViewportPoint(hrp.Position)
			if onS and sp.Z > 0.1 then
				if not ln or not ln.Parent then
					ln = make("Frame", { Name = plr.Name .. "_Line", AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, ZIndex = 2 }, LinesFolder)
					lineEntries[plr] = ln
				end
				local t2 = Vector2.new(sp.X, sp.Y)
				local dl = t2 - o2D
				ln.Position, ln.Size, ln.Rotation = UDim2.fromOffset((o2D.X + t2.X) * 0.5, (o2D.Y + t2.Y) * 0.5), UDim2.fromOffset(dl.Magnitude, st.lineThickness), math.deg(math.atan2(dl.Y, dl.X))
				ln.BackgroundColor3, ln.BackgroundTransparency, ln.Visible = st.lineColor, lTr, true
			elseif ln then
				ln.Visible = false
			end
		elseif ln then
			ln.Visible = false
		end
	end
end

local lastJC, wasAir = 0, false

local function updateVisuals()
	local cam = workspace.CurrentCamera
	if st.fpsBoost then Lighting.GlobalShadows, Lighting.ShadowSoftness = false, 0 end
	if st.fullbright then
		Lighting.Brightness, Lighting.ClockTime, Lighting.GlobalShadows, Lighting.Ambient, Lighting.OutdoorAmbient =
			2, 14, false, Color3.fromRGB(178, 178, 178), Color3.fromRGB(178, 178, 178)
	end
	if st.noFog then
		Lighting.FogEnd = 100000
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("Atmosphere") then
				if origAtm[v] == nil then origAtm[v] = v.Density end
				v.Density = 0
			end
		end
	end
	if st.customFov and cam and math.abs(cam.FieldOfView - st.fov) > 0.1 then cam.FieldOfView = st.fov end
	if st.worldTint then
		local cc = Lighting:FindFirstChild("ProHubColorCorrection") or make("ColorCorrectionEffect", { Name = "ProHubColorCorrection", Saturation = 0.18, Contrast = 0.08 }, Lighting)
		cc.Enabled, cc.TintColor = true, st.worldTintColor
		local bl = Lighting:FindFirstChild("ProHubBloom") or make("BloomEffect", { Name = "ProHubBloom", Intensity = 0.45, Size = 22, Threshold = 1.15 }, Lighting)
		bl.Enabled = true
	else
		clearTint()
	end

	if st.customGrabTrail then updateGrabTrail(false) end

	local myHum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if myHum then
		local s = myHum:GetState()
		local air = (s == Enum.HumanoidStateType.Jumping or s == Enum.HumanoidStateType.Freefall or myHum.FloorMaterial == Enum.Material.Air)
		if wasAir and not air and st.jumpCircle and (tick() - lastJC) > 0.15 then
			lastJC = tick()
			spawnJumpCircle()
		end
		wasAir = air
	end

	local hrp = getRoot(LP.Character)
	if st.aura and LP.Character then
		ensureAura(LP.Character)
		local ac = st.auraColor
		local acL, acB = ac:Lerp(Color3.new(1, 1, 1), 0.35), ac:Lerp(Color3.new(1, 1, 1), 0.65)
		local pl = hrp and hrp:FindFirstChild("ProHub_AuraLight")
		if pl then pl.Enabled, pl.Color = not st.jumpCircle, ac end
		for _, pn in ipairs({ "ProHub_AuraFloor", "ProHub_AuraHalo" }) do
			local ap = LP.Character:FindFirstChild(pn)
			if ap then
				for i, d in ipairs(ap:GetDescendants()) do
					if d:IsA("UIGradient") then
						d.Rotation, d.Color = (tick() * (150 + i * 40)) % 360, ColorSequence.new(ac, Color3.new(1, 1, 1))
					elseif d:IsA("UIStroke") then
						d.Color = (pn == "ProHub_AuraHalo" and d.Thickness == 8) and acB or acL
					elseif d.Name == "AuraGlow" then
						d.Visible, d.BackgroundColor3 = not st.jumpCircle, ac
					end
				end
			end
		end
	elseif #auraObjs > 0 then
		clearAura()
	end

	if not cam then return end
	if not st.espBox then
		for _, e in pairs(espEntries) do if e.root then e.root.Visible = false end end
		if next(origHumNames) ~= nil then restoreNicks() end
	end
	if not st.espLines then
		for _, l in pairs(lineEntries) do if l then l.Visible = false end end
	end
	if not st.espBox and not st.espLines then return end

	local cPos, hideN = cam.CFrame.Position, st.espBox and st.espNames
	local sTr, fTr = 1 - (math.clamp(st.espOpacity, 0, 100) / 100), st.espFill and math.clamp(1 - (st.espOpacity / 100) * 0.25, 0.75, 1) or 1
	local isC, rad = (st.espStyle == "Corner"), (st.espStyle == "Rounded") and UDim.new(0, 6) or UDim.new(0, 0)
	local o2D, lTr = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y), 1 - (math.clamp(st.lineOpacity, 0, 100) / 100)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP then drawPlayerEsp(p, cam, cPos, hideN, sTr, fTr, isC, rad, o2D, lTr) end
	end
end

-- Dildo Engine (Visuals Tab)
local stopDildo, updateDildo
do
	local shaftFolder = nil
	local shaftItems = {}
	local builtLen = 0
	local BROWN_MAIN, BROWN_BUMP = Color3.fromRGB(128, 78, 52), Color3.fromRGB(62, 34, 22)
	local STEP = 0.78

	local function getSlots(len)
		local n = math.clamp(math.floor(len or 12), 4, 20)
		local s = { Vector3.new(-0.62, -0.22, -0.15), Vector3.new(0.62, -0.22, -0.15) }
		for i = 1, n do s[#s + 1] = Vector3.new(0, 0, -0.35 - (i - 1) * STEP) end
		return s, n
	end

	local function clearShaft()
		if shaftFolder and shaftFolder.Parent then shaftFolder:Destroy() end
		shaftFolder = nil
		table.clear(shaftItems)
		builtLen = 0
	end

	local function addBumpSet(parent, baseOff, radius, seed)
		for k = 0, 1 do
			local ang = seed * 2.2 + k * math.pi
			local bp = make("Part", {
				Name = "ProHub_DildoBump",
				Shape = Enum.PartType.Ball,
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				CastShadow = false,
				Material = Enum.Material.Slate,
				Color = BROWN_BUMP,
				Size = Vector3.new(0.2, 0.2, 0.2)
			}, parent)
			table.insert(shaftItems, { p = bp, off = CFrame.new(baseOff + Vector3.new(math.cos(ang) * radius, math.sin(ang) * radius, 0)) })
		end
	end

	local function buildShaft()
		clearShaft()
		local slots, n = getSlots(st.dildoLength)
		builtLen = n
		shaftFolder = make("Folder", { Name = "ProHub_Dildo" }, workspace)
		for i = 1, #slots do
			local isBase = i <= 2
			local isTip = i == #slots
			local sz = isBase and 1.5 or (isTip and 1.02 or 1.08)
			local pt = make("Part", {
				Name = "ProHub_DildoSeg",
				Shape = Enum.PartType.Ball,
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				CastShadow = false,
				Material = Enum.Material.Ground,
				Color = BROWN_MAIN,
				Size = Vector3.new(sz, sz, sz)
			}, shaftFolder)
			table.insert(shaftItems, { p = pt, off = CFrame.new(slots[i]) })
			addBumpSet(shaftFolder, slots[i], sz * 0.44, i)
		end
	end

	stopDildo = clearShaft

	updateDildo = function()
		if not alive or not st.dildo then
			if shaftFolder then stopDildo() end
			return
		end
		local root = getRoot(LP.Character)
		if not root then return end
		local baseCF = root.CFrame * CFrame.new(0, -0.65, -0.55)
		local _, n = getSlots(st.dildoLength)
		if not shaftFolder or builtLen ~= n then buildShaft() end
		for i = 1, #shaftItems do
			local it = shaftItems[i]
			if it.p and it.p.Parent then it.p.CFrame = baseCF * it.off end
		end
	end

	addTog(VisualsTab, "Visuals", "dildo", "Dildo", "Dildo", "Protruding brown sphere chain", false, function(v)
		if v then buildShaft() else clearShaft() end
		notify("Dildo: " .. (v and "ON" or "OFF"))
	end)
	addSld(VisualsTab, "Visuals", "dildoLength", "Dildo Length", "DildoLength", "Number of shaft segments", 4, 20, 12, 1, function()
		if st.dildo then buildShaft() end
	end)
end

-- Visuals Tab Controls
local syncVis, AuraTog = false, nil
addTog(VisualsTab, "Visuals", "fpsBoost", "Fps Boost", "FpsBoost", "Disables shadows and removes heavy FPS-draining effects", false, setFpsBoost)
AuraTog = addTog(VisualsTab, "Visuals", "aura", "Aura", "Aura", "Floor rings, tilted halo, and glow light", false, function(v)
	if syncVis then return end
	if not v then clearAura() end
end)
addCol(VisualsTab, "Visuals", "auraColor", "Aura Color", "AuraColor", "Sets Aura color", WHITE)
addTog(VisualsTab, "Visuals", "jumpCircle", "Jump Circles", "JumpCircles", "Expanding glowing ring on landing", false)
addCol(VisualsTab, "Visuals", "jumpCircleColor", "Jump Circles Color", "JumpCirclesColor", "Sets Jump Circles color", WHITE)
addTog(VisualsTab, "Visuals", "worldTint", "World Bloom & Tint", "WorldBloomTint", "Applies soft bloom and world color tint", false, function(v) if not v then clearTint() end end)
addCol(VisualsTab, "Visuals", "worldTintColor", "World Tint Color", "WorldTintColor", "Sets world lighting tint", TINT_DEFAULT)
addTog(VisualsTab, "Visuals", "winterMap", "Winter Map", "WinterMap", "Makes the map snowy and adds falling snow", false, function(v)
	setWinterMap(v)
	notify("Winter Map: " .. (v and "ON" or "OFF"))
end)
addTog(VisualsTab, "Visuals", "shaders", "Shaders", "Shaders", "Applies shader lighting and post-processing", false, function(v)
	setShaders(v)
	notify("Shaders: " .. (v and "ON" or "OFF"))
end)
addDrp(VisualsTab, "Visuals", "shadersType", "Shaders Type", "ShadersType", "Selects shader visual preset", { "Realistic", "Vibrant", "Cinematic", "Cold Frost" }, "Realistic", function()
	if st.shaders and updateShaders then updateShaders() end
end)
addTog(VisualsTab, "Visuals", "rain", "Rain", "Rain", "Adds falling rain effect around camera", false, function(v)
	setRain(v)
	notify("Rain: " .. (v and "ON" or "OFF"))
end)
addTog(VisualsTab, "Visuals", "customGrabTrail", "Custom Grab Trail", "CustomGrabTrail", "Changes FTAP grab trail, sphere, and beam color", false, setCustomGrabTrail)
addCol(VisualsTab, "Visuals", "grabTrailColor", "Grab Trail", "GrabTrail", "Sets grab trail and sphere color in FTAP", WHITE, onGrabTrailColorChanged)
addTog(VisualsTab, "Visuals", "customPallet", "Custom Pallet", "CustomPallet", "Glowing neon pallet effect without outline", false, setCustomPallet)
addCol(VisualsTab, "Visuals", "palletColor", "Pallet Color", "PalletColor", "Sets custom neon pallet color", WHITE, onPalletColorChanged)
addTog(VisualsTab, "Visuals", "espBox", "ESP Box", "EspBox", "Boxes around players", false, function(v) if not v then restoreNicks() end end)
addDrp(VisualsTab, "Visuals", "espStyle", "Box Style", "BoxStyle", "Corner, Full, or Rounded ESP box", { "Corner", "Full", "Rounded" }, "Corner")
addCol(VisualsTab, "Visuals", "espColor", "Box Color", "BoxColor", "Sets ESP box color", WHITE)
addSld(VisualsTab, "Visuals", "espOpacity", "Box Opacity", "BoxOpacity", "ESP box opacity", 10, 100, 100, 1)
addTog(VisualsTab, "Visuals", "espFill", "Fill Box", "FillBox", "Subtle fill inside ESP boxes", false)
addTog(VisualsTab, "Visuals", "espHealth", "Health Bar", "HealthBar", "Health bar next to ESP box", true)
addTog(VisualsTab, "Visuals", "espNames", "Show Names", "ShowNames", "Shows player names and hides Roblox built-in nicknames", false, function(v) if not v then restoreNicks() end end)
addTog(VisualsTab, "Visuals", "espDistance", "Show Distance", "ShowDistance", "Shows distance in meters below each player box", false)
addTog(VisualsTab, "Visuals", "espLines", "ESP Lines", "EspLines", "Tracer lines from bottom of screen to players", false)
addCol(VisualsTab, "Visuals", "lineColor", "Line Color", "LineColor", "Sets tracer line color", WHITE)
addSld(VisualsTab, "Visuals", "lineThickness", "Line Thickness", "LineThickness", "Tracer line thickness", 1, 5, 1.5, 0.5)
addSld(VisualsTab, "Visuals", "lineOpacity", "Line Opacity", "LineOpacity", "Tracer line opacity", 10, 100, 85, 1)
addSld(VisualsTab, "Visuals", "espMaxDist", "ESP Max Distance", "EspMaxDist", "Max render distance for player ESP boxes and lines", 50, 2000, 500, 25)
addTog(VisualsTab, "Visuals", "fullbright", "Fullbright", "Fullbright", "Brightens the entire map", false, setFullbright)
addTog(VisualsTab, "Visuals", "noFog", "No Fog", "NoFog", "Removes distance fog", false, setNoFog)
addTog(VisualsTab, "Visuals", "customFov", "Custom Fov", "CustomFov", "Enables custom FOV", false, setCustomFov)
addSld(VisualsTab, "Visuals", "fov", "Fov", "Fov", "Camera field of view", 50, 120, 70, 1, function(v)
	if st.customFov and workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = v end
end)

-- Player Tab Helpers
local flyBV, flyBG = nil, nil
local function stopFly()
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyBG then flyBG:Destroy() flyBG = nil end
	local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h then h.PlatformStand = false end
end

local function updateFly()
	local c = LP.Character
	local r, h, cam = getRoot(c), c and c:FindFirstChildOfClass("Humanoid"), workspace.CurrentCamera
	if not st.fly or not c or not r or not h or not cam then
		if flyBV or flyBG then stopFly() end
		return
	end
	h.PlatformStand = true
	if not flyBV or flyBV.Parent ~= r then
		if flyBV then flyBV:Destroy() end
		flyBV = make("BodyVelocity", { Name = "ProHub_FlyBV", MaxForce = Vector3.new(1e9, 1e9, 1e9) }, r)
	end
	if not flyBG or flyBG.Parent ~= r then
		if flyBG then flyBG:Destroy() end
		flyBG = make("BodyGyro", { Name = "ProHub_FlyBG", MaxTorque = Vector3.new(1e9, 1e9, 1e9), P = 9e4 }, r)
	end
	flyBG.CFrame = cam.CFrame
	local md, cf = h.MoveDirection, cam.CFrame
	local fl = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
	fl = fl.Magnitude > 1e-4 and fl.Unit or Vector3.new(0, 0, -1)
	local fr = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
	fr = fr.Magnitude > 1e-4 and fr.Unit or Vector3.new(1, 0, 0)
	local dir = md.Magnitude > 0.05 and (cf.LookVector * md:Dot(fl) + cf.RightVector * md:Dot(fr)) or Vector3.zero
	local up = ((UIS:IsKeyDown(Enum.KeyCode.Space) or h.Jump) and st.flySpeed) or (UIS:IsKeyDown(Enum.KeyCode.LeftControl) and -st.flySpeed) or 0
	flyBV.Velocity = (dir.Magnitude > 0 and dir.Unit * st.flySpeed or Vector3.zero) + Vector3.new(0, up, 0)
end

local function restoreCol()
	local c = LP.Character
	if not c then return end
	for _, pt in ipairs(c:GetDescendants()) do
		if pt:IsA("BasePart") and (pt.Name == "Torso" or pt.Name == "UpperTorso" or pt.Name == "LowerTorso" or pt.Name == "HumanoidRootPart" or pt.Name == "Head") then
			pt.CanCollide = true
		end
	end
end

-- Combat Tab: Power Fling + Silent Grab + Silent Grab Radius
local stopPowerFling, launchFlingPart
do
	local activeGrab = nil

	launchFlingPart = function(part)
		if not part or not part.Parent or part.Anchored then return end
		if LP.Character and part:IsDescendantOf(LP.Character) then return end
		local targetModel = part:FindFirstAncestorOfClass("Model")
		local flingPart = part
		if targetModel and Players:GetPlayerFromCharacter(targetModel) then
			flingPart = getRoot(targetModel) or part
		end
		if not flingPart or not flingPart.Parent or flingPart.Anchored then return end
		local cam = workspace.CurrentCamera
		local dir = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
		local vel = dir * st.powerFlingPower
		pcall(function()
			local oldBv = flingPart:FindFirstChild("ProHub_PowerFlingBV")
			if oldBv then oldBv:Destroy() end
			local bv = make("BodyVelocity", { Name = "ProHub_PowerFlingBV", MaxForce = Vector3.new(1e9, 1e9, 1e9), P = 1e6, Velocity = vel }, flingPart)
			flingPart.AssemblyLinearVelocity = vel
			flingPart.AssemblyAngularVelocity = Vector3.new(math.random(-25, 25), math.random(-25, 25), math.random(-25, 25))
			task.delay(0.22, function() if bv and bv.Parent then bv:Destroy() end end)
		end)
	end

	bind(workspace.ChildAdded, function(obj)
		if not alive or not st.powerFling then return end
		local ln = obj.Name:lower()
		if ln ~= "grabparts" and ln ~= "dragpart" then return end
		task.spawn(function()
			local tEnd = tick() + 0.6
			local gp = nil
			while obj.Parent and tick() < tEnd do
				gp = extractGrabbedPart(obj)
				if gp then break end
				task.wait(0.03)
			end
			if not gp or not obj.Parent then return end
			local rec = { model = obj, part = gp, launched = false }
			activeGrab = rec
			local ancConn
			ancConn = obj.AncestryChanged:Connect(function(_, parent)
				if parent ~= nil then return end
				if ancConn then ancConn:Disconnect() end
				if activeGrab == rec then activeGrab = nil end
				if not rec.launched and alive and st.powerFling then
					rec.launched = true
					launchFlingPart(rec.part)
				end
			end)
		end)
	end)

	bind(UIS.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if activeGrab and not activeGrab.launched and alive and st.powerFling then
				local rec = activeGrab
				task.delay(0.04, function()
					if rec and (not rec.model or not rec.model.Parent) and not rec.launched then
						rec.launched = true
						activeGrab = nil
						launchFlingPart(rec.part)
					end
				end)
			end
		end
	end)

	stopPowerFling = function() activeGrab = nil end

	local silentGrabBusy = false
	local silentGrabRay = RaycastParams.new()
	silentGrabRay.FilterType = Enum.RaycastFilterType.Exclude
	silentGrabRay.IgnoreWater = true
	local lastSgChar = nil
	local lastSgTarget, lastSgFlungTarget = nil, nil
	local lastSgFireTick, lastSgFlingTick = 0, 0
	local cachedGrabRemotes, lastRemCacheTick = {}, 0

	local function refreshGrabRemotesCache()
		table.clear(cachedGrabRemotes)
		for _, name in ipairs({ "GrabEvents", "RemoteEvents" }) do
			local cont = ReplicatedStorage:FindFirstChild(name)
			if cont then
				for _, ev in ipairs(cont:GetChildren()) do
					if ev:IsA("RemoteEvent") then
						local en = ev.Name:lower()
						if en == "requeststartdraggingitem" or en == "startdraggingitem" then
							table.insert(cachedGrabRemotes, { ev = ev, oneArg = true })
						elseif en == "creategrabline" or en == "setnetworkowner" or en:find("grab", 1, true) then
							table.insert(cachedGrabRemotes, { ev = ev, oneArg = false })
						end
					end
				end
			end
		end
		lastRemCacheTick = tick()
	end

	local function findSilentGrabCandidate()
		local cam = workspace.CurrentCamera
		local char = LP.Character
		local myRoot = getRoot(char)
		if not cam or not char or not myRoot then return nil end

		if char ~= lastSgChar then
			lastSgChar = char
			silentGrabRay.FilterDescendantsInstances = { char }
		end

		local myPos = myRoot.Position
		local camPos = cam.CFrame.Position
		local radius = st.silentGrabRadius
		local radiusSq = radius * radius

		local mouseLoc = UIS:GetMouseLocation()
		local ray = cam:ViewportPointToRay(mouseLoc.X, mouseLoc.Y)
		local camDist = (camPos - myPos).Magnitude
		local rayLen = math.min(radius + camDist + 4, 260)
		local hit = workspace:Raycast(ray.Origin, ray.Direction * rayLen, silentGrabRay)
		if hit then
			local inst = hit.Instance
			if inst and inst:IsA("BasePart") and not inst.Anchored and not isProHub(inst) then
				local hp = inst.Position
				local dx, dy, dz = hp.X - myPos.X, hp.Y - myPos.Y, hp.Z - myPos.Z
				if (dx * dx + dy * dy + dz * dz) <= radiusSq then
					return inst
				end
			end
		end

		local bestPart, bestDistSq = nil, radiusSq
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP then
				local pc = p.Character
				if pc then
					local r = pc:FindFirstChild("HumanoidRootPart") or getRoot(pc)
					if r then
						local rp = r.Position
						local dx, dy, dz = rp.X - myPos.X, rp.Y - myPos.Y, rp.Z - myPos.Z
						local dSq = dx * dx + dy * dy + dz * dz
						if dSq <= bestDistSq then
							local h = pc:FindFirstChildOfClass("Humanoid")
							if h and h.Health > 0 then
								bestDistSq, bestPart = dSq, r
							end
						end
					end
				end
			end
		end
		return bestPart
	end

	local function fireSilentGrabRemotes(targetPart)
		if not targetPart or not targetPart.Parent then return end
		if #cachedGrabRemotes == 0 and (tick() - lastRemCacheTick) >= 2 then
			refreshGrabRemotesCache()
		end
		local cf = targetPart.CFrame
		local stale = false
		for i = 1, #cachedGrabRemotes do
			local rec = cachedGrabRemotes[i]
			local ev = rec.ev
			if ev and ev.Parent then
				if rec.oneArg then
					pcall(function() ev:FireServer(targetPart) end)
				else
					pcall(function() ev:FireServer(targetPart, cf) end)
				end
			else
				stale = true
			end
		end
		if stale then refreshGrabRemotesCache() end
	end

	task.spawn(function()
		while alive do
			if st.silentGrab and not silentGrabBusy then
				silentGrabBusy = true
				local ok, targetPart = pcall(findSilentGrabCandidate)
				if ok and targetPart and targetPart.Parent then
					activeGrabPart = targetPart
					local now = tick()
					if targetPart ~= lastSgTarget or (now - lastSgFireTick) >= 0.32 then
						lastSgTarget = targetPart
						lastSgFireTick = now
						pcall(fireSilentGrabRemotes, targetPart)
						if st.powerFling and launchFlingPart and (targetPart ~= lastSgFlungTarget or (now - lastSgFlingTick) >= 0.32) then
							lastSgFlungTarget = targetPart
							lastSgFlingTick = now
							task.delay(0.03, function()
								if alive and st.silentGrab and st.powerFling and targetPart and targetPart.Parent then
									pcall(launchFlingPart, targetPart)
								end
							end)
						end
					end
				elseif ok and not targetPart then
					lastSgTarget = nil
				end
				silentGrabBusy = false
				task.wait(0.2)
			else
				lastSgTarget = nil
				lastSgFlungTarget = nil
				task.wait(0.3)
			end
		end
	end)

	addTog(CombatTab, "Combat", "powerFling", "Power Fling", "PowerFling", "Grab boost in camera direction (also triggers with Silent Grab)", false, function(v)
		if not v then stopPowerFling() end
		notify("Power Fling: " .. (v and "ON" or "OFF"))
	end)
	addSld(CombatTab, "Combat", "powerFlingPower", "Fling Power", "FlingPower", "Launch force applied to target", 100, 5000, 500, 25)
	addTog(CombatTab, "Combat", "silentGrab", "Silent Grab", "SilentGrab", "Silently grabs aimed or nearby targets without camera lock", false, function(v)
		if v then
			refreshGrabRemotesCache()
		else
			activeGrabPart = nil
			lastSgTarget = nil
			lastSgFlungTarget = nil
		end
		notify("Silent Grab: " .. (v and "ON" or "OFF"))
	end)
	addSld(CombatTab, "Combat", "silentGrabRadius", "Silent Grab Radius", "SilentGrabRadius", "Max distance in studs for Silent Grab", 5, 200, 32, 1)
end

-- Defense Tab: All Anti-* protections
local updateAntiHeartbeat, updateAntiStepped, stopAllAnti
do
	local lastChar = nil
	local lastStruggleTick = 0
	local lastExtinguishTick = 0
	local lastAntiKillHealTick = 0
	local antiGrabAnchoredHrp = nil
	local lastSafeKillCF = nil
	local lastSafeBhCF = nil
	local burnScanTok, killScanTok, bhScanTok = 0, 0, 0

	local origRagdollBS = setmetatable({}, { __mode = "k" })
	local origBurnFx = setmetatable({}, { __mode = "k" })
	local origBurnTouch = setmetatable({}, { __mode = "k" })
	local origKillTouch = setmetatable({}, { __mode = "k" })
	local origBreakJoints = setmetatable({}, { __mode = "k" })
	local origLagFx = setmetatable({}, { __mode = "k" })
	local origLagParts = setmetatable({}, { __mode = "k" })
	local origLagSounds = setmetatable({}, { __mode = "k" })
	local origBhConstraints = setmetatable({}, { __mode = "k" })
	local origBhParts = setmetatable({}, { __mode = "k" })

	local lagBurstReset, lagPartBurst, lagSoundBurst, lastLagGC = 0, 0, 0, 0
	local lagHighlightCache = setmetatable({}, { __mode = "k" })

	local burnPartKw = { "fire", "flame", "lava", "magma", "burn", "campfire", "bonfire", "mainfire", "inferno", "ember", "stove", "oven", "hearth" }
	local killPartKw = { "kill", "death", "dead", "void", "laser", "spike", "trap", "acid", "poison", "electric", "zap", "hazard", "hurt", "damage", "instakill", "lethal", "crush", "bomb", "tnt" }
	local bhKw = { "blackhole", "black hole", "vortex", "singularity", "magnet", "whirlpool", "tornado", "gravit", "suck", "pull" }
	local moverClasses = {
		BodyVelocity = true, BodyPosition = true, BodyGyro = true, BodyForce = true, BodyThrust = true,
		VectorForce = true, LinearVelocity = true, AlignPosition = true, AlignOrientation = true,
		RocketPropulsion = true, LineForce = true
	}

	local function hasAnyKw(low, list)
		for _, k in ipairs(list) do
			if low:find(k, 1, true) then return true end
		end
		return false
	end

	local function isBurnHazardPart(pt)
		if not pt or not pt:IsA("BasePart") or pt:IsA("Terrain") or isProHub(pt) or isInPlayerChar(pt) or isPalletProtected(pt) then return false end
		if pt:FindFirstAncestorWhichIsA("Tool") or pt:FindFirstAncestorWhichIsA("Accessory") then return false end
		if hasAnyKw(pt.Name:lower(), burnPartKw) then return true end
		return pt:FindFirstChildOfClass("Fire") ~= nil
	end

	local function isKillHazardPart(pt)
		if not pt or not pt:IsA("BasePart") or pt:IsA("Terrain") or pt:IsA("SpawnLocation") or isProHub(pt) or isInPlayerChar(pt) or isPalletProtected(pt) then return false end
		if pt:FindFirstAncestorWhichIsA("Tool") or pt:FindFirstAncestorWhichIsA("Accessory") then return false end
		return hasAnyKw(pt.Name:lower(), killPartKw)
	end

	local function isBlackHoleHazardPart(pt)
		if not pt or not pt:IsA("BasePart") or pt:IsA("Terrain") or isProHub(pt) or isInPlayerChar(pt) or isPalletProtected(pt) then return false end
		if pt:FindFirstAncestorWhichIsA("Tool") or pt:FindFirstAncestorWhichIsA("Accessory") then return false end
		if hasAnyKw(pt.Name:lower(), bhKw) then return true end
		local p = pt.Parent
		if p and p ~= workspace and p ~= game and hasAnyKw(p.Name:lower(), bhKw) then return true end
		return false
	end

	local function isForeignGrabLink(obj, char)
		if not obj or not char then return false end
		if obj:IsA("Weld") or obj:IsA("WeldConstraint") then
			local p0, p1 = obj.Part0, obj.Part1
			local in0 = p0 and p0:IsDescendantOf(char)
			local in1 = p1 and p1:IsDescendantOf(char)
			if (in0 and not in1 and p1) or (in1 and not in0 and p0) then
				local other = in0 and p1 or p0
				local parModel = other:FindFirstAncestorOfClass("Model")
				if parModel and parModel ~= char and Players:GetPlayerFromCharacter(parModel) then return true end
				local cur = other
				while cur and cur ~= workspace and cur ~= game do
					local nl = cur.Name:lower()
					if nl == "grabparts" or nl == "dragpart" then return true end
					cur = cur.Parent
				end
			end
		end
		return false
	end

	local function checkHeld(char)
		local heldObj = LP:FindFirstChild("IsHeld")
		if heldObj and heldObj:IsA("BoolValue") and heldObj.Value then return true end
		if char then
			local chHeld = char:FindFirstChild("IsHeld")
			if chHeld and chHeld:IsA("BoolValue") and chHeld.Value then return true end
			for _, d in ipairs(char:GetDescendants()) do
				if d.Name == "PartOwner" then
					if d:IsA("ObjectValue") and d.Value and d.Value ~= LP then return true end
					if d:IsA("StringValue") and d.Value ~= "" and d.Value ~= LP.Name then return true end
				elseif (d:IsA("Weld") or d:IsA("WeldConstraint")) and isForeignGrabLink(d, char) then
					return true
				end
			end
		end
		return false
	end

	local function fireStruggleRemotes()
		local now = tick()
		if (now - lastStruggleTick) < 0.08 then return end
		lastStruggleTick = now
		for _, contName in ipairs({ "CharacterEvents", "GrabEvents", "RemoteEvents" }) do
			local cont = ReplicatedStorage:FindFirstChild(contName)
			if cont then
				for _, ev in ipairs(cont:GetChildren()) do
					if ev:IsA("RemoteEvent") then
						local en = ev.Name:lower()
						if en == "struggle" or en == "endgrabearly" or en:find("struggle", 1, true) or en:find("ungrab", 1, true) or en:find("releasegrab", 1, true) then
							pcall(function()
								ev:FireServer(LP)
								ev:FireServer()
							end)
						end
					end
				end
			end
		end
	end

	local function suppressBurnOnChar(char)
		if not char then return end
		local cleared = false
		for _, d in ipairs(char:GetDescendants()) do
			if not isProHub(d) then
				if d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
					if d.Enabled then
						if origBurnFx[d] == nil then origBurnFx[d] = d.Enabled end
						d.Enabled = false
						cleared = true
					end
				elseif d:IsA("ParticleEmitter") then
					local nl = d.Name:lower()
					if (nl:find("fire", 1, true) or nl:find("flame", 1, true) or nl:find("burn", 1, true) or nl:find("ember", 1, true) or nl:find("smoke", 1, true)) and d.Enabled then
						if origBurnFx[d] == nil then origBurnFx[d] = d.Enabled end
						d.Enabled = false
						cleared = true
					end
				elseif d:IsA("BoolValue") then
					local nl = d.Name:lower()
					if (nl:find("burn", 1, true) or nl == "onfire" or nl == "isburning") and d.Value then
						d.Value = false
						cleared = true
					end
				end
			end
		end
		for _, src in ipairs({ LP, char }) do
			for _, attr in ipairs({ "Burning", "OnFire", "IsBurning", "Burn", "FireDamage" }) do
				if src:GetAttribute(attr) == true then
					pcall(function() src:SetAttribute(attr, false) end)
					cleared = true
				end
			end
		end
		if cleared and (tick() - lastExtinguishTick) >= 0.4 then
			lastExtinguishTick = tick()
			local rem = ReplicatedStorage:FindFirstChild("RemoteEvents") or ReplicatedStorage:FindFirstChild("CharacterEvents")
			if rem then
				for _, ev in ipairs(rem:GetChildren()) do
					if ev:IsA("RemoteEvent") then
						local en = ev.Name:lower()
						if en:find("extinguish", 1, true) or en:find("unburn", 1, true) then
							pcall(function() ev:FireServer() end)
						end
					end
				end
			end
		end
	end

	local function suppressBurnPart(pt)
		if isBurnHazardPart(pt) and pt.CanTouch then
			if origBurnTouch[pt] == nil then origBurnTouch[pt] = pt.CanTouch end
			pcall(function() pt.CanTouch = false end)
		end
	end

	local function suppressKillPart(pt)
		if isKillHazardPart(pt) and pt.CanTouch then
			if origKillTouch[pt] == nil then origKillTouch[pt] = pt.CanTouch end
			pcall(function() pt.CanTouch = false end)
		end
	end

	local function countActiveHighlights()
		local c = 0
		for h in pairs(lagHighlightCache) do
			if h and h.Parent and h.Enabled then c += 1 else lagHighlightCache[h] = nil end
		end
		return c
	end

	-- Anti Lag: only blocks exploit lag-spam floods
	local function suppressLagSpam(o)
		if not alive or not st.antiLag or not o or isScriptManagedVisual(o) then return end
		if o:IsA("Explosion") then
			if origLagFx[o] == nil then origLagFx[o] = { kind = "exp", vis = o.Visible, bp = o.BlastPressure } end
			pcall(function() o.Visible = false o.BlastPressure = 0 end)
		elseif o:IsA("ParticleEmitter") then
			if o.Rate > 120 then
				if origLagFx[o] == nil then origLagFx[o] = { kind = "rate", val = o.Rate } end
				pcall(function() o.Rate = 20 end)
			end
		elseif o:IsA("Highlight") then
			lagHighlightCache[o] = true
			if o.Enabled and countActiveHighlights() > 10 then
				if origLagFx[o] == nil then origLagFx[o] = { kind = "en", val = o.Enabled } end
				pcall(function() o.Enabled = false end)
			end
		elseif o:IsA("Sound") and o.Name ~= "ProHubRadioSound" then
			lagSoundBurst += 1
			if lagSoundBurst > 10 and (not LP.Character or not o:IsDescendantOf(LP.Character)) then
				if origLagSounds[o] == nil then origLagSounds[o] = o.Volume end
				pcall(function() o.Volume = 0 end)
			end
		elseif o:IsA("BasePart") and not o:IsA("Terrain") and not o.Anchored then
			if not isInPlayerChar(o) and not o:FindFirstAncestorWhichIsA("Tool") and not o:FindFirstAncestorWhichIsA("Accessory") then
				lagPartBurst += 1
				if lagPartBurst > 45 then
					if origLagParts[o] == nil then
						origLagParts[o] = { tr = o.Transparency, cc = o.CanCollide, cq = o.CanQuery, ct = o.CanTouch, cs = o.CastShadow }
					end
					pcall(function()
						o.Transparency = 1
						o.CanCollide = false
						o.CanQuery = false
						o.CanTouch = false
						o.CastShadow = false
					end)
				end
			end
		end
	end

	local function suppressBlackHoleObject(o, char)
		if not o or isProHub(o) or isPalletProtected(o) then return false end
		local stripped = false
		if o:IsA("BasePart") and isBlackHoleHazardPart(o) then
			if origBhParts[o] == nil then origBhParts[o] = { ct = o.CanTouch, cc = o.CanCollide } end
			pcall(function() o.CanTouch = false o.CanCollide = false end)
			stripped = true
		elseif o:IsA("Constraint") and not o:IsA("Weld") and not o:IsA("WeldConstraint") and not o:IsA("Motor6D") then
			if o:IsA("LineForce") or o:IsA("AlignPosition") or o:IsA("AlignOrientation") or o:IsA("VectorForce") or o:IsA("LinearVelocity") then
				local a0, a1 = o.Attachment0, nil
				pcall(function() a1 = o.Attachment1 end)
				local in0 = char and a0 and a0:IsDescendantOf(char)
				local in1 = char and a1 and a1:IsDescendantOf(char)
				if (in0 and not in1) or (in1 and not in0) or (o.Parent and hasAnyKw(o.Parent.Name:lower(), bhKw)) or hasAnyKw(o.Name:lower(), bhKw) then
					if o.Enabled then
						if origBhConstraints[o] == nil then origBhConstraints[o] = o.Enabled end
						pcall(function() o.Enabled = false end)
						stripped = true
					end
				end
			end
		end
		return stripped
	end

	local function restoreAntiGrab()
		if antiGrabAnchoredHrp and antiGrabAnchoredHrp.Parent then
			pcall(function() antiGrabAnchoredHrp.Anchored = false end)
		end
		antiGrabAnchoredHrp = nil
	end

	local function restoreAntiRagdoll()
		for bs, en in pairs(origRagdollBS) do
			if bs and bs.Parent then pcall(function() bs.Enabled = en end) end
		end
		table.clear(origRagdollBS)
		local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			pcall(function()
				hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
				hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
				hum:SetStateEnabled(Enum.HumanoidStateType.Physics, true)
			end)
		end
	end

	local function restoreAntiBurn()
		burnScanTok += 1
		for fx, en in pairs(origBurnFx) do
			if fx and fx.Parent then pcall(function() fx.Enabled = en end) end
		end
		table.clear(origBurnFx)
		for pt, ct in pairs(origBurnTouch) do
			if pt and pt.Parent then pcall(function() pt.CanTouch = ct end) end
		end
		table.clear(origBurnTouch)
	end

	local function restoreAntiKill()
		killScanTok += 1
		lastSafeKillCF = nil
		for pt, ct in pairs(origKillTouch) do
			if pt and pt.Parent then pcall(function() pt.CanTouch = ct end) end
		end
		table.clear(origKillTouch)
		for hum, bj in pairs(origBreakJoints) do
			if hum and hum.Parent then
				pcall(function()
					hum.BreakJointsOnDeath = bj
					hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
				end)
			end
		end
		table.clear(origBreakJoints)
	end

	local function restoreAntiLag()
		lagPartBurst, lagSoundBurst = 0, 0
		for obj, rec in pairs(origLagFx) do
			if obj and obj.Parent and not isScriptManagedVisual(obj) then
				pcall(function()
					if rec.kind == "exp" then obj.Visible = rec.vis obj.BlastPressure = rec.bp
					elseif rec.kind == "rate" then obj.Rate = rec.val
					else obj.Enabled = rec.val end
				end)
			end
		end
		table.clear(origLagFx)
		for pt, rec in pairs(origLagParts) do
			if pt and pt.Parent and not isScriptManagedVisual(pt) then
				pcall(function()
					pt.Transparency = rec.tr
					pt.CanCollide = rec.cc
					pt.CanQuery = rec.cq
					pt.CanTouch = rec.ct
					pt.CastShadow = rec.cs
				end)
			end
		end
		table.clear(origLagParts)
		for snd, vol in pairs(origLagSounds) do
			if snd and snd.Parent then pcall(function() snd.Volume = vol end) end
		end
		table.clear(origLagSounds)
	end

	local function restoreAntiBlackHole()
		bhScanTok += 1
		lastSafeBhCF = nil
		for c, en in pairs(origBhConstraints) do
			if c and c.Parent then pcall(function() c.Enabled = en end) end
		end
		table.clear(origBhConstraints)
		for pt, rec in pairs(origBhParts) do
			if pt and pt.Parent and not isPalletProtected(pt) then
				pcall(function() pt.CanTouch = rec.ct pt.CanCollide = rec.cc end)
			end
		end
		table.clear(origBhParts)
	end

	local function startBurnScan()
		burnScanTok += 1
		local myTok = burnScanTok
		suppressBurnOnChar(LP.Character)
		task.spawn(function()
			local all = workspace:GetDescendants()
			for i = 1, #all do
				if burnScanTok ~= myTok or not alive or not st.antiBurn then break end
				local o = all[i]
				if o:IsA("BasePart") then suppressBurnPart(o) end
				if i % 700 == 0 then task.wait() end
			end
		end)
	end

	local function startKillScan()
		killScanTok += 1
		local myTok = killScanTok
		task.spawn(function()
			local all = workspace:GetDescendants()
			for i = 1, #all do
				if killScanTok ~= myTok or not alive or not st.antiKill then break end
				local o = all[i]
				if o:IsA("BasePart") then suppressKillPart(o) end
				if i % 700 == 0 then task.wait() end
			end
		end)
	end

	local function startBlackHoleScan()
		bhScanTok += 1
		local myTok = bhScanTok
		task.spawn(function()
			local all = workspace:GetDescendants()
			for i = 1, #all do
				if bhScanTok ~= myTok or not alive or not st.antiBlackHole then break end
				suppressBlackHoleObject(all[i], LP.Character)
				if i % 700 == 0 then task.wait() end
			end
		end)
	end

	bind(workspace.DescendantAdded, function(o)
		if not alive or not o or isProHub(o) then return end
		if st.antiBurn then
			if LP.Character and o:IsDescendantOf(LP.Character) then
				suppressBurnOnChar(LP.Character)
			elseif o:IsA("BasePart") then
				suppressBurnPart(o)
			elseif o:IsA("Fire") and o.Parent and o.Parent:IsA("BasePart") then
				suppressBurnPart(o.Parent)
			end
		end
		if st.antiKill and o:IsA("BasePart") then suppressKillPart(o) end
		if st.antiLag then suppressLagSpam(o) end
		if st.antiBlackHole then suppressBlackHoleObject(o, LP.Character) end
	end)

	updateAntiStepped = function()
		if not alive then return end
		local char = LP.Character
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = getRoot(char)

		if st.antiRagdoll and hum then
			pcall(function()
				hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
				hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
				hum:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
			end)
			local s = hum:GetState()
			if not st.fly and (s == Enum.HumanoidStateType.Ragdoll or s == Enum.HumanoidStateType.FallingDown or s == Enum.HumanoidStateType.Physics) then
				hum.PlatformStand = false
				pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
			end
		end

		if st.antiGrab and hrp and checkHeld(char) and not st.fly then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end
	end

	updateAntiHeartbeat = function()
		if not alive then return end
		local char = LP.Character
		if char ~= lastChar then
			lastChar = char
			lastSafeKillCF = nil
			lastSafeBhCF = nil
			restoreAntiGrab()
		end

		local now = tick()
		if st.antiLag then
			if (now - lagBurstReset) >= 1 then
				lagBurstReset = now
				lagPartBurst, lagSoundBurst = 0, 0
			end
			if (now - lastLagGC) >= 2.5 then
				lastLagGC = now
				pcall(collectgarbage, "step", 200)
			end
		end

		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = getRoot(char)

		if st.antiGrab then
			local held = checkHeld(char)
			if held then
				fireStruggleRemotes()
				if hum and not st.fly then
					hum.Sit = false
					hum.PlatformStand = false
					pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
				end
				if hrp then
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					if not hrp.Anchored then
						hrp.Anchored = true
						antiGrabAnchoredHrp = hrp
					end
				end
			else
				restoreAntiGrab()
			end
		elseif antiGrabAnchoredHrp then
			restoreAntiGrab()
		end

		if st.antiRagdoll then
			for _, src in ipairs({ LP, char }) do
				for _, attr in ipairs({ "Ragdoll", "Ragdolled", "IsRagdolled", "Stunned" }) do
					if src:GetAttribute(attr) == true then pcall(function() src:SetAttribute(attr, false) end) end
				end
			end
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BallSocketConstraint") and d.Enabled then
					if origRagdollBS[d] == nil then origRagdollBS[d] = d.Enabled end
					d.Enabled = false
				elseif d:IsA("Motor6D") and not d.Enabled then
					d.Enabled = true
				elseif d:IsA("BoolValue") then
					local nl = d.Name:lower()
					if (nl == "ragdoll" or nl == "ragdolled" or nl == "isragdoll" or nl == "isragdolled" or nl == "stun" or nl == "stunned") and d.Value then
						d.Value = false
					end
				end
			end
		end

		if st.antiBurn then suppressBurnOnChar(char) end

		if st.antiKill and hum then
			if origBreakJoints[hum] == nil then origBreakJoints[hum] = hum.BreakJointsOnDeath end
			if hum.BreakJointsOnDeath then hum.BreakJointsOnDeath = false end
			pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
			if hrp then
				local fallY = workspace.FallenPartsDestroyHeight
				if hrp.Position.Y > (fallY + 35) and hrp.AssemblyLinearVelocity.Magnitude < 120 then
					lastSafeKillCF = hrp.CFrame
				elseif hrp.Position.Y < (fallY + 30) then
					hrp.AssemblyLinearVelocity = Vector3.zero
					hrp.AssemblyAngularVelocity = Vector3.zero
					hrp.CFrame = lastSafeKillCF or CFrame.new(0, 25, 0)
				end
			end
			if hum.Health <= 0 and (now - lastAntiKillHealTick) >= 0.15 then
				lastAntiKillHealTick = now
				pcall(function()
					hum.Health = hum.MaxHealth
					hum:ChangeState(Enum.HumanoidStateType.Running)
				end)
			end
		end

		if st.antiKick and hum and hrp then
			local seat = hum.SeatPart
			if seat then
				local sm = seat:FindFirstAncestorOfClass("Model")
				local sn = sm and sm.Name:lower() or ""
				local badSeat = (not seat.Anchored and seat.AssemblyLinearVelocity.Magnitude > 80)
					or (sm and sm ~= char and Players:GetPlayerFromCharacter(sm) ~= nil)
					or sn:find("blobman", 1, true) or sn:find("kick", 1, true) or sn:find("ban", 1, true) or sn:find("fling", 1, true)
				if badSeat then
					hum.Sit = false
					for _, w in ipairs(char:GetDescendants()) do
						if w:IsA("Weld") and w.Name == "SeatWeld" then pcall(function() w:Destroy() end) end
					end
					for _, w in ipairs(seat:GetChildren()) do
						if w:IsA("Weld") and w.Name == "SeatWeld" then pcall(function() w:Destroy() end) end
					end
				end
			end
			if not st.fly and hrp.AssemblyLinearVelocity.Magnitude > 220 then
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
			end
		end

		if st.antiBlackHole and hrp and not st.fly then
			local stripped = false
			for _, d in ipairs(char:GetDescendants()) do
				if moverClasses[d.ClassName] and not isProHub(d) then
					pcall(function() d:Destroy() end)
					stripped = true
				elseif suppressBlackHoleObject(d, char) then
					stripped = true
				end
			end
			local speed = hrp.AssemblyLinearVelocity.Magnitude
			local fallY = workspace.FallenPartsDestroyHeight
			if speed > 140 then
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
				stripped = true
			end
			if stripped and lastSafeBhCF and (hrp.Position - lastSafeBhCF.Position).Magnitude > 65 and hrp.Position.Y > (fallY + 25) then
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
				hrp.CFrame = lastSafeBhCF
			elseif speed < 85 and hrp.Position.Y > (fallY + 35) then
				lastSafeBhCF = hrp.CFrame
			end
		end
	end

	stopAllAnti = function()
		restoreAntiGrab()
		restoreAntiRagdoll()
		restoreAntiBurn()
		restoreAntiKill()
		restoreAntiLag()
		restoreAntiBlackHole()
	end

	addTog(DefenseTab, "Defense", "antiGrab", "Anti Grab", "AntiGrab", "Auto-struggles and locks position when grabbed by another player", false, function(v)
		if not v then restoreAntiGrab() end
		notify("Anti Grab: " .. (v and "ON" or "OFF"))
	end)
	addTog(DefenseTab, "Defense", "antiRagdoll", "Anti Ragdoll", "AntiRagdoll", "Disables ragdoll, falling down, and physics stumble states", false, function(v)
		if not v then restoreAntiRagdoll() end
		notify("Anti Ragdoll: " .. (v and "ON" or "OFF"))
	end)
	addTog(DefenseTab, "Defense", "antiBurn", "Anti Burn", "AntiBurn", "Extinguishes fire on character and disables fire/lava touch", false, function(v)
		if v then startBurnScan() else restoreAntiBurn() end
		notify("Anti Burn: " .. (v and "ON" or "OFF"))
	end)
	addTog(DefenseTab, "Defense", "antiKill", "Anti Kill", "AntiKill", "Blocks death states, kill parts, and void falls", false, function(v)
		if v then startKillScan() else restoreAntiKill() end
		notify("Anti Kill: " .. (v and "ON" or "OFF"))
	end)
	addTog(DefenseTab, "Defense", "antiKick", "Anti Kick", "AntiKick", "Blocks client Kick calls and forced seat/kick exploits", false, function(v)
		notify("Anti Kick: " .. (v and "ON" or "OFF"))
	end)
	addTog(DefenseTab, "Defense", "antiLag", "Anti Lag", "AntiLag", "Blocks exploit lag-spam scripts (part/sound/explosion/highlight floods)", false, function(v)
		if not v then restoreAntiLag() end
		notify("Anti Lag: " .. (v and "ON" or "OFF"))
	end)
	addTog(DefenseTab, "Defense", "antiBlackHole", "Anti Black Hole", "AntiBlackHole", "Removes pulling forces, vortex hazards, and sudden pull spikes", false, function(v)
		if v then startBlackHoleScan() else restoreAntiBlackHole() end
		notify("Anti Black Hole: " .. (v and "ON" or "OFF"))
	end)
end

-- Misc Tab: Pin Menu Bar + Spectate + Player Nickname Dropdown + FreezeGraphics + Coin Changer + Third Person + Use Executor Name + Winter Wallpaper
local applyHubTitle, updateSpectate, stopSpectate, updatePinMenuBar, stopPinMenuBar
do
	local specActive = false
	local specDrop = nil

	local function getPlayerChoices()
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP then table.insert(list, p.Name) end
		end
		table.sort(list)
		if #list == 0 then table.insert(list, LP.Name) end
		return list
	end

	local initChoices = getPlayerChoices()
	if st.spectateTarget == "" then
		st.spectateTarget = initChoices[1]
	end

	local function findSpectateSubject()
		if st.spectateTarget == "" then return nil end
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Name == st.spectateTarget or p.DisplayName == st.spectateTarget then
				local ch = p.Character
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if hum then return hum end
				local root = getRoot(ch)
				if root then return root end
			end
		end
		return nil
	end

	local function resetCameraToLocal()
		local cam = workspace.CurrentCamera
		if not cam then return end
		cam.CameraType = Enum.CameraType.Custom
		local ch = LP.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if hum then
			cam.CameraSubject = hum
		else
			local root = getRoot(ch)
			if root then cam.CameraSubject = root end
		end
	end

	stopSpectate = function()
		if specActive then
			specActive = false
			resetCameraToLocal()
		end
	end

	updateSpectate = function()
		if not alive or not st.spectate then
			if specActive then stopSpectate() end
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local subj = findSpectateSubject()
		if subj and subj.Parent then
			specActive = true
			if cam.CameraType ~= Enum.CameraType.Custom then cam.CameraType = Enum.CameraType.Custom end
			if cam.CameraSubject ~= subj then cam.CameraSubject = subj end
		elseif specActive then
			resetCameraToLocal()
		end
	end

	-- Pin Menu Bar: locks accidental window dragging and keeps menu bar/window pinned in place
	local pinnedRoot = nil
	local pinnedPos = nil
	local lockedDraggables = setmetatable({}, { __mode = "k" })

	local function findMenuRoot()
		if type(Window) == "table" and type(Window.UIElements) == "table" then
			local m = Window.UIElements.Main
			if typeof(m) == "Instance" and m:IsA("GuiObject") then return m end
			if type(m) == "table" and typeof(m.Main) == "Instance" and m.Main:IsA("GuiObject") then return m.Main end
		end
		local roots = { CoreGui, LP:FindFirstChild("PlayerGui") }
		if type(gethui) == "function" then
			local ok, h = pcall(gethui)
			if ok and typeof(h) == "Instance" then table.insert(roots, 1, h) end
		end
		for _, r in ipairs(roots) do
			if r then
				for _, o in ipairs(r:GetDescendants()) do
					if o:IsA("TextLabel") and (o.Text == "Fling Things And People" or o.Text == "99 Nights In The Forest") and not isProHub(o) then
						local cur = o.Parent
						while cur and not cur:IsA("ScreenGui") and cur ~= game do
							if cur:IsA("GuiObject") and cur.AbsoluteSize.X >= 360 and cur.AbsoluteSize.Y >= 240 then
								return cur
							end
							cur = cur.Parent
						end
					end
				end
			end
		end
		return nil
	end

	updatePinMenuBar = function()
		if not alive or not st.pinMenuBar then return end
		local root = findMenuRoot()
		if not root then return end
		if pinnedRoot ~= root or not pinnedPos then
			pinnedRoot = root
			pinnedPos = root.Position
			for _, d in ipairs(root:GetDescendants()) do
				if (d:IsA("TextButton") or d:IsA("ImageButton") or d:IsA("Frame")) and d.Active and d.AbsoluteSize.Y <= 48 then
					lockedDraggables[d] = true
				end
			end
		elseif root.Position ~= pinnedPos then
			root.Position = pinnedPos
		end
	end

	stopPinMenuBar = function()
		pinnedRoot = nil
		pinnedPos = nil
		table.clear(lockedDraggables)
	end

	addTog(MiscTab, "Misc", "pinMenuBar", "Pin Menu Bar", "PinMenuBar", "Pins the menu bar and locks window position", false, function(v)
		if v then updatePinMenuBar() else stopPinMenuBar() end
		notify("Pin Menu Bar: " .. (v and "ON" or "OFF"))
	end)

	addTog(MiscTab, "Misc", "spectate", "Spectate", "Spectate", "Spectates the selected player on the server", false, function(v)
		if v then
			if st.spectateTarget == "" then
				st.spectateTarget = getPlayerChoices()[1]
				pcall(function() if specDrop and specDrop.Set then specDrop:Set(st.spectateTarget) end end)
			end
			updateSpectate()
		else
			stopSpectate()
		end
		notify("Spectate: " .. (v and "ON" or "OFF"))
	end)

	specDrop = addDrp(MiscTab, "Misc", "spectateTarget", "Spectate Player", "SpectatePlayer", "Select a player to spectate", initChoices, st.spectateTarget, function(v)
		st.spectateTarget = v
		if st.spectate then updateSpectate() end
	end)

	local function refreshSpectateList()
		local list = getPlayerChoices()
		pcall(function() if specDrop and specDrop.Refresh then specDrop:Refresh(list) end end)
		local stillHere = false
		for _, name in ipairs(list) do
			if name == st.spectateTarget then stillHere = true break end
		end
		if not stillHere then
			st.spectateTarget = list[1]
			pcall(function() if specDrop and specDrop.Set then specDrop:Set(st.spectateTarget) end end)
			if st.spectate then updateSpectate() end
		end
	end

	bind(Players.PlayerAdded, function()
		if alive then task.defer(refreshSpectateList) end
	end)
	bind(Players.PlayerRemoving, function(plr)
		if alive then
			if st.spectate and (plr.Name == st.spectateTarget or plr.DisplayName == st.spectateTarget) then
				resetCameraToLocal()
			end
			task.defer(refreshSpectateList)
		end
	end)

	addTog(MiscTab, "Misc", "freezeGraphics", "FreezeGraphics", "FreezeGraphics", "Prevents the game from automatically changing graphics quality or lighting", false, function(v)
		setFreezeGraphics(v)
		notify("FreezeGraphics: " .. (v and "ON" or "OFF"))
	end)

	addTog(MiscTab, "Misc", "coinChanger", "Coin Changer", "CoinChanger", "Visually changes your coin counter without lag", false, function(v)
		setCoinChanger(v)
		notify("Coin Changer: " .. (v and "ON" or "OFF"))
	end)

	local coinInput = MiscTab:Input({
		Title = "Coin Amount",
		Placeholder = "999999",
		Callback = function(txt)
			st.coinValue = tostring(txt or "")
			if st.coinChanger then applyCoinValue(true) end
		end
	})
	reg(coinInput, "Coin Amount", "Amount to display for Coin Changer", "CoinAmount")
	cfgControls["coinValue"] = {
		kind = "str",
		get = function() return st.coinValue end,
		set = function(v)
			st.coinValue = tostring(v)
			pcall(function() if coinInput.Set then coinInput:Set(st.coinValue) end end)
			if st.coinChanger then applyCoinValue(true) end
		end
	}

	addTog(MiscTab, "Misc", "thirdPerson", "Third Person", "ThirdPerson", "Unlocks third-person camera with free zoom", false, setThirdPerson)

	local curHubTitle = "ProHub"
	local hubTitleObjs = setmetatable({}, { __mode = "k" })

	applyHubTitle = function(on)
		st.useExecutorName = on
		local target = on and hubExecTitle or "ProHub"
		local roots = { CoreGui, LP:FindFirstChild("PlayerGui") }
		if type(gethui) == "function" then
			local ok, h = pcall(gethui)
			if ok and typeof(h) == "Instance" then table.insert(roots, 1, h) end
		end
		for _, r in ipairs(roots) do
			if r then
				for _, o in ipairs(r:GetDescendants()) do
					if (o:IsA("TextLabel") or o:IsA("TextButton")) and (not EspGui or not o:IsDescendantOf(EspGui)) and not o:FindFirstAncestorWhichIsA("ScrollingFrame") then
						if o.Text == curHubTitle or o.Text == "ProHub" then hubTitleObjs[o] = true end
					end
				end
			end
		end
		pcall(function() if Window.SetTitle then Window:SetTitle(target) end end)
		pcall(function()
			Window:EditOpenButton({
				Title = target,
				Icon = "zap",
				CornerRadius = UDim.new(1, 0),
				StrokeThickness = 1.5,
				Color = ColorSequence.new(Color3.fromRGB(8, 8, 10), Color3.fromRGB(18, 18, 22)),
				OnlyMobile = false,
				Enabled = true,
				Draggable = true
			})
		end)
		for o in pairs(hubTitleObjs) do
			if o and o.Parent then pcall(function() o.Text = target end)
			else hubTitleObjs[o] = nil end
		end
		curHubTitle = target
	end

	addTog(MiscTab, "Misc", "useExecutorName", "Use Executor Name", "UseExecutorName", "Replaces hub title with your executor name", false, function(v)
		applyHubTitle(v)
		notify("Use Executor Name: " .. (v and "ON" or "OFF"))
	end)

	addTog(MiscTab, "Misc", "winterWallpaper", "Winter Wallpaper", "WinterWallpaper", "Adds animated New Year winter wallpaper inside the script menu", false, function(v)
		setWinterWallpaper(v)
		notify("Winter Wallpaper: " .. (v and "ON" or "OFF"))
	end)
end

-- Menu Search Bar (instant case-insensitive search across all tabs, localized & clearable)
local searchBoxRef = nil
do
	local searchGui = make("ScreenGui", {
		Name = "ProHubSearchOverlay",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	}, hudParent)

	local barFrame = make("Frame", {
		Name = "ProHubSearchBar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12),
		Size = UDim2.fromOffset(230, 30),
		BackgroundColor3 = Color3.fromRGB(12, 12, 16),
		BackgroundTransparency = 0.14,
		BorderSizePixel = 0,
		Active = true,
		Visible = false,
		ZIndex = 30
	}, searchGui)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, barFrame)
	make("UIStroke", { Color = Color3.fromRGB(62, 62, 76), Thickness = 1, Transparency = 0.3 }, barFrame)

	local sBox = make("TextBox", {
		Name = "SearchInput",
		Position = UDim2.fromOffset(8, 0),
		Size = UDim2.new(1, -28, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		PlaceholderText = L("SearchPlaceholder"),
		TextColor3 = Color3.fromRGB(242, 242, 247),
		PlaceholderColor3 = Color3.fromRGB(145, 145, 162),
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
		ZIndex = 31
	}, barFrame)
	searchBoxRef = sBox

	local clearBtn = make("TextButton", {
		Name = "ClearBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -5, 0.5, 0),
		Size = UDim2.fromOffset(18, 18),
		BackgroundColor3 = Color3.fromRGB(32, 32, 42),
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Text = "×",
		TextColor3 = Color3.fromRGB(220, 220, 232),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		Visible = false,
		ZIndex = 32
	}, barFrame)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, clearBtn)

	local resultsPanel = make("ScrollingFrame", {
		Name = "SearchResultsPanel",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 46),
		Size = UDim2.fromOffset(380, 250),
		BackgroundColor3 = Color3.fromRGB(10, 10, 14),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Color3.fromRGB(115, 115, 135),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Visible = false,
		ZIndex = 35
	}, searchGui)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, resultsPanel)
	make("UIStroke", { Color = Color3.fromRGB(70, 70, 88), Thickness = 1, Transparency = 0.25 }, resultsPanel)
	make("UIPadding", {
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8)
	}, resultsPanel)
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5)
	}, resultsPanel)

	local function isMenuVisibleNow()
		if type(Window) == "table" and type(Window.UIElements) == "table" then
			local m = Window.UIElements.Main
			if typeof(m) == "Instance" and m:IsA("GuiObject") then return m.Visible end
			if type(m) == "table" and typeof(m.Main) == "Instance" and m.Main:IsA("GuiObject") then return m.Main.Visible end
		end
		local roots = { CoreGui, LP:FindFirstChild("PlayerGui") }
		if type(gethui) == "function" then
			local ok, h = pcall(gethui)
			if ok and typeof(h) == "Instance" then table.insert(roots, 1, h) end
		end
		for _, r in ipairs(roots) do
			if r then
				for _, o in ipairs(r:GetDescendants()) do
					if o:IsA("TextLabel") and (o.Text == "Fling Things And People" or o.Text == "99 Nights In The Forest") and not isProHub(o) then
						local cur = o.Parent
						while cur and not cur:IsA("ScreenGui") and cur ~= game do
							if cur:IsA("GuiObject") and cur.AbsoluteSize.X >= 360 and cur.AbsoluteSize.Y >= 240 then
								return cur.Visible
							end
							cur = cur.Parent
						end
					end
				end
			end
		end
		return false
	end

	local function selectTabAndFeature(meta)
		pcall(function()
			if meta.tab and meta.tab.Select then meta.tab:Select() end
		end)
		local roots = { CoreGui, LP:FindFirstChild("PlayerGui") }
		if type(gethui) == "function" then
			local ok, h = pcall(gethui)
			if ok and typeof(h) == "Instance" then table.insert(roots, 1, h) end
		end
		local tabLoc = L(meta.tabKey)
		for _, r in ipairs(roots) do
			if r then
				for _, o in ipairs(r:GetDescendants()) do
					if (o:IsA("TextButton") or o:IsA("TextLabel")) and (o.Text == tabLoc or o.Text == meta.tabKey) then
						local btn = o:IsA("TextButton") and o or o:FindFirstAncestorWhichIsA("TextButton")
						if btn then
							pcall(function()
								for _, sig in ipairs({ "Activated", "MouseButton1Click" }) do
									if btn[sig] and btn[sig].Fire then pcall(function() btn[sig]:Fire() end) end
								end
							end)
						end
					end
				end
			end
		end
	end

	refreshSearchView = function()
		if not alive then return end
		sBox.PlaceholderText = L("SearchPlaceholder")
		local menuVis = isMenuVisibleNow()
		barFrame.Visible = menuVis
		local qRaw = sBox.Text or ""
		clearBtn.Visible = (qRaw ~= "")
		if not menuVis or qRaw == "" then
			resultsPanel.Visible = false
			return
		end

		local q = qRaw:lower():match("^%s*(.-)%s*$") or ""
		if q == "" then
			resultsPanel.Visible = false
			return
		end

		for _, ch in ipairs(resultsPanel:GetChildren()) do
			if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end
		end

		local matches = {}
		for _, feat in ipairs(searchableFeatures) do
			local titleLoc = L(feat.langKey)
			local tabLoc = L(feat.tabKey)
			local hay = (titleLoc .. " " .. feat.fallbackTitle .. " " .. tabLoc .. " " .. feat.tabKey .. " " .. (feat.desc or "")):lower()
			if hay:find(q, 1, true) then
				table.insert(matches, { feat = feat, titleLoc = titleLoc, tabLoc = tabLoc })
			end
		end

		resultsPanel.Visible = true
		if #matches == 0 then
			make("TextLabel", {
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 28),
				BackgroundTransparency = 1,
				Text = L("NoSearchResults"),
				TextColor3 = Color3.fromRGB(175, 175, 192),
				Font = Enum.Font.GothamMedium,
				TextSize = 11,
				ZIndex = 36
			}, resultsPanel)
			return
		end

		for idx, m in ipairs(matches) do
			local row = make("Frame", {
				LayoutOrder = idx,
				Size = UDim2.new(1, 0, 0, 30),
				BackgroundColor3 = Color3.fromRGB(22, 22, 30),
				BackgroundTransparency = 0.18,
				BorderSizePixel = 0,
				ZIndex = 36
			}, resultsPanel)
			make("UICorner", { CornerRadius = UDim.new(0, 6) }, row)

			local statusSuffix = ""
			if m.feat.kind == "toggle" and m.feat.getState then
				statusSuffix = m.feat.getState() and " [ON]" or " [OFF]"
			elseif m.feat.kind == "dropdown" and m.feat.getValue then
				statusSuffix = " (" .. tostring(m.feat.getValue()) .. ")"
			elseif m.feat.kind == "slider" and m.feat.getValue then
				statusSuffix = " (" .. tostring(m.feat.getValue()) .. ")"
			end

			make("TextLabel", {
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(1, -118, 1, 0),
				BackgroundTransparency = 1,
				Text = m.titleLoc .. statusSuffix .. "  •  " .. m.tabLoc,
				TextColor3 = Color3.fromRGB(240, 240, 248),
				Font = Enum.Font.GothamMedium,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 37
			}, row)

			local goBtn = make("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -6, 0.5, 0),
				Size = UDim2.fromOffset(48, 20),
				BackgroundColor3 = Color3.fromRGB(45, 45, 62),
				BorderSizePixel = 0,
				Text = L("Go"),
				TextColor3 = WHITE,
				Font = Enum.Font.GothamBold,
				TextSize = 9,
				ZIndex = 37
			}, row)
			make("UICorner", { CornerRadius = UDim.new(0, 5) }, goBtn)
			goBtn.Activated:Connect(function()
				selectTabAndFeature(m.feat)
				sBox.Text = ""
				refreshSearchView()
			end)

			if m.feat.action then
				local actBtn = make("TextButton", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -58, 0.5, 0),
					Size = UDim2.fromOffset(46, 20),
					BackgroundColor3 = Color3.fromRGB(32, 32, 44),
					BorderSizePixel = 0,
					Text = L("Run"),
					TextColor3 = WHITE,
					Font = Enum.Font.GothamBold,
					TextSize = 9,
					ZIndex = 37
				}, row)
				make("UICorner", { CornerRadius = UDim.new(0, 5) }, actBtn)
				actBtn.Activated:Connect(function()
					pcall(m.feat.action)
					refreshSearchView()
				end)
			end
		end
	end

	sBox:GetPropertyChangedSignal("Text"):Connect(function()
		if alive then refreshSearchView() end
	end)

	clearBtn.Activated:Connect(function()
		sBox.Text = ""
		refreshSearchView()
	end)

	task.spawn(function()
		while alive do
			pcall(refreshSearchView)
			task.wait(0.35)
		end
	end)
end

-- Player Tab Controls
addTog(PlayerTab, "Player", "fly", "Fly", "Fly", "Smooth directional flight", false, function(v) if not v then stopFly() end end)
addSld(PlayerTab, "Player", "flySpeed", "Fly Speed", "FlySpeed", "Flight movement speed", 15, 300, 60, 5)
addSld(PlayerTab, "Player", "walkSpeed", "WalkSpeed", "WalkSpeed", "Character walking speed", 16, 250, 16, 1, function(v)
	local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h then h.WalkSpeed = v end
end)
addSld(PlayerTab, "Player", "jumpPower", "Jump Power", "JumpPower", "Character jump power", 50, 300, 50, 1, function(v)
	local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h then
		h.UseJumpPower = true
		h.JumpPower = v
	end
end)
addTog(PlayerTab, "Player", "infJump", "Infinity Jump", "InfinityJump", "Jump repeatedly in mid-air", false)
addTog(PlayerTab, "Player", "noclip", "Noclip", "Noclip", "Walk through walls and objects", false, function(v) if not v then restoreCol() end end)

bind(UIS.JumpRequest, function()
	if alive and st.infJump then
		local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
		if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

bind(RunService.Stepped, function()
	if not alive then return end
	if updateAntiStepped then pcall(updateAntiStepped) end
	if st.noclip and LP.Character then
		for _, pt in ipairs(LP.Character:GetDescendants()) do
			if pt:IsA("BasePart") and pt.CanCollide then pt.CanCollide = false end
		end
	end
end)

bind(RunService.Heartbeat, function()
	if alive and updateAntiHeartbeat then pcall(updateAntiHeartbeat) end
end)

bind(LP.CharacterAdded, function(c)
	bindCharGrab(c)
	local h = c:WaitForChild("Humanoid", 5)
	if h then h.WalkSpeed, h.UseJumpPower, h.JumpPower = st.walkSpeed, true, st.jumpPower end
	if st.spectate and updateSpectate then task.defer(updateSpectate) end
end)

-- Settings & Config System (with 5-language support)
addDrp(SettingsTab, "Settings", "language", "Language", "Language", "Switches all menu labels to selected language", {
	"English", "Русский", "中文", "한국어", "العربية"
}, "English", function(lang)
	st.language = lang
	refreshUI()
end)

addTog(SettingsTab, "Settings", "notifications", "Script Notifications", "ScriptNotifications", "Enables popup notifications", true)
addTog(SettingsTab, "Settings", "showComments", "Show Comments On Functions", "ShowComments", "Shows descriptions under functions", false, refreshUI)

local cfgFolder, memCfgs = "ProHub_FTAP", {}
local hasW, hasR, hasIf, hasDel, hasLs =
	type(writefile) == "function",
	type(readfile) == "function",
	type(isfile) == "function",
	type(delfile) == "function",
	type(listfiles) == "function"

local function ensureDir()
	if type(makefolder) == "function" and type(isfolder) == "function" then
		pcall(function() if not isfolder(cfgFolder) then makefolder(cfgFolder) end end)
	end
end
ensureDir()

local function cleanN(s)
	return type(s) == "string" and (s:gsub('[\\/:*?"<>|%.]', ""):match("^%s*(.-)%s*$") or "") or ""
end

local function wJson(fn, t)
	local ok, enc = pcall(function() return HttpService:JSONEncode(t) end)
	if not ok then return false end
	memCfgs[fn] = enc
	if hasW then
		ensureDir()
		pcall(function() writefile(cfgFolder .. "/" .. fn .. ".json", enc) end)
	end
	return true
end

local function rJson(fn)
	local raw = memCfgs[fn]
	if not raw and hasR and hasIf then
		local p = cfgFolder .. "/" .. fn .. ".json"
		local ok, ex = pcall(isfile, p)
		if ok and ex then
			local rOk, txt = pcall(readfile, p)
			if rOk then raw, memCfgs[fn] = txt, txt end
		end
	end
	if not raw then return nil end
	local ok, dec = pcall(function() return HttpService:JSONDecode(raw) end)
	return (ok and type(dec) == "table") and dec or nil
end

local function listCfgs()
	local out, seen = {}, {}
	local function add(n)
		local s = cleanN(n)
		if s ~= "" and not seen[s] then seen[s] = true table.insert(out, s) end
	end
	if hasLs then
		ensureDir()
		local ok, fs = pcall(listfiles, cfgFolder)
		if ok and type(fs) == "table" then
			for _, f in ipairs(fs) do
				local b = tostring(f):match("([^/\\]+)%.json$")
				if b and b:sub(1, 4) == "cfg_" then add(b:sub(5)) end
			end
		end
	end
	for k in pairs(memCfgs) do
		if k:sub(1, 4) == "cfg_" then add(k:sub(5)) end
	end
	if #out == 0 then table.insert(out, "default") end
	table.sort(out)
	return out
end

local meta = rJson("_meta") or { auto = false, sel = "default" }
local selCfg = cleanN(meta.sel)
if selCfg == "" then selCfg = "default" end
local autoLoad = meta.auto == true

local function saveMeta() wJson("_meta", { auto = autoLoad, sel = selCfg }) end
local CfgDrop

local function applyCfg(name, isAuto)
	local t = cleanN(name)
	if t == "" then return end
	local data = rJson("cfg_" .. t)
	if not data then
		if not isAuto then notify("Config not found: " .. t) end
		return
	end
	syncVis = true
	for k, c in pairs(cfgControls) do
		local v = data[k]
		if v ~= nil and ((c.kind == "bool" and type(v) == "boolean") or (c.kind == "num" and type(v) == "number") or (c.kind == "str" and type(v) == "string") or (c.kind == "col" and type(v) == "table" and type(v.r) == "number")) then
			c.set(v)
		end
	end
	syncVis = false
	refreshUI()
	selCfg = t
	saveMeta()
	notify((isAuto and "Auto-loaded config: " or "Loaded config: ") .. t)
end

reg(SettingsTab:Input({
	Title = "Config Name",
	Placeholder = "default",
	Callback = function(txt)
		local t = cleanN(txt)
		if t ~= "" then selCfg = t end
	end
}), "Config Name", "Enter config name", "ConfigName")

CfgDrop = addDrp(SettingsTab, "Settings", nil, "Select Config", "SelectConfig", "Choose existing config", listCfgs(), selCfg, function(v)
	local t = cleanN(v)
	if t ~= "" then selCfg = t saveMeta() end
end)

local function refDrop()
	local l = listCfgs()
	pcall(function() if CfgDrop.Refresh then CfgDrop:Refresh(l) end end)
end

addBtn(SettingsTab, "Settings", "Save Config", "SaveConfig", "Saves current settings", function()
	local t = cleanN(selCfg)
	if t == "" then t = "default" end
	selCfg = t
	local snap = {}
	for k, c in pairs(cfgControls) do snap[k] = c.get() end
	if wJson("cfg_" .. t, snap) then
		saveMeta()
		refDrop()
		notify("Saved config: " .. t)
	end
end)

addBtn(SettingsTab, "Settings", "Load Config", "LoadConfig", "Loads selected config", function()
	applyCfg(selCfg, false)
end)

addBtn(SettingsTab, "Settings", "Delete Config", "DeleteConfig", "Deletes selected config", function()
	local t = cleanN(selCfg)
	if t == "" then return end
	memCfgs["cfg_" .. t] = nil
	if hasDel and hasIf then
		pcall(function()
			local p = cfgFolder .. "/cfg_" .. t .. ".json"
			if isfile(p) then delfile(p) end
		end)
	end
	selCfg = listCfgs()[1] or "default"
	saveMeta()
	refDrop()
	notify("Deleted config: " .. t)
end)

addBtn(SettingsTab, "Settings", "Refresh Configs", "RefreshConfigs", "Updates config list", function()
	refDrop()
	notify("Configs refreshed")
end)

addTog(SettingsTab, "Settings", nil, "Auto Load Config", "AutoLoadConfig", "Auto-loads config on startup", autoLoad, function(v)
	autoLoad = v
	saveMeta()
end, true)

if autoLoad then task.defer(function() applyCfg(selCfg, true) end) end

-- Telemetry Updater
local univId = nil
task.spawn(function()
	while alive do
		if not univId then
			local ok, raw = pcall(function() return game:HttpGet("https://apis.roblox.com/universes/v1/places/" .. tostring(PLACE_ID) .. "/universe") end)
			if ok and type(raw) == "string" then
				local dOk, dec = pcall(function() return HttpService:JSONDecode(raw) end)
				if dOk and type(dec) == "table" and type(dec.universeId) == "number" then univId = dec.universeId end
			end
			if not univId and game.GameId and game.GameId > 0 then univId = game.GameId end
		end
		if univId and univId > 0 then
			local ok, raw = pcall(function() return game:HttpGet("https://games.roblox.com/v1/games?universeIds=" .. tostring(univId)) end)
			if ok and type(raw) == "string" then
				local dOk, dec = pcall(function() return HttpService:JSONDecode(raw) end)
				if dOk and type(dec) == "table" and dec.data and dec.data[1] and type(dec.data[1].playing) == "number" then
					lastOnline = tostring(dec.data[1].playing)
				end
			end
		else
			lastOnline = tostring(#Players:GetPlayers())
		end
		pcall(function() PlaceInfo:SetDesc("FTAP Online: " .. lastOnline) end)
		task.wait(10)
	end
end)

local frames, elapsed = 0, 0
bind(RunService.RenderStepped, function(dt)
	if not alive then return end
	pcall(updateVisuals)
	if st.freezeGraphics then pcall(updateFreezeGraphics) end
	if st.customPallet then pcall(updateCustomPallet) end
	if st.winterWallpaper then pcall(updateWinterWallpaper, dt) end
	if st.winterMap then pcall(updateWinterMap) end
	if st.shaders then pcall(updateShaders) end
	if st.rain then pcall(updateRain) end
	if st.pinMenuBar then pcall(updatePinMenuBar) end
	if st.spectate then pcall(updateSpectate) end
	if st.thirdPerson then pcall(updateThirdPerson) end
	pcall(updateFly)
	if updateDildo then pcall(updateDildo, dt) end

	local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h then
		if st.walkSpeed ~= 16 and h.WalkSpeed ~= st.walkSpeed then h.WalkSpeed = st.walkSpeed end
		if st.jumpPower ~= 50 then
			h.UseJumpPower = true
			if h.JumpPower ~= st.jumpPower then h.JumpPower = st.jumpPower end
		end
	end

	frames += 1
	elapsed += dt
	if elapsed >= 0.5 then
		local fps = math.floor(frames / elapsed + 0.5)
		local ok, pV = pcall(function() return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
		local ping = (ok and pV) or math.floor(LP:GetNetworkPing() * 1000)
		local curClock = os.date("%H:%M")
		frames, elapsed = 0, 0
		pcall(function()
			ExecutorInfo:SetDesc("Executor: " .. execName)
			PlayerInfo:SetDesc(string.format("Account Age: %d days", LP.AccountAge))
			PlaceInfo:SetDesc("FTAP Online: " .. lastOnline)
			ServerInfo:SetDesc(string.format("Online: %d/%d", #Players:GetPlayers(), Players.MaxPlayers))
			PingInfo:SetDesc(string.format("Ping: %d ms", ping))
			FpsInfo:SetDesc(string.format("FPS: %d", fps))
			TimeInfo:SetDesc(curClock)
		end)
	end
end)

if getgenv then
	getgenv().ProHubCleanup = function()
		alive = false
		stopFly()
		if stopPowerFling then stopPowerFling() end
		if stopDildo then stopDildo() end
		if stopGrabTrail then stopGrabTrail() end
		if stopCustomPallet then stopCustomPallet() end
		if stopFreezeGraphics then stopFreezeGraphics() end
		if stopCoinChanger then stopCoinChanger() end
		if stopSpectate then stopSpectate() end
		if stopPinMenuBar then stopPinMenuBar() end
		if stopWinterWallpaper then stopWinterWallpaper() end
		if stopWinterMap then stopWinterMap() end
		if stopShaders then stopShaders() end
		if stopRain then stopRain() end
		if stopThirdPerson then stopThirdPerson() end
		if stopAllAnti then stopAllAnti() end
		if st.fpsBoost then setFpsBoost(false) end
		clearAura()
		clearTint()
		restoreNicks()
		restoreCol()
		if st.fullbright then setFullbright(false) end
		if st.noFog then setNoFog(false) end
		if st.customFov then setCustomFov(false) end
		for _, c in ipairs(conns) do if c.Connected then c:Disconnect() end end
		if EspGui and EspGui.Parent then EspGui:Destroy() end
		for _, r in ipairs({ hudParent, CoreGui, LP:FindFirstChild("PlayerGui") }) do
			if r then
				local sGui = r:FindFirstChild("ProHubSearchOverlay")
				if sGui then sGui:Destroy() end
			end
		end
		pcall(function() Window:Destroy() end)
	end
end
