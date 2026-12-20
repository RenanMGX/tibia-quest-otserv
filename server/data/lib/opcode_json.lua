-- Helper compartilhado de JSON e ExtendedOpcode com chunking (ISO-8859-1 <-> UTF-8)
-- Codificacao do arquivo: ISO-8859-1 (acentuacao preservada)
-- Codificacao do arquivo: ISO-8859-1 (acentuacao preservada)
OpcodeJson = OpcodeJson or {
	chunkSeq = 0,
	chunkSize = 3800
}

function OpcodeJson.escape(str)
	str = tostring(str or "")
	local out = {}
	for i = 1, #str do
		local b = str:byte(i)
		if b == 92 then
			out[#out + 1] = "\\\\"
		elseif b == 34 then
			out[#out + 1] = '\\"'
		elseif b == 10 then
			out[#out + 1] = "\\n"
		elseif b == 13 then
			out[#out + 1] = "\\r"
		elseif b == 9 then
			out[#out + 1] = "\\t"
		elseif b >= 128 then
			out[#out + 1] = string.format("\\u%04x", b)
		elseif b >= 32 then
			out[#out + 1] = string.char(b)
		end
	end
	return '"' .. table.concat(out) .. '"'
end

function OpcodeJson.encode(val)
	local t = type(val)
	if t == "nil" then
		return "null"
	elseif t == "boolean" then
		return val and "true" or "false"
	elseif t == "number" then
		if val ~= val or val == math.huge or val == -math.huge then
			return "0"
		end
		if math.floor(val) == val then
			return string.format("%.0f", val)
		end
		return tostring(val)
	elseif t == "string" then
		return OpcodeJson.escape(val)
	elseif t == "table" then
		local isArray = true
		local maxIdx = 0
		for k, _ in pairs(val) do
			if type(k) ~= "number" or k < 1 or math.floor(k) ~= k then
				isArray = false
				break
			end
			if k > maxIdx then
				maxIdx = k
			end
		end
		local parts = {}
		if isArray and maxIdx == #val then
			for i = 1, #val do
				parts[i] = OpcodeJson.encode(val[i])
			end
			return "[" .. table.concat(parts, ",") .. "]"
		else
			for k, v in pairs(val) do
				if v ~= nil then
					parts[#parts + 1] = OpcodeJson.escape(tostring(k)) .. ":" .. OpcodeJson.encode(v)
				end
			end
			return "{" .. table.concat(parts, ",") .. "}"
		end
	end
	return "null"
end

function OpcodeJson.utf8ToLatin1(str)
	if type(str) ~= "string" then
		return ""
	end
	local out = {}
	local i = 1
	local len = #str
	while i <= len do
		local b = str:byte(i)
		if b < 128 then
			out[#out + 1] = string.char(b)
		elseif (b == 194 or b == 195) and i + 1 <= len then
			local b2 = str:byte(i + 1)
			if b2 >= 128 and b2 <= 191 then
				local cp = (b - 192) * 64 + (b2 - 128)
				out[#out + 1] = string.char(cp)
				i = i + 1
			else
				out[#out + 1] = string.char(b)
			end
		elseif b >= 224 and b <= 239 and i + 2 <= len then
			local b2, b3 = str:byte(i + 1), str:byte(i + 2)
			if b2 >= 128 and b2 <= 191 and b3 >= 128 and b3 <= 191 then
				i = i + 2
			else
				out[#out + 1] = string.char(b)
			end
		elseif b >= 240 and b <= 244 and i + 3 <= len then
			local b2, b3, b4 = str:byte(i + 1), str:byte(i + 2), str:byte(i + 3)
			if b2 >= 128 and b2 <= 191 and b3 >= 128 and b3 <= 191 and b4 >= 128 and b4 <= 191 then
				i = i + 3
			else
				out[#out + 1] = string.char(b)
			end
		else
			out[#out + 1] = string.char(b)
		end
		i = i + 1
	end
	return table.concat(out)
end

function OpcodeJson.decodeFlat(str)
	local obj = {}
	if type(str) ~= "string" then
		return obj
	end
	for k, v in str:gmatch('"([^"]+)"%s*:%s*"([^"]*)"') do
		local unescaped = v:gsub('\\"', '"'):gsub('\\\\', '\\'):gsub('\\n', '\n'):gsub('\\r', '\r'):gsub('\\t', '\t')
		obj[k] = OpcodeJson.utf8ToLatin1(unescaped)
	end
	for k, v in str:gmatch('"([^"]+)"%s*:%s*(-?%d+%.?%d*)') do
		if obj[k] == nil then
			obj[k] = tonumber(v)
		end
	end
	for k in str:gmatch('"([^"]+)"%s*:%s*true') do
		if obj[k] == nil then
			obj[k] = true
		end
	end
	for k in str:gmatch('"([^"]+)"%s*:%s*false') do
		if obj[k] == nil then
			obj[k] = false
		end
	end
	return obj
end

function OpcodeJson.send(player, opcode, tbl)
	if not player or not player:isPlayer() or not player.sendExtendedOpcode then
		return false
	end
	local payload = OpcodeJson.encode(tbl)
	local chunkSize = OpcodeJson.chunkSize
	if #payload <= chunkSize then
		return player:sendExtendedOpcode(opcode, payload)
	end

	OpcodeJson.chunkSeq = (OpcodeJson.chunkSeq % 1000000) + 1
	local seq = OpcodeJson.chunkSeq
	local total = math.ceil(#payload / chunkSize)
	for idx = 1, total do
		local s = (idx - 1) * chunkSize + 1
		local e = math.min(idx * chunkSize, #payload)
		local frame = string.format("C|%d|%d|%d|%s", seq, idx, total, payload:sub(s, e))
		if not player:sendExtendedOpcode(opcode, frame) then
			return false
		end
	end
	return true
end

function OpcodeJson.getClientId(itemId)
	local it = ItemType(itemId)
	if it and it:getId() > 0 then
		local cid = it:getClientId()
		if cid and cid > 0 then
			return cid
		end
	end
	return itemId
end
