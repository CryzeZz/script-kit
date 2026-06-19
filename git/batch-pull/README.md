# batch-pull（批量拉取）

读取 `repos.txt` 中的仓库路径列表，对每个仓库依次执行 `git pull`。

## 配置

编辑 `repos.txt`，每行填写一个仓库的绝对路径：

```
D:\dev\workspaces\git\project-a
D:\dev\workspaces\git\project-b
```

## 用法

```powershell
.\一键拉取.ps1
```

## 文件说明

| 文件 | 说明 |
|------|------|
| `一键拉取.ps1` | 主脚本 |
| `repos.txt` | 仓库路径配置 |
