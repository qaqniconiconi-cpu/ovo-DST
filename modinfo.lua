name = "渺妙喵"
description = "兼容修复版"
author = "ovo"
version = "1.3.0"

api_version = 10
dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
all_clients_require_mod = true
client_only_mod = false
priority = -1
icon = "modicon.tex"
icon_atlas = "modicon.xml"

configuration_options =
{
    {
        name = "UNLOCK_WARDROBE",
        label = "解锁衣柜",
        options =
        {
            { description = "关", data = false },
            { description = "开", data = true },
        },
        default = true,
    },
    {
        name = "ADMIN_ONLY",
        label = "仅管理员可用",
        hover = "开启后，仅房主和服务器管理员可使用模组皮肤。其他玩家能看见皮肤效果，制作和换肤仍使用自己账号拥有的皮肤。更改后重启世界生效。",
        options =
        {
            { description = "关（所有人可用）", data = false },
            { description = "开（仅管理员）", data = true },
        },
        default = false,
    },
    {
        name = "SKIN_CHOICE",
        label = "皮肤",
        options =
        {
            { description = "跟随游戏/衣柜", data = "none" },
            { description = "第 1 套", data = "set1" },
            { description = "第 2 套", data = "set2" },
            { description = "第 3 套", data = "set3" },
            { description = "按账号和存档固定随机", data = "random" },
        },
        default = "none",
    },
}
