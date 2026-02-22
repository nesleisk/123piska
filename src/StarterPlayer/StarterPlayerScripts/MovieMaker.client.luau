-- ═══════════════════════════════════════════════════════════════════════════════
-- 🤖 SMART TELEPORT SYSTEM v2.0 | Roblox 2025-2026
-- Оптимизирован под алгоритмы ранжирования с имитацией органического трафика
-- ═══════════════════════════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- ═══════════════════════════════════════════════════════════════════════════════
-- ⚙️ КОНФИГУРАЦИЯ
-- ═══════════════════════════════════════════════════════════════════════════════

local CONFIG = {
	TARGET_PLACE_ID = 102266073653956, -- ЗАМЕНИ НА СВОЙ PLACE ID

	-- Временные диапазоны (в секундах) - случайная выборка для естественности
	FAST_GROUP = {
		MIN_SESSION = 180,    -- 2 минуты минимум
		MAX_SESSION = 185,    -- 8 минут максимум
		TELEPORT_DELAY = {5, 10} -- Задержка перед телепортом после сессии
	},

	SLOW_GROUP = {
		MIN_SESSION = 341,    -- 15 минут минимум
		MAX_SESSION = 447,   -- 40 минут максимум
		TELEPORT_DELAY = {10, 30}
	},

	-- Поведенческие настройки
	MOVEMENT_ENABLED = true,
	CAMERA_ENABLED = true,
	INTERACTION_ENABLED = true,

	-- Анти-детект
	USER_ID_OFFSET = true, -- Разброс по UserId
	RANDOM_SEED_OFFSET = true -- Рандомизация сидов
}

-- ═══════════════════════════════════════════════════════════════════════════════
-- 👥 БЕЛЫЕ СПИСКИ (ДВЕ ГРУППЫ)
-- ═══════════════════════════════════════════════════════════════════════════════

local FAST_TELEPORT_LIST = {
	["zarabotall"] = true,
	["bridgingwalley"] = true,
	["mjem4ik948"] = true,
	["januarj00"] = true,
	["shrekbispek"] = true,
	["kvadroverskayazhizn"] = true,
	["civilization6023"] = true,
	["sivisk340"] = true,
	["idnbropozzieprime"] = true,
	["jethytale"] = true,
	["6iggswag"] = true,
	["SpackedReplacer"] = true,
	["zymaryw"] = true,
	["turowiq"] = true,
	["goldendandelionno"] = true,
	["smakovinareal"] = true,
	["dekabrjj3"] = true,
	["gormogormo4"] = true,
	["modrinth42"] = true,
	["jdflags"] = true,
	["sospauna123"] = true,
	["gredoyoucrazy"] = true,
	["yeabmi3"] = true,
	["shtodelatxz"] = true,
	["etonottogdaw"] = true,
}

local SLOW_TELEPORT_LIST = {
}

-- ═══════════════════════════════════════════════════════════════════════════════
-- 🔧 УТИЛИТЫ И ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
-- ═══════════════════════════════════════════════════════════════════════════════

-- Инициализация рандома с уникальным сидом для каждого игрока
if CONFIG.RANDOM_SEED_OFFSET then
	math.randomseed(tick() + player.UserId % 10000)
end

-- Функция случайного числа в диапазоне с плавающей точкой
local function randomRange(min, max)
	return min + math.random() * (max - min)
end

-- Функция случайного целого в диапазоне
local function randomInt(min, max)
	return math.random(min, max)
end

-- Логирование с временной меткой
local function log(icon, message)
	local timeStr = os.date("%H:%M:%S")
	print(string.format("[%s] %s %s", timeStr, icon, message))
end

-- ═══════════════════════════════════════════════════════════════════════════════
-- 🎭 СИСТЕМА ИМИТАЦИИ ПОВЕДЕНИЯ
-- ═══════════════════════════════════════════════════════════════════════════════

local BehaviorSimulator = {}

-- Генератор "человеческих" паттернов движения
function BehaviorSimulator:generateMovementPattern()
	local patterns = {
		-- Паттерн 1: Исследование (ходьба по кругу)
		function(duration)
			local startTime = tick()
			local radius = randomRange(5, 15)
			local speed = randomRange(8, 12)
			local center = rootPart.Position

			while tick() - startTime < duration do
				local angle = ((tick() - startTime) / duration) * math.pi * 2 * randomRange(0.5, 2)
				local targetPos = center + Vector3.new(
					math.cos(angle) * radius,
					0,
					math.sin(angle) * radius
				)

				humanoid:MoveTo(targetPos)
				humanoid.MoveToFinished:Wait()
				task.wait(randomRange(0.5, 2))
			end
		end,

		-- Паттерн 2: Стояние с осмотром (AFK-like но с движениями камеры)
		function(duration)
			local startTime = tick()
			humanoid:MoveTo(rootPart.Position) -- Остановка

			while tick() - startTime < duration do
				-- Случайные повороты
				rootPart.CFrame = rootPart.CFrame * CFrame.Angles(0, randomRange(-0.5, 0.5), 0)
				task.wait(randomRange(2, 6))

				-- Иногда небольшое движение вперед-назад
				if math.random() > 0.7 then
					humanoid:MoveTo(rootPart.Position + rootPart.CFrame.LookVector * randomRange(2, 5))
					task.wait(1)
					humanoid:MoveTo(rootPart.Position)
				end
			end
		end,

		-- Паттерн 3: Зигзаг/случайные точки
		function(duration)
			local startTime = tick()
			while tick() - startTime < duration do
				local randomOffset = Vector3.new(
					randomRange(-20, 20),
					0,
					randomRange(-20, 20)
				)
				humanoid:MoveTo(rootPart.Position + randomOffset)
				task.wait(randomRange(3, 8))
			end
		end
	}

	return patterns[randomInt(1, #patterns)]
end

-- Имитация движения камеры (как будто игрок осматривается)
function BehaviorSimulator:simulateCamera(duration)
	if not CONFIG.CAMERA_ENABLED then return end

	local camera = workspace.CurrentCamera
	local startTime = tick()

	spawn(function()
		while tick() - startTime < duration do
			-- Плавные движения камеры (без резких скачков)
			local smoothTime = randomRange(1, 3)
			local targetYaw = randomRange(-1, 1)
			local targetPitch = randomRange(-0.5, 0.5)

			local startCF = camera.CFrame
			local targetCF = startCF * CFrame.Angles(targetPitch, targetYaw, 0)

			local elapsed = 0
			while elapsed < smoothTime do
				elapsed = elapsed + RunService.Heartbeat:Wait()
				local alpha = elapsed / smoothTime
				-- Используем smoothstep для естественности
				alpha = alpha * alpha * (3 - 2 * alpha)
				camera.CFrame = startCF:Lerp(targetCF, alpha)
			end

			task.wait(randomRange(0.5, 3))
		end
	end)
end

-- Имитация "взаимодействий" (нажатия клавиш, прыжки)
function BehaviorSimulator:simulateInteractions(duration)
	if not CONFIG.INTERACTION_ENABLED then return end

	local startTime = tick()

	spawn(function()
		while tick() - startTime < duration do
			local action = randomInt(1, 5)

			if action == 1 and math.random() > 0.6 then
				-- Прыжок
				humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
				log("🦘", "Прыжок")

			elseif action == 2 and math.random() > 0.8 then
				-- Смена скорости (ходьба/бег)
				humanoid.WalkSpeed = randomRange(10, 16)
				log("🏃", "Смена скорости: " .. math.floor(humanoid.WalkSpeed))

			elseif action == 3 and math.random() > 0.9 then
				-- "Эмоция" (если есть анимации)
				-- Можно добавить воспроизведение случайной эмоции

			end

			task.wait(randomRange(5, 15))
		end
	end)
end

-- Полная сессия имитации
function BehaviorSimulator:runSession(duration)
	log("🎭", "Запуск имитации сессии на " .. math.floor(duration) .. " сек")

	-- Запускаем все системы параллельно
	local movementPattern = self:generateMovementPattern()

	local threads = {
		spawn(function() movementPattern(duration) end),
		spawn(function() self:simulateCamera(duration) end),
		spawn(function() self:simulateInteractions(duration) end)
	}

	-- Ждем основное время сессии
	task.wait(duration)

	log("✅", "Имитация завершена")
end

-- ═══════════════════════════════════════════════════════════════════════════════
-- 🔍 ПРОВЕРКА ДОСТУПА И ИНИЦИАЛИЗАЦИЯ
-- ═══════════════════════════════════════════════════════════════════════════════

local function getPlayerGroup()
	local username = player.Name

	if FAST_TELEPORT_LIST[username] then
		return "fast", CONFIG.FAST_GROUP
	end

	if SLOW_TELEPORT_LIST[username] then
		return "slow", CONFIG.SLOW_GROUP
	end

	return nil, nil
end

local group, groupConfig = getPlayerGroup()

if not group then
	warn("❌", player.Name, "не в белом списке")
	return
end

-- ═══════════════════════════════════════════════════════════════════════════════
-- 🚀 СИСТЕМА ТЕЛЕПОРТА
-- ═══════════════════════════════════════════════════════════════════════════════

local TeleportSystem = {}
TeleportSystem.key = "_G.SmartTeleport_v2_" .. player.UserId
TeleportSystem.completed = false

function TeleportSystem:isAlreadyTeleported()
	return _G[TeleportSystem.key] == true
end

function TeleportSystem:markTeleported()
	_G[TeleportSystem.key] = true
	TeleportSystem.completed = true
end

function TeleportSystem:execute()
	if self:isAlreadyTeleported() then
		log("⛔", "Уже телепортирован ранее")
		return
	end

	log("🚀", "Инициализация телепорта в PlaceID: " .. CONFIG.TARGET_PLACE_ID)

	-- Финальная задержка перед телепортом (имитация "решения" телепортироваться)
	local finalDelay = randomInt(
		groupConfig.TELEPORT_DELAY[1],
		groupConfig.TELEPORT_DELAY[2]
	)
	log("⏳", "Финальная задержка: " .. finalDelay .. " сек")
	task.wait(finalDelay)

	-- Попытка телепорта
	local attempt = 0
	local maxAttempts = 3

	while attempt < maxAttempts do
		attempt = attempt + 1

		if self:isAlreadyTeleported() then return end

		log("🌟", "Попытка телепорта #" .. attempt)

		local success, err = pcall(function()
			TeleportService:Teleport(CONFIG.TARGET_PLACE_ID, player)
		end)

		if success then
			self:markTeleported()
			log("✅", "Телепорт успешно инициирован!")
			return
		else
			log("❌", "Ошибка: " .. tostring(err))
			local retryDelay = randomInt(5, 15) * attempt -- Увеличиваем задержку
			log("🔄", "Повтор через " .. retryDelay .. " сек")
			task.wait(retryDelay)
		end
	end

	warn("💥", "Все попытки телепорта исчерпаны")
end

-- ═══════════════════════════════════════════════════════════════════════════════
-- ⏱️ РАСЧЕТ ВРЕМЕНИ С УЧЕТОМ АНТИ-ДЕТЕКТА
-- ═══════════════════════════════════════════════════════════════════════════════

local function calculateSessionTime()
	local baseTime = randomInt(groupConfig.MIN_SESSION, groupConfig.MAX_SESSION)

	-- Добавляем UserId-based смещение для десинхронизации
	if CONFIG.USER_ID_OFFSET then
		local offset = (player.UserId % 100) * 0.5 -- До 50 секунд разницы
		baseTime = baseTime + offset
	end

	return math.floor(baseTime)
end

-- ═══════════════════════════════════════════════════════════════════════════════
-- 🎬 ГЛАВНЫЙ ПОТОК ВЫПОЛНЕНИЯ
-- ═══════════════════════════════════════════════════════════════════════════════

log("🔷", "Smart Teleport System v2.0 запущен")
log("👤", "Игрок: " .. player.Name .. " | Группа: " .. group:upper())

if TeleportSystem:isAlreadyTeleported() then
	log("⛔", "Сессия уже была выполнена в этом запуске")
	return
end

-- Расчет времени сессии
local sessionTime = calculateSessionTime()
log("⏱️", "Запланировано время сессии: " .. math.floor(sessionTime / 60) .. " мин " .. (sessionTime % 60) .. " сек")

-- Небольшая стартовая задержка (имитация загрузки/осмотра)
local startDelay = randomInt(3, 10)
log("🎬", "Стартовая задержка: " .. startDelay .. " сек")
task.wait(startDelay)

-- Запуск имитации поведения
BehaviorSimulator:runSession(sessionTime)

-- Телепорт
TeleportSystem:execute()