local uv = require("luv")

local _inconsistent_state = false

function PackFile(fp)
	local raw_selectors = string.gsub(fp, ".gml", "")
	local packed_fp = ""
	for obj in string.gmatch(raw_selectors, "([^/]+)") do
		packed_fp = packed_fp .. obj .. "_"
	end
	packed_fp = string.sub(packed_fp, 1, -2) .. ".gml"

	print(fp .. " -> " .. packed_fp)

	local res = uv.fs_rename(fp, packed_fp)

	if not res then
		_inconsistent_state = true
		print("ERROR:" .. fp .. " -> " .. packed_fp)
		print(inspect(res))
		return
	end
	print("SUCCESS:" .. fp .. " -> " .. packed_fp)
end

function RemoveDir(path)
	local result = uv.fs_scandir(path)

	if not result then
		print(result)
		return
	end

	while true do
		local subdir, type = uv.fs_scandir_next(result)
		if subdir == nil then
			break
		end

		if type == "directory" then
			RemoveDir(path .. "/" .. subdir)
		elseif type == "file" then
			print("WARNING: directory " .. path .. " not fully hollowed out")
		end
	end

	local res = uv.fs_rmdir(path)

	if not res then
		print(res)
		return
	end

	print("remove directory:" .. path)
end

function PackDir(path)
	local result = uv.fs_scandir(path)

	if not result then
		print(result)
		return
	end

	while true do
		local subdir, type = uv.fs_scandir_next(result)
		if subdir == nil then
			break
		end

		if type == "directory" then
			PackDir(path .. "/" .. subdir)
		elseif type == "file" then
			PackFile(path .. "/" .. subdir)
		end
	end
end

PackDir("gml")
RemoveDir("gml")
uv.run()
