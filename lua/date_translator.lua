#! /usr/bin/env lua
--
-- date_translator.lua
-- Copyright (C) 2024 tiglog <me@tiglog.com>
--
-- Distributed under terms of the MIT license.
--

-- 日期时间

local function yield_cand(seg, text)
    local cand = Candidate('', seg.start, seg._end, text, '')
    cand.quality = 1
    yield(cand)
end

local M = {}

function M.init(env)
    local config = env.engine.schema.config
    env.name_space = env.name_space:gsub('^*', '')
    M.date = config:get_string(env.name_space .. '/date') or 'date'
    M.time = config:get_string(env.name_space .. '/time') or 'time'
    M.week = config:get_string(env.name_space .. '/week') or 'week'
    M.vers = config:get_string(env.name_space .. '/vers') or 'vers'
    M.datetime = config:get_string(env.name_space .. '/datetime') or 'dtt'
    M.timestamp = config:get_string(env.name_space .. '/timestamp') or 'ts'
end

function M.ts2Date(ts)
    if ts > 0 then
        local date = {}
        date.unix = ts;
        date.year = tonumber(os.date("%Y", ts))
        date.month = tonumber(os.date("%m", ts))
        date.day = tonumber(os.date("%d", ts))
        date.hour = tonumber(os.date("%H", ts))
        date.minute = tonumber(os.date("%M", ts))
        date.second = tonumber(os.date("%S", ts))
        return date
    end
end

function M.func(input, seg, env)
    if (input == M.date) then
        -- 日期
        local dt = M.ts2Date(os.time())
        yield_cand(seg, os.date('%Y-%m-%d', dt.unix))
        yield_cand(seg, os.date('%Y/%m/%d', dt.unix))
        yield_cand(seg, os.date('%Y.%m.%d', dt.unix))
        yield_cand(seg, os.date('%Y%m%d', dt.unix))
        -- yield_cand(seg, os.date('%Y年%m月%d日', current_time):gsub('年0', '年'):gsub('月0', '月'))
        yield_cand(seg, os.date('%Y年%m月%d日', dt.unix))
        -- yield_cand(seg, string.format("%d年%d月%d日", dt.year, dt.month, dt.day))
    elseif (input == M.time) then
        -- 时间
        local current_time = os.time()
        yield_cand(seg, os.date('%H:%M', current_time))
        yield_cand(seg, os.date('%H:%M:%S', current_time))
    elseif (input == M.week) then
        -- 星期
        local current_time = os.time()
        local week_tab = { '日', '一', '二', '三', '四', '五', '六' }
        local text = week_tab[tonumber(os.date('%w', current_time) + 1)]
        yield_cand(seg, '星期' .. text)
        yield_cand(seg, os.date('%Y年%m月%d日 星期', current_time) .. text)
        yield_cand(seg, '礼拜' .. text)
        yield_cand(seg, '周' .. text)
    elseif (input == M.datetime) then
        -- ISO 8601/RFC 3339 的时间格式 （固定东八区）（eg: 2022-01-07T20:42:51+08:00）
        local current_time = os.time()
        yield_cand(seg, os.date('%Y-%m-%dT%H:%M:%S+08:00', current_time))
        yield_cand(seg, os.date('%Y%m%d%H%M%S', current_time))
    elseif (input == M.timestamp) then
        -- 时间戳（十位数，到秒，eg: 1650861664）
        local current_time = os.time()
        yield_cand(seg, string.format('%d', current_time))
    elseif (input == M.vers) then
        -- 程序版本（eg: 2024022100）
        local current_time = os.time()
        yield_cand(seg, os.date('%Y%m%d00', current_time))
    end

    -- -- 显示内存
    -- local cand = Candidate("date", seg.start, seg._end, ("%.f"):format(collectgarbage('count')), "")
    -- cand.quality = 100
    -- yield(cand)
    -- if input == "xxx" then
    --     collectgarbage()
    --     local cand = Candidate("date", seg.start, seg._end, "collectgarbage()", "")
    --     cand.quality = 100
    --     yield(cand)
    -- end
end

return M
