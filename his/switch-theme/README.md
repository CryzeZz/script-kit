# switch-theme（HIS 主题切换）

在浏览器 DevTools 控制台中执行，页面左下角注入主题切换按钮，方便 HIS 主题演示。

## 支持主题

| 按钮 | 主题名 | 说明 |
|------|--------|------|
| 海蓝 | `bgseablue` | 浅蓝紫色背景 |
| 天蓝 | `bgliteblue` | 浅蓝色背景 |
| 夜间 | `bgdark` | 深色背景 |

## 用法

在 HIS 系统页面打开 DevTools（F12），切换到 Console 标签，粘贴 `swicth-theme.js` 的全部内容并回车执行。

页面左下角会出现三个主题按钮，点击即可切换。重复执行不会产生重复按钮。

## 前置条件

页面需已加载 `$.hisui.switchTheme` 方法（EasyUI HIS 框架自带）。

## 文件说明

| 文件 | 说明 |
|------|------|
| `swicth-theme.js` | 主脚本（IIFE，直接粘贴执行） |
