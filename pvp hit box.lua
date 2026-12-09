local Players = game:GetService("Players")

return function(opts)
	opts = type(opts) == "table" and opts or {}

	local HITBOX_SIZE = opts.size or Vector3.new(50, 50, 50)
	local SHOW_VISUAL = opts.showVisual ~= false
	local excluded = { ["player1"] = true }

	local function addExcluded(v)
		if type(v) == "string" and v ~= "" then
			excluded[v:lower()] = true
		elseif type(v) == "table" then
			for _, name in ipairs(v) do
				if type(name) == "string" and name ~= "" then
					excluded[name:lower()] = true
				end
			end
		end
	end

	addExcluded(opts.skip or opts.exclude or opts.player)

	local function apply(player, char)
		if not char then return end
		local root = char:WaitForChild("HumanoidRootPart", 5)
		if not root then return end

		if excluded[player.Name:lower()] then
			root.Size = Vector3.new(2, 2, 1)
			root.Transparency = 1
			return
		end

		local function setRoot()
			if not root or not root.Parent then return end
			root.Size = HITBOX_SIZE
			root.CanCollide = false
			if SHOW_VISUAL then
				root.Transparency = 0.75
				root.Color = Color3.fromRGB(255, 90, 90)
				root.Material = Enum.Material.Neon
			end
		end

		setRoot()
		root:GetPropertyChangedSignal("Size"):Connect(function()
			if root.Parent and root.Size ~= HITBOX_SIZE then
				root.Size = HITBOX_SIZE
			end
		end)
	end

	local function hook(player)
		if player.Character then task.spawn(apply, player, player.Character) end
		player.CharacterAdded:Connect(function(char)
			apply(player, char)
		end)
	end

	for _, p in ipairs(Players:GetPlayers()) do hook(p) end
	Players.PlayerAdded:Connect(hook)
end
