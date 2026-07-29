#! /usr/bin/env lua
--
-- rime.lua
-- Copyright (C) 2019 tiglog <me@tiglog.com>
--
-- Distributed under terms of the MIT license.
--

-- 字符集过滤
character_filter = require('character_filter')

-- 日期时间，可在方案中配置触发关键字。
date_translator = require("date_translator")
-- dt_translator = require('datetime')

-- 农历，可在方案中配置触发关键字。
lunar_translator = require("lunar_translator")

-- 数字、人民币大写，R 开头
number_translator = require("number_translator")

-- 以词定字，可在 default.custom.yaml → key_binder 下配置快捷键
-- select_character = require("select_character")

-- Unicode，U 开头
-- unicode_translator = require("unicode_translator")
