name = "Portation Staff"
description = "I have a portation orb, I have a telelocator staff. Uh! portation orb telelocator staff"
author = "JeeweeKiwi"
version = "1.0.0"
api_version = 10

icon_atlas = "images/modicon.xml"
icon = "modicon.tex"

dst_compatible = true
all_clients_require_mod = true
client_only_mod = false

configuration_options = {
    {
        name = "staff_uses",
        label = "Staff Uses",
        hover = "Number of uses for the portation staff",
        options = {
            { description = "3 uses", data = 3 },
            { description = "5 uses", data = 5 },
            { description = "10 uses", data = 10 },
            { description = "15 uses", data = 15 },
            { description = "Unlimited", data = "unlimited" },
        },
        default = 5,
    },
}
