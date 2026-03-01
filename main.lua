#!/usr/bin/lua

local markdown = require 'markdown.markdown'

local EXTENSION = '%.(%w+)$'

local BOLD = '\x1b[;1m'
local GREEN = '\x1b[;32m'
local YELLOW = '\x1b[;33m'
local BLUE = '\x1b[;34m'
local RESET = '\x1b[m'

local function basedir(path)
    return string.match(path, '^%w-/')
end

local function dirname(path)
    return string.match(path, '^.*/+')
end

local function filename(path)
    return string.match(path, '[^/]+$')
end

local function read(path)
    local file = io.open(path, 'r')
    if file == nil then os.exit(67) end

    local text =
    file:read('*a')
    file:close()

    return text
end

local function write(text, path)
    os.execute('mkdir -p ' .. dirname(path))

    local file = io.open(path, 'w')
    if file == nil then os.exit(69) end

    file:write(text)
    file:close()
end

local function copy(from, to)
    write(read(from), to)
end

local function scan(dir)
    for entry in io.popen('ls -1AprX ' .. dir):lines() do
        if string.sub(entry, 1, 1) == '.' then goto skip end

        if string.sub(entry, -1, -1) == '/' then
            -- io.write(BLUE .. dirname(dir..entry))
            -- io.write(RESET .. '\n')

            scan(dir..entry)
            goto next
        end

        local static = string.sub(dir..entry, 1+#(basedir(dir..entry) or {}))
        local ext = string.match(static, EXTENSION)

        local from = dir..entry
        local to = 'dist/'..static

        if ext == 'html' then
            io.write(BLUE .. dirname(from) .. BOLD .. filename(from))
            io.write(RESET .. ' -> ')
            io.write(YELLOW .. dirname(to) .. BOLD .. filename(to))
            io.write(RESET .. '\n')

            copy(from, to)
            goto next
        end

        if ext == 'md' then
            to = string.gsub(to, EXTENSION, '.html')

            io.write(BLUE .. dirname(from) .. BOLD .. filename(from))
            io.write(RESET .. ' -> ')
            io.write(GREEN .. dirname(to) .. BOLD .. filename(to))
            io.write(RESET .. '\n')

            local text = read(from)
            local html = markdown(text)
            write(html, to)
            goto next
        end

        ::skip::
        ::next::
    end
end

scan('public/')
