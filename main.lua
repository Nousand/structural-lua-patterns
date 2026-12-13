local src = arg[1]
local inp = io.stdin:read("*a")

if #inp < 1 then
    print("Input is missing")
elseif #src < 1 then
    print("Structural Expression is missing")
end

-- Parse

local function capture_arg(ii, delim)
    local i = ii
    local was_escape = false
    while i <= #src and (was_escape or not (string.find(src[i],'/'))) do
        was_escape = (src[i] == '\\' and not was_escape)
        i = i + 1
    end
    -- if i is eq then we return one 
    -- i has to be atleast one bigger
    -- //  /a/
    --  ^    ^
    return i, (i > ii) and string.sub(ii, i-1) or ""
end

local cmds = {}
local delimiter = nil
local i = 1
local terminal = false
while i <= #src do
    -- local _, _, com = string.find(src, delimiter and ("([xcgyv])" .. delimiter) or "([xcgyv])", i)
    local start, _, com = string.find(src, "([xcgyv])", i)
    if not start then 
        if string.find(src, "%S", i) then print("the source command is malformed: invalid trailing commands")
        else break end
    else
        if not delimiter then delimiter = src[start+1] end
        i = start+2
        local pos, targ
        if com == "x" or com ==  then
            -- x/pattern/
            pos, targ = capture_arg(i, delimiter)
            table.insert(cmds, com)
            table.insert(cmds, targ)
        elseif com == "c" then

        else
            print("Command " .. com .. " is not handled during parsing")
        end
        
        i = pos+1
        if pos > #src then print("Command " .. com .. " is missing arguements or is cut short")end
    end

    i = i + 1
end
