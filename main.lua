local tbl_cat, tbl_add = table.concat, table.insert
local strf, str_cat = string.format, function(sep, ...) return tbl_cat({...}, sep or ' ') end
local str_find, str_match, str_sub = string.find, string.match, string.sub

local src = arg[1]
local inp = io.stdin:read("*a")

if #inp < 1 then
    print("Input is missing")
end
if #src < 1 then
    print("Structural Expression is missing")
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
    elseif str_find(com, "[dp=]") then
        tbl_add(cmds, com)
        running = false
    else
        error("Attempted to register unknown command: " .. com)
    end
end

local function eat()
    while str_match(src:sub(i,i), '%s') do
        i = i + 1
    end
    local com = str_match(src:sub(i,i), "([xygvaicdp=])")
    if not com then
        error("Unexpected symbol found at position: " .. i)
    else
        if i < #src and com ~= "d" and com ~= "p" and com ~= "=" then
            if not delimiter then delimiter = src:sub(i+1,i+1)
            elseif src:sub(i+1,i+1) ~= delimiter then
                error(str_cat(' ', "Inconsistent delimiter at:", i, "expected:", delimiter, "but got:",src:sub(i+1,i+1)))
            end
            i = i + 2
            add_com(com, capture_arg(i, delimiter))
            if i > #src then error("Command " .. com .. " is missing arguements or is cut short") end
        elseif com == "d" or com == "p" or com == "=" then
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

for _,item in ipairs(cmds) do
    print(item)
end
