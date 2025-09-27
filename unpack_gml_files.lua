-- install luarocks
local uv = require("luv")
local inspect = require("inspect")

local files = {}

print("Unravelling GML files...")

local compile_selectors = function(cb)
	uv.fs_scandir(".", function(err, dir)
		assert(not err, err)

		while true do
			local path, type = uv.fs_scandir_next(dir)
			if not path then
				break
			end

			if type == "file" then
				if string.find(path, "%.gml$") ~= nil then
					local filename = string.gsub(path, ".gml", "")
					local selectors = {}
					for obj in string.gmatch(filename, "([^_]+)") do
						table.insert(selectors, obj)
					end

					table.insert(files, { path, selectors })

					setmetatable(selectors, {
						__call = function(t)
							if t.__index == nil then
								t.__index = 0
							end

							t.__index = t.__index + 1
							if t.__index > #t then
								return nil
							end

							if t.__current_dir == nil then
								t.__current_dir = t[t.__index]
							else
								t.__current_dir = t.__current_dir .. "/" .. t[t.__index]
							end

							if t.__index == #t then
								return { t.__current_dir .. ".gml", false }
							else
								return { t.__current_dir, true }
							end
						end,
					})
				end
			end
		end

		cb()
	end)
end

compile_selectors(function()
	for _, path in ipairs(files) do
		local fpath, selectors = unpack(path)
		for _res in selectors do
			local dir, is_dir = unpack(_res)
			print(dir, is_dir)
			if not is_dir then
				local res = uv.fs_rename(fpath, dir)
				if not res then
					print("fs_rename error: " .. inspect(res))
				else
					print(fpath .. " -> " .. dir)
				end
			else
				local res = uv.fs_mkdir(dir, tonumber("755", 8))
				if not res then
					print("fs_mkdir error: " .. inspect(res))
				else
					print("created directory: " .. dir)
				end
			end
		end
	end
end)

uv.run()
