-- Formatage des grands nombres : 1500 -> "1.5k", 2000000 -> "2.0M"
local Format = {}

function Format.abreger(n: number): string
	if n >= 1_000_000_000 then
		return string.format("%.1fB", n / 1_000_000_000)
	elseif n >= 1_000_000 then
		return string.format("%.1fM", n / 1_000_000)
	elseif n >= 1_000 then
		return string.format("%.1fk", n / 1_000)
	end
	return tostring(math.floor(n))
end

return Format
