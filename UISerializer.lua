local UISerializer = {}

local function serializeValue(value)
	local t = typeof(value)
	if t == "UDim2" then
		return { _type = "UDim2", x = {value.X.Scale, value.X.Offset}, y = {value.Y.Scale, value.Y.Offset} }
	elseif t == "UDim" then
		return { _type = "UDim", scale = value.Scale, offset = value.Offset }
	elseif t == "Color3" then
		return { _type = "Color3", r = value.R, g = value.G, b = value.B }
	elseif t == "Vector2" then
		return { _type = "Vector2", x = value.X, y = value.Y }
	elseif t == "Rect" then
		return { _type = "Rect", x0 = value.Min.X, y0 = value.Min.Y, x1 = value.Max.X, y1 = value.Max.Y }
	elseif t == "EnumItem" then
		return { _type = "Enum", enum = tostring(value.EnumType), value = value.Name }
	elseif t == "Font" then
		return { _type = "Font", family = value.Family, weight = value.Weight.Name, style = value.Style.Name }
	elseif t == "ColorSequence" then
		local keypoints = {}
		for _, kp in ipairs(value.Keypoints) do
			table.insert(keypoints, { time = kp.Time, r = kp.Value.R, g = kp.Value.G, b = kp.Value.B })
		end
		return { _type = "ColorSequence", keypoints = keypoints }
	elseif t == "NumberSequence" then
		local keypoints = {}
		for _, kp in ipairs(value.Keypoints) do
			table.insert(keypoints, { time = kp.Time, value = kp.Value, envelope = kp.Envelope })
		end
		return { _type = "NumberSequence", keypoints = keypoints }
	elseif t == "NumberRange" then
		return { _type = "NumberRange", min = value.Min, max = value.Max }
	elseif t == "Vector3" then
		return { _type = "Vector3", x = value.X, y = value.Y, z = value.Z }
	else
		return value
	end
end

local function deserializeValue(value)
	if type(value) ~= "table" or not value._type then return value end
	local t = value._type
	if t == "UDim2" then
		return UDim2.new(value.x[1], value.x[2], value.y[1], value.y[2])
	elseif t == "UDim" then
		return UDim.new(value.scale, value.offset)
	elseif t == "Color3" then
		return Color3.new(value.r, value.g, value.b)
	elseif t == "Vector2" then
		return Vector2.new(value.x, value.y)
	elseif t == "Vector3" then
		return Vector3.new(value.x, value.y, value.z)
	elseif t == "Rect" then
		return Rect.new(value.x0, value.y0, value.x1, value.y1)
	elseif t == "Enum" then
		return Enum[value.enum][value.value]
	elseif t == "Font" then
		return Font.new(value.family, Enum.FontWeight[value.weight], Enum.FontStyle[value.style])
	elseif t == "ColorSequence" then
		local keypoints = {}
		for _, kp in ipairs(value.keypoints) do
			table.insert(keypoints, ColorSequenceKeypoint.new(kp.time, Color3.new(kp.r, kp.g, kp.b)))
		end
		return ColorSequence.new(keypoints)
	elseif t == "NumberSequence" then
		local keypoints = {}
		for _, kp in ipairs(value.keypoints) do
			table.insert(keypoints, NumberSequenceKeypoint.new(kp.time, kp.value, kp.envelope))
		end
		return NumberSequence.new(keypoints)
	elseif t == "NumberRange" then
		return NumberRange.new(value.min, value.max)
	end
	return value
end

-- Every property for every UI-related ClassName
local CLASS_PROPS = {
	_base = {
		"Size", "Position", "AnchorPoint", "AutomaticSize", "SizeConstraint",
		"BackgroundColor3", "BackgroundTransparency", "BorderSizePixel", "BorderColor3",
		"BorderMode", "ClipsDescendants", "Visible", "ZIndex", "LayoutOrder",
		"Rotation", "Active", "Selectable",
	},
	Frame = { "Style" },
	ScrollingFrame = {
		"CanvasSize", "CanvasPosition", "ScrollBarThickness", "ScrollBarImageColor3",
		"ScrollBarImageTransparency", "ScrollingDirection", "ScrollingEnabled",
		"ElasticBehavior", "HorizontalScrollBarInset", "VerticalScrollBarInset",
	},
	TextLabel = {
		"Text", "TextColor3", "TextSize", "TextWrapped", "TextXAlignment", "TextYAlignment",
		"TextTransparency", "TextStrokeColor3", "TextStrokeTransparency", "RichText",
		"FontFace", "LineHeight", "MaxVisibleGraphemes", "TextTruncate", "TextScaled",
	},
	TextButton = {
		"Text", "TextColor3", "TextSize", "TextWrapped", "TextXAlignment", "TextYAlignment",
		"TextTransparency", "TextStrokeColor3", "TextStrokeTransparency", "RichText",
		"FontFace", "LineHeight", "MaxVisibleGraphemes", "TextTruncate", "TextScaled",
		"AutoButtonColor", "Modal", "Selected", "Style",
	},
	TextBox = {
		"Text", "TextColor3", "TextSize", "TextWrapped", "TextXAlignment", "TextYAlignment",
		"TextTransparency", "TextStrokeColor3", "TextStrokeTransparency", "RichText",
		"FontFace", "LineHeight", "PlaceholderText", "PlaceholderColor3",
		"ClearTextOnFocus", "MultiLine", "TextEditable",
	},
	ImageLabel = {
		"Image", "ImageColor3", "ImageTransparency", "ImageRectOffset", "ImageRectSize",
		"ResampleMode", "ScaleType", "SliceCenter", "SliceScale", "TileSize",
	},
	ImageButton = {
		"Image", "ImageColor3", "ImageTransparency", "ImageRectOffset", "ImageRectSize",
		"ResampleMode", "ScaleType", "SliceCenter", "SliceScale", "TileSize",
		"HoverImage", "PressedImage", "AutoButtonColor", "Modal", "Selected", "Style",
	},
	ViewportFrame = {
		"Ambient", "LightColor", "LightDirection", "CurrentCamera",
	},
	VideoFrame = {
		"Video", "Looped", "Playing", "TimePosition", "Volume",
	},
	UICorner = { "CornerRadius" },
	UIStroke = {
		"Color", "Thickness", "Transparency", "LineJoinMode", "ApplyStrokeMode", "Enabled",
	},
	UIPadding = {
		"PaddingTop", "PaddingBottom", "PaddingLeft", "PaddingRight",
	},
	UIGradient = {
		"Color", "Transparency", "Offset", "Rotation", "Enabled",
	},
	UIListLayout = {
		"FillDirection", "HorizontalAlignment", "VerticalAlignment",
		"SortOrder", "Padding", "Wraps",
	},
	UIGridLayout = {
		"FillDirection", "FillDirectionMaxCells", "HorizontalAlignment", "VerticalAlignment",
		"SortOrder", "StartCorner", "CellPadding", "CellSize",
	},
	UITableLayout = {
		"FillDirection", "HorizontalAlignment", "VerticalAlignment",
		"SortOrder", "Padding", "FillEmptySpaceColumns", "FillEmptySpaceRows", "MajorAxis",
	},
	UIPageLayout = {
		"Animated", "Circular", "EasingDirection", "EasingStyle", "GamepadInputEnabled",
		"Padding", "ScrollWheelInputEnabled", "TouchInputEnabled", "TweenTime",
		"FillDirection", "HorizontalAlignment", "VerticalAlignment", "SortOrder",
	},
	UISizeConstraint = { "MaxSize", "MinSize" },
	UITextSizeConstraint = { "MaxTextSize", "MinTextSize" },
	UIAspectRatioConstraint = { "AspectRatio", "AspectType", "DominantAxis" },
	UIFlexItem = { "FlexMode", "GrowRatio", "ShrinkRatio" },
	UIScale = { "Scale" },
}

local function getPropsForInstance(instance)
	local props = {}
	local seen = {}

	for _, prop in ipairs(CLASS_PROPS._base) do
		if not seen[prop] then
			seen[prop] = true
			table.insert(props, prop)
		end
	end

	local extra = CLASS_PROPS[instance.ClassName]
	if extra then
		for _, prop in ipairs(extra) do
			if not seen[prop] then
				seen[prop] = true
				table.insert(props, prop)
			end
		end
	end

	return props
end

function UISerializer.serialize(instance)
	local data = {
		ClassName = instance.ClassName,
		Name = instance.Name,
		Properties = {},
		Children = {}
	}

	for _, prop in ipairs(getPropsForInstance(instance)) do
		local ok, val = pcall(function() return instance[prop] end)
		if ok and val ~= nil then
			data.Properties[prop] = serializeValue(val)
		end
	end

	for _, child in ipairs(instance:GetChildren()) do
		table.insert(data.Children, UISerializer.serialize(child))
	end

	return data
end

function UISerializer.load(data, parent)
	local ok, instance = pcall(function() return Instance.new(data.ClassName) end)
	if not ok then
		warn("UISerializer: Cannot create ClassName: " .. tostring(data.ClassName))
		return
	end

	instance.Name = data.Name

	for prop, value in pairs(data.Properties) do
		local deserialized = deserializeValue(value)
		local setOk, err = pcall(function() instance[prop] = deserialized end)
		if not setOk then
			warn("UISerializer: Failed to set " .. prop .. ": " .. tostring(err))
		end
	end

	for _, childData in ipairs(data.Children) do
		UISerializer.load(childData, instance)
	end

	instance.Parent = parent
	return instance
end

return UISerializer
