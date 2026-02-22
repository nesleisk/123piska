local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game.ReplicatedStorage
local Players = game.Players
local Workspace = game.Workspace

local plantRemoteEvent = ReplicatedStorage.GameEvents.Plant_RE
local tool = script.Parent
local localPlayer = Players.LocalPlayer

local isEquipped = false
local canPlant = true

tool.Equipped:Connect(function()
	isEquipped = true
end)

tool.Unequipped:Connect(function()
	isEquipped = false
end)

if UserInputService.TouchEnabled then
	local currentCamera = Workspace.CurrentCamera
	local notificationModule = require(ReplicatedStorage.Modules.Notification)

	local function onTouchTap(touchPosition, gameProcessedEvent)
		if gameProcessedEvent then
			return
		end

		local cameraRay = currentCamera:ViewportPointToRay(touchPosition.X, touchPosition.Y)
		local worldRay = Ray.new(cameraRay.Origin, cameraRay.Direction * 500)
		local hitPart, hitPosition = Workspace:FindPartOnRay(worldRay)

		if hitPart and hitPart.Name:find"Can_Plant" then
			local plotModel = hitPart.Parent.Parent -- Assuming Target -> PlotPart -> PlotModel
			local plotOwner = plotModel.Data.Owner.Value

			if plotOwner == localPlayer.Name then
				if isEquipped and tool:GetAttribute("Quantity") >= 1 and canPlant then
					canPlant = false
					for _, clickPoint in pairs(Workspace.Click_Points:GetChildren()) do
						clickPoint:Destroy()
					end
					plantRemoteEvent:FireServer(hitPosition, tool:GetAttribute("Seed"), hitPart.Name)
					task.wait()
					canPlant = true
				end
			elseif isEquipped then
				notificationModule:CreateNotification("This isn't your plot!")
			end
		end
	end

	UserInputService.TouchTapInWorld:Connect(onTouchTap)
else
	local mouse = localPlayer:GetMouse()
	local notificationModule = require(ReplicatedStorage.Modules.Notification)

	mouse.Button1Down:Connect(function()
		local targetPart = mouse.Target
		if targetPart and targetPart.Name:find"Can_Plant" and isEquipped and tool:GetAttribute("Quantity") >= 1 and canPlant then
			canPlant = false
			local plotModel = targetPart.Parent.Parent -- Assuming Target -> PlotPart -> PlotModel
			local plotOwner = plotModel.Data.Owner.Value

			if plotOwner == localPlayer.Name then
				for _, clickPoint in pairs(Workspace.Click_Points:GetChildren()) do
					clickPoint:Destroy()
				end
				plantRemoteEvent:FireServer(mouse.Hit.Position, tool:GetAttribute("Seed"), targetPart.Name)
			else
				notificationModule:CreateNotification("This isn't your plot!")
			end

			task.wait()
			canPlant = true
		end
	end)
end