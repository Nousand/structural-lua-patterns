#!/usr/bin/env lua
local tbl_cat, tbl_add = table.concat, table.insert
local strf, str_cat = string.format, function(...) return tbl_cat({...}, ' ') end
local str_find, str_match, str_sub, str_gsub, str_gmatch = string.find, string.match, string.sub, string.gsub, string.gmatch

local src = arg[1]
local inp = io.stdin:read("*a")

if #inp < 1 then
    print("Input is missing")
    return
end
if not src or #src < 1 then
    print("Structural Expression is missing")
    return
end

-- Parse
local cmds = {}
local delimiter = nil
local i = 1
local state = "none"
local running = true

local default_cmds = {
    --TODO
}

local function capture_arg(ii, delim)
    local was_escape = false
    while i <= #src and (was_escape or src:sub(i,i) ~= delim) do
        was_escape = (src:sub(i,i) == '\\' and not was_escape)
        i = i + 1
    end
    -- if i is eq then we return one 
    -- i has to be atleast one bigger
    -- //  /a/
    --  ^    ^
    return (i > ii) and str_sub(src, ii, i-1) or ""
end

local function add_com(com, par)
    if str_find(com, "[xygvaic]") then
        tbl_add(cmds, com)
        tbl_add(cmds, (#par == 0) and default_cmds[com] or par)
    elseif str_find(com, "[dp]") then
        tbl_add(cmds, com)
        running = false
    else
        error("Attempted to register unknown command: " .. com)
    end
end

local function eat()
    while i <= #src and str_match(src:sub(i,i), '%s') do
        i = i + 1
    end
    if i > #src then return end
    local com = str_match(src:sub(i,i), "([xygvaicdp])")
    if not com then
        error("Unexpected symbol found at position: " .. i)
    else
        if i < #src and com ~= "d" and com ~= "p" then
            if not delimiter then delimiter = src:sub(i+1,i+1)
            elseif src:sub(i+1,i+1) ~= delimiter then
                error(str_cat(' ', "Inconsistent delimiter at:", i, "expected:", delimiter, "but got:",src:sub(i+1,i+1)))
            end
            i = i + 2
            add_com(com, capture_arg(i, delimiter))
            if i > #src then error("Command " .. com .. " is missing arguements or is cut short") end
        elseif com == "d" or com == "p" then
            add_com(com)
        else
            error("Unexpected symbol found at position: " .. i)
        end
    end
end

while i <= #src and running do
    eat()
    i = i + 1
end
tbl_add(cmds, 'EOC')

--[[
print("parse done")
for _,item in ipairs(cmds) do
    print(item)
end
]]

local dats = {--[[Initial buffer]]{1,#inp}}
local final_output = nil
i = 1
running = true
while i <= #cmds and running do
    local cmd = cmds[i]
    local ntbl = {}
    -- print(cmd)
    if cmd == 'x' then
        -- x/*here is op*/
        local op = cmds[i+1]
        for j = 1, #dats do
            local x, y = dats[j][1], dats[j][2]
            local buff = str_sub(inp, x, y)
            local s, e, _ = str_find(buff, op)
            while s do
                -- print(s, e)
                ntbl[#ntbl+1] = {x-1+s, x-1+e}
                local next_i = (e >= s) and e+1 or s+1
                s, e, _ = str_find(buff, op, next_i)
            end
        end
        i = i + 2
    elseif cmd == 'y' then
        local op = cmds[i+1]
        for j = 1, #dats do
            local x, y = dats[j][1], dats[j][2]
            local buff = str_sub(inp, x, y)
            local s, e, _ = str_find(buff, op)
            local p = 1
            while s do
                -- print(s, e)
                if s > p then
                    ntbl[#ntbl+1] = {x-1+p, x-1+s-1}
                end
                p = e + 1
                local next_i = (e >= s) and e+1 or s+1
                s, e, _ = str_find(buff, op, next_i)
            end
            if p <= #buff then -- Consume trailing string
                ntbl[#ntbl+1] = {x-1+p, x-1+#buff}
            end
        end
        i = i + 2
    elseif cmd == 'g' then
        local op = cmds[i+1]
        for j = 1, #dats do
            local x, y = dats[j][1], dats[j][2]
            local buff = str_sub(inp, x, y)
            local s = str_find(buff, op)
            if s then ntbl[#ntbl+1] = dats[j] end
        end
        i = i + 2
    elseif cmd == 'v' then
        local op = cmds[i+1]
        for j = 1, #dats do
            local x, y = dats[j][1], dats[j][2]
            local buff = str_sub(inp, x, y)
            local s = str_find(buff, op)
            if not s then ntbl[#ntbl+1] = dats[j] end
        end
        i = i + 2
    elseif cmd == 'c' or cmd == 'd' then
        -- d is just c with an empty string
        local op if cmd == 'c' then op = cmds[i+1] else op = '' end
        local first, last = dats[1], dats[#dats]
        local len = #dats*2+1
        local result = {[len]=str_sub(inp, (last and last[2] or 0)+1)} -- adds end first
        for j = #dats, 1, -1 do
            local x, y = dats[j][1], dats[j][2]
            result[j*2] = op
            if j > 1 then
                result[j*2-1] = str_sub(inp, dats[j-1][2]+1, x-1)
            end
        end
        result[1] = str_sub(inp, 1, (first and first[1]-1 or #inp))
        final_output = table.concat(result)
        if cmd == 'c' then i = i + 2 else i = i + 1 end
    elseif cmd == 'p' then
        if final_output then
            io.write(final_output)
            final_output = nil
        else
            for _,v in ipairs(dats) do
                if type(v) == 'table' then print(str_sub(inp, v[1], v[2])) end
            end
        end
        i = i + 1
    else
        if cmd == 'EOC' then break end
        i = i + 1
    end
    dats = ntbl
end

if final_output then io.write(final_output) end

for _,item in ipairs(dats) do
    print(str_cat(item[1], item[2], str_sub(inp, item[1], item[2])))
end
