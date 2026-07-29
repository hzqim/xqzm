#! /usr/bin/env lua
--
-- character_filter.lua
-- Copyright (C) 2024 tiglog <me@tiglog.com>
--
-- Distributed under terms of the MIT license.
--

--[[ 使用说明
step1:
在 rime.lua 中引用
```
character_filter = require('character_filter')
```

step2:
在方案文件中调用。在 filters 配置块加上
- lua_filter@character_filter

step3:
在方案文件中配置开关，也即在 switches 中加上
- options: [char_cjk, char_all]
  reset: 0
  states: ["常用字符", "所有字符"]

step4:
重新部署即可使用。
--]]


local cjk_range = {
    { first = 0x4E00, last = 0x9FFF }, -- cjk
    { first = 0,      last = 255 },    -- asci
    { first = 0x2000, last = 0x206f }, -- General Punctuation
    { first = 0x3000, last = 0x303f }, -- 标点符号
    { first = 0xff00, last = 0xffef }, -- 标点符号
}

local function is_cjk(text)
    for i in utf8.codes(text) do
        local code = utf8.codepoint(text, i)
        local iflag = false
        for _, charset in ipairs(cjk_range) do
            if ((code >= charset.first) and (code <= charset.last)) then
                iflag = true
                break
            end
        end
        if not iflag then
            return false
        end
    end
    return true
end


local function filter(input, env)
    local char_cjk = env.engine.context:get_option("char_cjk")
    -- local char_all = env.engine.context:get_option("char_all")
    for cand in input:iter() do
        if char_cjk then
            if is_cjk(cand.text) then --常用字符集
                yield(cand)
            end
        else
            yield(cand)
        end
    end
end

local function init(env)
    -- 暂时没有需要初始化的
end

return { init = init, func = filter }
