# 渺妙喵（ovo-DST）

当前版本 **1.3.0**

## 安装

1. 在 GitHub 点击 **Code → Download ZIP**，解压。
2. 将包含 `modmain.lua`、`modinfo.lua`、`anim`、`scripts` 和 `skinloader` 的文件夹命名为 `ovo`，放进游戏的 `mods` 目录。
3. 检查层级为 `mods/ovo/modmain.lua`，避免重复嵌套文件夹。
4. 启用游戏，在模组列表找到 **渺妙喵**；创建或编辑世界时启用，并设置选项。
5. 服务端和所有客户端均安装相同版本。使用洞穴时，地面和洞穴都需启用并配置。

安装目录可在 Steam 中右键游戏 → **管理 → 浏览本地文件** 找到。

### 专用服务器

将完整模组安装到服务器 `mods/ovo`，在每个分片的 `modoverrides.lua` 中配置：

```lua
return {
    ["ovo"] = {
        enabled = true,
        configuration_options = {
            UNLOCK_WARDROBE = true,
            ADMIN_ONLY = true,
            SKIN_CHOICE = "none",
        },
    },
}
```

`ovo` 应与实际模组文件夹名一致。已有其他模组配置时，将这一项加入现有表。管理员使用游戏本身的管理员配置，例如 `adminlist.txt`。

## 文件结构

```text
modinfo.lua                        名称、版本、图标和配置选项
modmain.lua                        模组入口
modclientmain.lua                  客户端入口
modicon.tex / modicon.xml          模组列表图标
scripts/allskins/permissions.lua   管理员权限和衣柜请求处理
scripts/allskins/choices.lua       自动角色选皮
scripts/allskins/clothing.lua      完整服装定义
scripts/prefabs/allskins_skins.lua  角色与物品皮肤定义
skinloader/skinloader.lua          注册、库存代理、物品换皮和 build 同步
anim/dynamic/                      动画 ZIP 与 DYN
```
