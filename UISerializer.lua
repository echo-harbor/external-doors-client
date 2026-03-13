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
	elseif t == "Rect" then
		return Rect.new(value.x0, value.y0, value.x1, value.y1)
	elseif t == "Enum" then
		return Enum[value.enum][value.value]
	elseif t == "Font" then
		return Font.new(value.family, Enum.FontWeight[value.weight], Enum.FontStyle[value.style])
	end
	return value
end

local PROPS = {
	"Size", "Position", "AnchorPoint", "AutomaticSize", "SizeConstraint",
	"BackgroundColor3", "BackgroundTransparency", "BorderSizePixel", "BorderColor3",
	"ClipsDescendants", "Visible", "ZIndex", "LayoutOrder", "Rotation",
	"Text", "TextColor3", "TextSize", "TextWrapped", "TextXAlignment",
	"TextYAlignment", "TextTransparency", "RichText", "FontFace",
	"Image", "ImageColor3", "ImageTransparency", "ScaleType", "SliceCenter",
	"CanvasSize", "ScrollBarThickness", "ScrollingDirection",
	"Color", "Thickness", "LineJoinMode", "ApplyStrokeMode",
	"PaddingTop", "PaddingBottom", "PaddingLeft", "PaddingRight",
	"CornerRadius", "Rotation", "Offset",
	"Style",
}

function UISerializer.serialize(instance)
	local data = {
		ClassName = instance.ClassName,
		Name = instance.Name,
		Properties = {},
		Children = {}
	}

	for _, prop in ipairs(PROPS) do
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
			warn("UISerializer: Failed to set " .. prop .. " — " .. tostring(err))
		end
	end

	for _, childData in ipairs(data.Children) do
		UISerializer.load(childData, instance)
	end

	instance.Parent = parent
	return instance
end

return UISerializer
