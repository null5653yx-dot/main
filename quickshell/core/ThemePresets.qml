pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property var presets: [
        // ── DARK PRESETS ─────────────────────────────────────────────
        {
            id: "obsidian-glass",
            name: "Obsidian Glass",
            tagline: "Deep mineral slate with crisp ice-cyan highlights",
            polarity: "dark",
            suggestedFrameOpacity: 0.84,
            preview: ["#11151C", "#1C232E", "#5CE1E6", "#8BA4F9"],
            tokens: {
                frameBase: "#0F131A", windowBase: "#121720", surfaceCard: "#1A212D",
                surfaceCardHover: "#222B3A", surfaceElevated: "#253041", surfaceInput: "#151B25",
                borderSubtle: "#2C384B", borderStrong: "#41526B", borderInnerFrame: "#7BE8EC",
                textPrimary: "#EDF2F7", textSecondary: "#A8B6C8", textMuted: "#6F8096",
                textOnAccent: "#081418", accent: "#5CE1E6", accentAlt: "#8BA4F9",
                success: "#59D99B", warning: "#F0C36D", danger: "#F27474"
            }
        },
        {
            id: "nordic-frost",
            name: "Nordic Frost",
            tagline: "Cool arctic twilight paired with calm glacier teal",
            polarity: "dark",
            suggestedFrameOpacity: 0.86,
            preview: ["#1D232E", "#28303F", "#88C0D0", "#81A1C1"],
            tokens: {
                frameBase: "#1B212B", windowBase: "#1F2632", surfaceCard: "#27303F",
                surfaceCardHover: "#303B4D", surfaceElevated: "#354155", surfaceInput: "#222A37",
                borderSubtle: "#3B475C", borderStrong: "#51617D", borderInnerFrame: "#88C0D0",
                textPrimary: "#ECEFF4", textSecondary: "#C5CDD9", textMuted: "#8694A8",
                textOnAccent: "#141A22", accent: "#88C0D0", accentAlt: "#A3BE8C",
                success: "#A3BE8C", warning: "#EBCB8B", danger: "#BF616A"
            }
        },
        {
            id: "terracotta-dusk",
            name: "Terracotta Dusk",
            tagline: "Smoked espresso timber warmed by copper apricot",
            polarity: "dark",
            suggestedFrameOpacity: 0.88,
            preview: ["#1A1412", "#29201C", "#EA8C55", "#E8C07D"],
            tokens: {
                frameBase: "#181311", windowBase: "#1E1715", surfaceCard: "#29201C",
                surfaceCardHover: "#332823", surfaceElevated: "#3C2F29", surfaceInput: "#231B18",
                borderSubtle: "#45362F", borderStrong: "#634D43", borderInnerFrame: "#EA8C55",
                textPrimary: "#F7EFEA", textSecondary: "#CCB9AE", textMuted: "#917B6F",
                textOnAccent: "#1C1009", accent: "#EA8C55", accentAlt: "#E8C07D",
                success: "#7DC993", warning: "#E8C07D", danger: "#E26D6D"
            }
        },
        {
            id: "moss-and-slate",
            name: "Moss & Slate",
            tagline: "Botanical forest charcoal with lichen mint accents",
            polarity: "dark",
            suggestedFrameOpacity: 0.86,
            preview: ["#111916", "#1B2722", "#6EE7B7", "#A7D489"],
            tokens: {
                frameBase: "#101714", windowBase: "#141D19", surfaceCard: "#1B2722",
                surfaceCardHover: "#22312B", surfaceElevated: "#273A32", surfaceInput: "#17211D",
                borderSubtle: "#2D4239", borderStrong: "#405E51", borderInnerFrame: "#6EE7B7",
                textPrimary: "#ECF5F0", textSecondary: "#A9C2B6", textMuted: "#6F8B7E",
                textOnAccent: "#091913", accent: "#6EE7B7", accentAlt: "#A7D489",
                success: "#6EE7B7", warning: "#E9C46A", danger: "#E87474"
            }
        },
        {
            id: "amethyst-velvet",
            name: "Amethyst Velvet",
            tagline: "Nocturnal plum surfaces illuminated by soft orchid",
            polarity: "dark",
            suggestedFrameOpacity: 0.85,
            preview: ["#15111D", "#221C30", "#C084FC", "#F472B6"],
            tokens: {
                frameBase: "#14101C", windowBase: "#191423", surfaceCard: "#231C31",
                surfaceCardHover: "#2C243D", surfaceElevated: "#342B49", surfaceInput: "#1E182A",
                borderSubtle: "#3D3254", borderStrong: "#564775", borderInnerFrame: "#C084FC",
                textPrimary: "#F4EFFA", textSecondary: "#C1B3D6", textMuted: "#84739E",
                textOnAccent: "#180C26", accent: "#C084FC", accentAlt: "#F472B6",
                success: "#67DCA4", warning: "#F5BE6B", danger: "#F27488"
            }
        },
        {
            id: "solarized-amber",
            name: "Solarized Amber",
            tagline: "Precision petrol ink balanced by warm amber gold",
            polarity: "dark",
            suggestedFrameOpacity: 0.89,
            preview: ["#0B1D24", "#122B35", "#F4B942", "#38BDF8"],
            tokens: {
                frameBase: "#091920", windowBase: "#0D2029", surfaceCard: "#132B36",
                surfaceCardHover: "#183745", surfaceElevated: "#1E4252", surfaceInput: "#10242D",
                borderSubtle: "#224B5C", borderStrong: "#31677E", borderInnerFrame: "#F4B942",
                textPrimary: "#EBF4F6", textSecondary: "#9EC0CA", textMuted: "#648996",
                textOnAccent: "#1A1202", accent: "#F4B942", accentAlt: "#38BDF8",
                success: "#4ADE80", warning: "#F4B942", danger: "#FB7185"
            }
        },
        {
            id: "abyssal-biolume",
            name: "Abyssal Biolume",
            tagline: "Deep oceanic midnight with electric aquamarine glow",
            polarity: "dark",
            suggestedFrameOpacity: 0.82,
            preview: ["#090E1A", "#111A2E", "#2DD4BF", "#60A5FA"],
            tokens: {
                frameBase: "#080D18", windowBase: "#0D1424", surfaceCard: "#131E34",
                surfaceCardHover: "#192744", surfaceElevated: "#1F3052", surfaceInput: "#10192C",
                borderSubtle: "#24375C", borderStrong: "#365185", borderInnerFrame: "#2DD4BF",
                textPrimary: "#E8F0FE", textSecondary: "#9CB4DB", textMuted: "#6078A3",
                textOnAccent: "#041A17", accent: "#2DD4BF", accentAlt: "#60A5FA",
                success: "#34D399", warning: "#FBBF24", danger: "#F87171"
            }
        },
        {
            id: "rose-quartz",
            name: "Rose Quartz",
            tagline: "Soft dusty graphite-mauve with warm coral bloom",
            polarity: "dark",
            suggestedFrameOpacity: 0.86,
            preview: ["#1B151B", "#281F28", "#F28FAD", "#F8BD96"],
            tokens: {
                frameBase: "#191319", windowBase: "#201820", surfaceCard: "#2A202A",
                surfaceCardHover: "#352835", surfaceElevated: "#403140", surfaceInput: "#241B24",
                borderSubtle: "#483748", borderStrong: "#664E66", borderInnerFrame: "#F28FAD",
                textPrimary: "#F8EFF5", textSecondary: "#CBB4C5", textMuted: "#8F7488",
                textOnAccent: "#240A15", accent: "#F28FAD", accentAlt: "#F8BD96",
                success: "#8BD5CA", warning: "#F8BD96", danger: "#ED8796"
            }
        },
        {
            id: "phosphor-mono",
            name: "Phosphor Mono",
            tagline: "Pure neutral carbon monochrome with crisp lime spark",
            polarity: "dark",
            suggestedFrameOpacity: 0.90,
            preview: ["#111112", "#1D1D1F", "#E4E4E7", "#A3E635"],
            tokens: {
                frameBase: "#101011", windowBase: "#151517", surfaceCard: "#1E1E21",
                surfaceCardHover: "#27272B", surfaceElevated: "#2F2F34", surfaceInput: "#19191B",
                borderSubtle: "#323237", borderStrong: "#4C4C54", borderInnerFrame: "#D4D4D8",
                textPrimary: "#FAFAFA", textSecondary: "#B4B4BC", textMuted: "#73737C",
                textOnAccent: "#111805", accent: "#A3E635", accentAlt: "#E4E4E7",
                success: "#A3E635", warning: "#FACC15", danger: "#F87171"
            }
        },
        {
            id: "graphite-carbon",
            name: "Graphite Carbon",
            tagline: "Stealth matte zinc with crisp pure-silver minimalism",
            polarity: "dark",
            suggestedFrameOpacity: 0.91,
            preview: ["#141416", "#202024", "#E5E7EB", "#9CA3AF"],
            tokens: {
                frameBase: "#121214", windowBase: "#18181B", surfaceCard: "#222226",
                surfaceCardHover: "#2B2B30", surfaceElevated: "#333339", surfaceInput: "#1B1B1F",
                borderSubtle: "#36363D", borderStrong: "#52525B", borderInnerFrame: "#D4D4D8",
                textPrimary: "#F4F4F5", textSecondary: "#A1A1AA", textMuted: "#71717A",
                textOnAccent: "#111113", accent: "#E4E4E7", accentAlt: "#94A3B8",
                success: "#4ADE80", warning: "#FBBF24", danger: "#F87171"
            }
        },
        {
            id: "basalt-ember",
            name: "Basalt & Ember",
            tagline: "Volcanic dark stone lit by glowing molten tangerine",
            polarity: "dark",
            suggestedFrameOpacity: 0.87,
            preview: ["#161313", "#241D1D", "#FF6B35", "#FFB563"],
            tokens: {
                frameBase: "#141111", windowBase: "#1B1616", surfaceCard: "#251E1E",
                surfaceCardHover: "#302727", surfaceElevated: "#3B2F2F", surfaceInput: "#1F1919",
                borderSubtle: "#453737", borderStrong: "#634E4E", borderInnerFrame: "#FF6B35",
                textPrimary: "#F8F1EE", textSecondary: "#C8B6B0", textMuted: "#8E7A74",
                textOnAccent: "#1F0902", accent: "#FF6B35", accentAlt: "#FFB563",
                success: "#6EE7B7", warning: "#FFB563", danger: "#F43F5E"
            }
        },
        {
            id: "cyber-crimson",
            name: "Cyber Crimson",
            tagline: "Midnight onyx chassis with sharp neon ruby edge",
            polarity: "dark",
            suggestedFrameOpacity: 0.84,
            preview: ["#120E12", "#1F171E", "#FF3B6B", "#FF8FA3"],
            tokens: {
                frameBase: "#100C10", windowBase: "#161116", surfaceCard: "#201820",
                surfaceCardHover: "#2A1F2A", surfaceElevated: "#332633", surfaceInput: "#1A141A",
                borderSubtle: "#3F2D3E", borderStrong: "#5E435C", borderInnerFrame: "#FF3B6B",
                textPrimary: "#FBF2F5", textSecondary: "#CFAFBC", textMuted: "#8F6E7D",
                textOnAccent: "#FFFFFF", accent: "#FF3B6B", accentAlt: "#FF8FA3",
                success: "#34D399", warning: "#FBBF24", danger: "#FF3B6B"
            }
        },
        {
            id: "slate-cobalt",
            name: "Slate Cobalt",
            tagline: "Architectural cool grey with saturated electric blue",
            polarity: "dark",
            suggestedFrameOpacity: 0.87,
            preview: ["#131720", "#1D2432", "#3B82F6", "#60A5FA"],
            tokens: {
                frameBase: "#11151E", windowBase: "#161C28", surfaceCard: "#1E2636",
                surfaceCardHover: "#263044", surfaceElevated: "#2D3952", surfaceInput: "#19202D",
                borderSubtle: "#32405B", borderStrong: "#485C82", borderInnerFrame: "#60A5FA",
                textPrimary: "#EFF4FC", textSecondary: "#A8B8D0", textMuted: "#6E81A0",
                textOnAccent: "#FFFFFF", accent: "#3B82F6", accentAlt: "#38BDF8",
                success: "#4ADE80", warning: "#FBBF24", danger: "#F87171"
            }
        },
        {
            id: "synthwave-dusk",
            name: "Synthwave Dusk",
            tagline: "Retro twilight indigo with electric magenta and cyan",
            polarity: "dark",
            suggestedFrameOpacity: 0.83,
            preview: ["#141026", "#211A3D", "#FF4ECD", "#00E5FF"],
            tokens: {
                frameBase: "#120E22", windowBase: "#18132E", surfaceCard: "#221B40",
                surfaceCardHover: "#2B2250", surfaceElevated: "#352A61", surfaceInput: "#1C1636",
                borderSubtle: "#413375", borderStrong: "#5C49A3", borderInnerFrame: "#FF4ECD",
                textPrimary: "#F5F2FF", textSecondary: "#C0B4E8", textMuted: "#8375B8",
                textOnAccent: "#1B051A", accent: "#FF4ECD", accentAlt: "#00E5FF",
                success: "#34D399", warning: "#FDE047", danger: "#FB7185"
            }
        },
        {
            id: "void-indigo",
            name: "Void Indigo",
            tagline: "Ultradeep sapphire night with luminous periwinkle",
            polarity: "dark",
            suggestedFrameOpacity: 0.85,
            preview: ["#0D1021", "#161B36", "#818CF8", "#C4B5FD"],
            tokens: {
                frameBase: "#0B0E1D", windowBase: "#10142A", surfaceCard: "#181E3D",
                surfaceCardHover: "#20284F", surfaceElevated: "#273161", surfaceInput: "#141933",
                borderSubtle: "#2D386E", borderStrong: "#43539E", borderInnerFrame: "#818CF8",
                textPrimary: "#EEF1FF", textSecondary: "#A9B4DF", textMuted: "#6B78AD",
                textOnAccent: "#090B1A", accent: "#818CF8", accentAlt: "#C4B5FD",
                success: "#4ADE80", warning: "#FBBF24", danger: "#FB7185"
            }
        },
        {
            id: "cedar-and-sage",
            name: "Cedar & Sage",
            tagline: "Warm smoked walnut paired with dusty olive sage",
            polarity: "dark",
            suggestedFrameOpacity: 0.89,
            preview: ["#1A1714", "#27231E", "#9DC08B", "#D9A05B"],
            tokens: {
                frameBase: "#181512", windowBase: "#1F1B17", surfaceCard: "#29241F",
                surfaceCardHover: "#332D27", surfaceElevated: "#3D362F", surfaceInput: "#231F1B",
                borderSubtle: "#463E36", borderStrong: "#63584D", borderInnerFrame: "#9DC08B",
                textPrimary: "#F3EFEA", textSecondary: "#C2B9AD", textMuted: "#8A8073",
                textOnAccent: "#111A0E", accent: "#9DC08B", accentAlt: "#D9A05B",
                success: "#9DC08B", warning: "#E6B86A", danger: "#E06C75"
            }
        },
        {
            id: "volcanic-jade",
            name: "Volcanic Jade",
            tagline: "Dark serpentine obsidian with vibrant emerald jade",
            polarity: "dark",
            suggestedFrameOpacity: 0.85,
            preview: ["#0D1715", "#152522", "#10B981", "#5EEAD4"],
            tokens: {
                frameBase: "#0B1412", windowBase: "#101D1A", surfaceCard: "#172925",
                surfaceCardHover: "#1E3530", surfaceElevated: "#24403A", surfaceInput: "#13221F",
                borderSubtle: "#294A43", borderStrong: "#3B695F", borderInnerFrame: "#10B981",
                textPrimary: "#ECFDF5", textSecondary: "#A7D5C7", textMuted: "#68998B",
                textOnAccent: "#031A12", accent: "#10B981", accentAlt: "#5EEAD4",
                success: "#34D399", warning: "#FBBF24", danger: "#F87171"
            }
        },
        {
            id: "pewter-and-gold",
            name: "Pewter & Gold",
            tagline: "Tailored gunmetal pewter with brushed champagne gold",
            polarity: "dark",
            suggestedFrameOpacity: 0.88,
            preview: ["#16171A", "#222429", "#E6B85C", "#CBD5E1"],
            tokens: {
                frameBase: "#141518", windowBase: "#1B1C20", surfaceCard: "#24262B",
                surfaceCardHover: "#2D3036", surfaceElevated: "#363940", surfaceInput: "#1F2126",
                borderSubtle: "#3D4048", borderStrong: "#575B66", borderInnerFrame: "#E6B85C",
                textPrimary: "#F5F3EE", textSecondary: "#BCB8AE", textMuted: "#827E75",
                textOnAccent: "#1A1304", accent: "#E6B85C", accentAlt: "#CBD5E1",
                success: "#59D99B", warning: "#E6B85C", danger: "#F27474"
            }
        },
        {
            id: "stormy-harbor",
            name: "Stormy Harbor",
            tagline: "Overcast coastal slate with crisp seafoam cyan",
            polarity: "dark",
            suggestedFrameOpacity: 0.86,
            preview: ["#141C21", "#1E2A31", "#4FD1C5", "#90CDF4"],
            tokens: {
                frameBase: "#12191E", windowBase: "#172026", surfaceCard: "#202C34",
                surfaceCardHover: "#283741", surfaceElevated: "#30424E", surfaceInput: "#1B252C",
                borderSubtle: "#364A57", borderStrong: "#4E6A7C", borderInnerFrame: "#4FD1C5",
                textPrimary: "#EDF6F9", textSecondary: "#A8C3CF", textMuted: "#6E8B99",
                textOnAccent: "#071B19", accent: "#4FD1C5", accentAlt: "#90CDF4",
                success: "#68D391", warning: "#F6AD55", danger: "#FC8181"
            }
        },
        {
            id: "dusk-lavender",
            name: "Dusk Lavender",
            tagline: "Soft twilight charcoal with calm pastel iris accents",
            polarity: "dark",
            suggestedFrameOpacity: 0.87,
            preview: ["#191824", "#242334", "#B79CED", "#F7A8B8"],
            tokens: {
                frameBase: "#171621", windowBase: "#1D1C2A", surfaceCard: "#262537",
                surfaceCardHover: "#302E45", surfaceElevated: "#393752", surfaceInput: "#212030",
                borderSubtle: "#413F5C", borderStrong: "#5C5980", borderInnerFrame: "#B79CED",
                textPrimary: "#F3F1FA", textSecondary: "#BDB9D4", textMuted: "#827D9E",
                textOnAccent: "#160E29", accent: "#B79CED", accentAlt: "#F7A8B8",
                success: "#80ED99", warning: "#FFD166", danger: "#FF758F"
            }
        },
        {
            id: "mahogany-bronze",
            name: "Mahogany Bronze",
            tagline: "Rich dark burgundy wood with warm burnished bronze",
            polarity: "dark",
            suggestedFrameOpacity: 0.88,
            preview: ["#1B1214", "#291B1E", "#D98A6C", "#E2C08D"],
            tokens: {
                frameBase: "#181012", windowBase: "#201518", surfaceCard: "#2B1D20",
                surfaceCardHover: "#362428", surfaceElevated: "#402B30", surfaceInput: "#24181B",
                borderSubtle: "#4A3237", borderStrong: "#6B4850", borderInnerFrame: "#D98A6C",
                textPrimary: "#F8EEEF", textSecondary: "#CCB2B6", textMuted: "#917579",
                textOnAccent: "#210B05", accent: "#D98A6C", accentAlt: "#E2C08D",
                success: "#7DC993", warning: "#E2C08D", danger: "#E86A7A"
            }
        },
        {
            id: "teal-mirage",
            name: "Teal Mirage",
            tagline: "Deep lagoon charcoal with bright turquoise highlights",
            polarity: "dark",
            suggestedFrameOpacity: 0.85,
            preview: ["#0E191E", "#16272E", "#22D3EE", "#A5F3FC"],
            tokens: {
                frameBase: "#0C161B", windowBase: "#111F26", surfaceCard: "#182B34",
                surfaceCardHover: "#203742", surfaceElevated: "#274350", surfaceInput: "#14242C",
                borderSubtle: "#2C4B59", borderStrong: "#3F6A7D", borderInnerFrame: "#22D3EE",
                textPrimary: "#ECFEFF", textSecondary: "#A5CED6", textMuted: "#68929C",
                textOnAccent: "#05191F", accent: "#22D3EE", accentAlt: "#38BDF8",
                success: "#34D399", warning: "#FBBF24", danger: "#FB7185"
            }
        },
        {
            id: "ultraviolet-haze",
            name: "Ultraviolet Haze",
            tagline: "Deep cosmic violet-black with vivid electric lilac",
            polarity: "dark",
            suggestedFrameOpacity: 0.83,
            preview: ["#110D1B", "#1C152D", "#A855F7", "#EC4899"],
            tokens: {
                frameBase: "#0F0B18", windowBase: "#151022", surfaceCard: "#1E1731",
                surfaceCardHover: "#271E40", surfaceElevated: "#30254F", surfaceInput: "#191329",
                borderSubtle: "#392C5E", borderStrong: "#524087", borderInnerFrame: "#A855F7",
                textPrimary: "#F5F0FF", textSecondary: "#BFB2DB", textMuted: "#8273A3",
                textOnAccent: "#FFFFFF", accent: "#A855F7", accentAlt: "#EC4899",
                success: "#4ADE80", warning: "#FBBF24", danger: "#F43F5E"
            }
        },
        {
            id: "espresso-cream",
            name: "Espresso & Cream",
            tagline: "Roasted coffee bean darks with warm oat-milk cream",
            polarity: "dark",
            suggestedFrameOpacity: 0.90,
            preview: ["#171310", "#241E19", "#E6CCB2", "#DDB892"],
            tokens: {
                frameBase: "#15110E", windowBase: "#1C1713", surfaceCard: "#261F1A",
                surfaceCardHover: "#302821", surfaceElevated: "#3B3128", surfaceInput: "#201A16",
                borderSubtle: "#45392F", borderStrong: "#635244", borderInnerFrame: "#DDB892",
                textPrimary: "#F7F1EB", textSecondary: "#CBBFB3", textMuted: "#8F8275",
                textOnAccent: "#1F140B", accent: "#E6CCB2", accentAlt: "#D4A373",
                success: "#8AB17D", warning: "#E9C46A", danger: "#E76F51"
            }
        },
        {
            id: "mocha-berry",
            name: "Mocha Berry",
            tagline: "Velvet dusk indigo paired with soft pastel mauve",
            polarity: "dark",
            suggestedFrameOpacity: 0.86,
            preview: ["#181825", "#1E1E2E", "#CBA6F7", "#89B4FA"],
            tokens: {
                frameBase: "#181825", windowBase: "#1E1E2E", surfaceCard: "#262637",
                surfaceCardHover: "#313244", surfaceElevated: "#3B3C52", surfaceInput: "#212131",
                borderSubtle: "#45475A", borderStrong: "#585B70", borderInnerFrame: "#CBA6F7",
                textPrimary: "#CDD6F4", textSecondary: "#BAC2DE", textMuted: "#7F849C",
                textOnAccent: "#11111B", accent: "#CBA6F7", accentAlt: "#89B4FA",
                success: "#A6E3A1", warning: "#F9E2AF", danger: "#F38BA8"
            }
        },
        {
            id: "gruvbox-hearth",
            name: "Gruvbox Hearth",
            tagline: "Warm roasted charcoal with retro ember orange",
            polarity: "dark",
            suggestedFrameOpacity: 0.90,
            preview: ["#1D2021", "#282828", "#FE8019", "#FABD2F"],
            tokens: {
                frameBase: "#1D2021", windowBase: "#242424", surfaceCard: "#2E2B29",
                surfaceCardHover: "#3C3836", surfaceElevated: "#494340", surfaceInput: "#262524",
                borderSubtle: "#504945", borderStrong: "#665C54", borderInnerFrame: "#FE8019",
                textPrimary: "#EBDBB2", textSecondary: "#D5C4A1", textMuted: "#928374",
                textOnAccent: "#1D2021", accent: "#FE8019", accentAlt: "#FABD2F",
                success: "#B8BB26", warning: "#FABD2F", danger: "#FB4934"
            }
        },
        {
            id: "tokyo-midnight",
            name: "Tokyo Midnight",
            tagline: "Neon Shibuya night sky with crisp electric sapphire",
            polarity: "dark",
            suggestedFrameOpacity: 0.85,
            preview: ["#16161E", "#1A1B26", "#7AA2F7", "#BB9AF7"],
            tokens: {
                frameBase: "#15161E", windowBase: "#1A1B26", surfaceCard: "#24283B",
                surfaceCardHover: "#2D334A", surfaceElevated: "#363D59", surfaceInput: "#1E202E",
                borderSubtle: "#3B4261", borderStrong: "#545C7E", borderInnerFrame: "#7AA2F7",
                textPrimary: "#C0CAF5", textSecondary: "#A9B1D6", textMuted: "#565F89",
                textOnAccent: "#15161E", accent: "#7AA2F7", accentAlt: "#BB9AF7",
                success: "#9ECE6A", warning: "#E0AF68", danger: "#F7768E"
            }
        },
        {
            id: "everforest-canopy",
            name: "Everforest Canopy",
            tagline: "Misty evergreen moss with soft lichen sage",
            polarity: "dark",
            suggestedFrameOpacity: 0.88,
            preview: ["#1E2326", "#272E33", "#A7C080", "#DBBC7F"],
            tokens: {
                frameBase: "#1E2326", windowBase: "#232A2E", surfaceCard: "#2D353B",
                surfaceCardHover: "#374148", surfaceElevated: "#414B50", surfaceInput: "#283035",
                borderSubtle: "#475258", borderStrong: "#5C6A72", borderInnerFrame: "#A7C080",
                textPrimary: "#D3C6AA", textSecondary: "#A7B0A4", textMuted: "#7A8478",
                textOnAccent: "#1E2326", accent: "#A7C080", accentAlt: "#DBBC7F",
                success: "#A7C080", warning: "#DBBC7F", danger: "#E67E80"
            }
        },
        {
            id: "dracula-nocturne",
            name: "Dracula Nocturne",
            tagline: "Classic gothic twilight with vivid orchid & magenta",
            polarity: "dark",
            suggestedFrameOpacity: 0.86,
            preview: ["#1E1F29", "#282A36", "#BD93F9", "#FF79C6"],
            tokens: {
                frameBase: "#1D1E28", windowBase: "#242632", surfaceCard: "#2E3140",
                surfaceCardHover: "#383C4F", surfaceElevated: "#44475A", surfaceInput: "#272936",
                borderSubtle: "#4A4E66", borderStrong: "#6272A4", borderInnerFrame: "#BD93F9",
                textPrimary: "#F8F8F2", textSecondary: "#C5C8E0", textMuted: "#7D88B8",
                textOnAccent: "#1B1626", accent: "#BD93F9", accentAlt: "#FF79C6",
                success: "#50FA7B", warning: "#F1FA8C", danger: "#FF5555"
            }
        },
        {
            id: "kanagawa-wave",
            name: "Kanagawa Wave",
            tagline: "Deep sumi ink paired with woodblock indigo & gold",
            polarity: "dark",
            suggestedFrameOpacity: 0.88,
            preview: ["#16161D", "#1F1F28", "#7E9CD8", "#DCA561"],
            tokens: {
                frameBase: "#16161D", windowBase: "#1F1F28", surfaceCard: "#2A2A37",
                surfaceCardHover: "#363646", surfaceElevated: "#3E3E52", surfaceInput: "#23232E",
                borderSubtle: "#45455A", borderStrong: "#5D5D7A", borderInnerFrame: "#7E9CD8",
                textPrimary: "#DCD7BA", textSecondary: "#C8C093", textMuted: "#727169",
                textOnAccent: "#16161D", accent: "#7E9CD8", accentAlt: "#DCA561",
                success: "#98BB6C", warning: "#E6C384", danger: "#E46876"
            }
        },
        {
            id: "arctic-sakura",
            name: "Arctic Sakura",
            tagline: "Crisp midnight slate lit by soft blossom pink",
            polarity: "dark",
            suggestedFrameOpacity: 0.85,
            preview: ["#11151C", "#1B222D", "#F9A8D4", "#7DD3FC"],
            tokens: {
                frameBase: "#11151C", windowBase: "#161B24", surfaceCard: "#1F2633",
                surfaceCardHover: "#283142", surfaceElevated: "#313C52", surfaceInput: "#1A202B",
                borderSubtle: "#374359", borderStrong: "#4F6080", borderInnerFrame: "#F9A8D4",
                textPrimary: "#F3F6FC", textSecondary: "#B8C4D9", textMuted: "#7685A1",
                textOnAccent: "#240B19", accent: "#F9A8D4", accentAlt: "#7DD3FC",
                success: "#6EE7B7", warning: "#FDE047", danger: "#FB7185"
            }
        },
        {
            id: "crimson-velvet",
            name: "Crimson Velvet",
            tagline: "Rich dark claret surfaces with luminous rose-coral",
            polarity: "dark",
            suggestedFrameOpacity: 0.87,
            preview: ["#150E11", "#22161B", "#FB7185", "#FDA4AF"],
            tokens: {
                frameBase: "#140D10", windowBase: "#1C1216", surfaceCard: "#28191F",
                surfaceCardHover: "#332028", surfaceElevated: "#3F2731", surfaceInput: "#21151A",
                borderSubtle: "#4B2E3A", borderStrong: "#6B4253", borderInnerFrame: "#FB7185",
                textPrimary: "#FFF1F3", textSecondary: "#D9B4BE", textMuted: "#96717C",
                textOnAccent: "#24060D", accent: "#FB7185", accentAlt: "#FDA4AF",
                success: "#4ADE80", warning: "#FBBF24", danger: "#F43F5E"
            }
        },

        // ── LIGHT PRESETS ────────────────────────────────────────────
        {
            id: "alabaster-daylight",
            name: "Alabaster Daylight",
            tagline: "Airy porcelain glass accented by crisp cobalt blue",
            polarity: "light",
            suggestedFrameOpacity: 0.88,
            preview: ["#EEF2F7", "#FFFFFF", "#2563EB", "#0EA5E9"],
            tokens: {
                frameBase: "#EBF0F7", windowBase: "#F4F7FB", surfaceCard: "#FFFFFF",
                surfaceCardHover: "#F0F4FA", surfaceElevated: "#E4ECF7", surfaceInput: "#EDF2F8",
                borderSubtle: "#D2DCEB", borderStrong: "#AFC0D9", borderInnerFrame: "#2563EB",
                textPrimary: "#111827", textSecondary: "#475569", textMuted: "#7C8BA1",
                textOnAccent: "#FFFFFF", accent: "#2563EB", accentAlt: "#0284C7",
                success: "#16A34A", warning: "#D97706", danger: "#DC2626"
            }
        },
        {
            id: "paper-and-ink",
            name: "Paper & Ink",
            tagline: "Editorial warm parchment paired with vermilion red",
            polarity: "light",
            suggestedFrameOpacity: 0.90,
            preview: ["#F3EFE6", "#FCFBF7", "#D9483B", "#2F5D62"],
            tokens: {
                frameBase: "#EFEAE0", windowBase: "#F6F3EB", surfaceCard: "#FDFBF7",
                surfaceCardHover: "#F2EDE3", surfaceElevated: "#E8E0D3", surfaceInput: "#EFE9DD",
                borderSubtle: "#DBD2C3", borderStrong: "#BDB09B", borderInnerFrame: "#D9483B",
                textPrimary: "#1F1B18", textSecondary: "#574E46", textMuted: "#8C8074",
                textOnAccent: "#FFFDFB", accent: "#D9483B", accentAlt: "#2F5D62",
                success: "#2D7A4D", warning: "#C97A16", danger: "#C43429"
            }
        },
        {
            id: "sandstone-linen",
            name: "Sandstone Linen",
            tagline: "Soft oatmeal stone with natural olive-bronze warmth",
            polarity: "light",
            suggestedFrameOpacity: 0.89,
            preview: ["#ECE9E1", "#FAF8F3", "#6B7B3C", "#B07D4F"],
            tokens: {
                frameBase: "#EAE6DD", windowBase: "#F3F0E9", surfaceCard: "#FBF9F4",
                surfaceCardHover: "#EFEBE2", surfaceElevated: "#E4DFD3", surfaceInput: "#ECE8DE",
                borderSubtle: "#D6D0C2", borderStrong: "#B7AF9E", borderInnerFrame: "#6B7B3C",
                textPrimary: "#23221D", textSecondary: "#585449", textMuted: "#8A8475",
                textOnAccent: "#FAFBF7", accent: "#6B7B3C", accentAlt: "#B07D4F",
                success: "#4E7A44", warning: "#B87D2B", danger: "#C44D47"
            }
        },
        {
            id: "glacier-mist",
            name: "Glacier Mist",
            tagline: "Crisp icy frost white with deep fjord cerulean",
            polarity: "light",
            suggestedFrameOpacity: 0.86,
            preview: ["#E8F1F5", "#F8FCFE", "#0284C7", "#0D9488"],
            tokens: {
                frameBase: "#E5EFF4", windowBase: "#F1F7FA", surfaceCard: "#FFFFFF",
                surfaceCardHover: "#EAF3F7", surfaceElevated: "#DCEAF1", surfaceInput: "#E8F1F5",
                borderSubtle: "#C9DCE6", borderStrong: "#9FBED0", borderInnerFrame: "#0284C7",
                textPrimary: "#0F1E28", textSecondary: "#415A6B", textMuted: "#738D9E",
                textOnAccent: "#FFFFFF", accent: "#0284C7", accentAlt: "#0D9488",
                success: "#0D9488", warning: "#D97706", danger: "#E11D48"
            }
        },
        {
            id: "matcha-latte",
            name: "Matcha Latte",
            tagline: "Creamy steamed milk with fresh ceremonial matcha green",
            polarity: "light",
            suggestedFrameOpacity: 0.89,
            preview: ["#EDF2EB", "#FAFDF9", "#4D7C3E", "#84A972"],
            tokens: {
                frameBase: "#E9EFE7", windowBase: "#F3F7F1", surfaceCard: "#FCFDFB",
                surfaceCardHover: "#EEF4EB", surfaceElevated: "#E2EBDE", surfaceInput: "#EAEFE8",
                borderSubtle: "#CEDAC9", borderStrong: "#A8BD9F", borderInnerFrame: "#4D7C3E",
                textPrimary: "#1A2417", textSecondary: "#4A5945", textMuted: "#7D8E77",
                textOnAccent: "#FFFFFF", accent: "#4D7C3E", accentAlt: "#7A9E68",
                success: "#3F7D34", warning: "#C2841B", danger: "#C84B4B"
            }
        },
        {
            id: "blush-ceramic",
            name: "Blush Ceramic",
            tagline: "Warm alabaster rose clay with deep berry-rose ink",
            polarity: "light",
            suggestedFrameOpacity: 0.88,
            preview: ["#F5ECEE", "#FFF9FA", "#BE3E6A", "#D97757"],
            tokens: {
                frameBase: "#F2E8EA", windowBase: "#F9F3F4", surfaceCard: "#FFFDFD",
                surfaceCardHover: "#F7ECEF", surfaceElevated: "#EEDCE0", surfaceInput: "#F3E9EB",
                borderSubtle: "#E3CCD2", borderStrong: "#C9A5AF", borderInnerFrame: "#BE3E6A",
                textPrimary: "#29181D", textSecondary: "#61474F", textMuted: "#947880",
                textOnAccent: "#FFFFFF", accent: "#BE3E6A", accentAlt: "#D97757",
                success: "#2D8A61", warning: "#C97A16", danger: "#BE3E6A"
            }
        },
        {
            id: "lavender-fog",
            name: "Lavender Fog",
            tagline: "Soft lilac cloud surfaces with rich royal iris",
            polarity: "light",
            suggestedFrameOpacity: 0.87,
            preview: ["#EFEDF7", "#FCFBFF", "#7C3AED", "#EC4899"],
            tokens: {
                frameBase: "#ECE9F5", windowBase: "#F5F3FA", surfaceCard: "#FFFFFF",
                surfaceCardHover: "#F0ECF9", surfaceElevated: "#E5DFF5", surfaceInput: "#EDEAF6",
                borderSubtle: "#D5CEE8", borderStrong: "#B5A8D6", borderInnerFrame: "#7C3AED",
                textPrimary: "#1B1629", textSecondary: "#504766", textMuted: "#847B9C",
                textOnAccent: "#FFFFFF", accent: "#7C3AED", accentAlt: "#DB2777",
                success: "#16A34A", warning: "#D97706", danger: "#DC2626"
            }
        },
        {
            id: "apricot-sunlit",
            name: "Apricot Sunlit",
            tagline: "Bright morning cream warmed by burnt tangerine",
            polarity: "light",
            suggestedFrameOpacity: 0.89,
            preview: ["#F7EFE7", "#FFFDF9", "#EA580C", "#D97706"],
            tokens: {
                frameBase: "#F4ECE3", windowBase: "#FAF4ED", surfaceCard: "#FFFEFC",
                surfaceCardHover: "#F7EEE4", surfaceElevated: "#EFE1D2", surfaceInput: "#F5ECE2",
                borderSubtle: "#E5D3C0", borderStrong: "#CBB094", borderInnerFrame: "#EA580C",
                textPrimary: "#261910", textSecondary: "#5E4838", textMuted: "#917865",
                textOnAccent: "#FFFFFF", accent: "#EA580C", accentAlt: "#D97706",
                success: "#16A34A", warning: "#D97706", danger: "#DC2626"
            }
        },
        {
            id: "mint-breeze",
            name: "Mint Breeze",
            tagline: "Fresh seafoam daylight with crisp emerald teal",
            polarity: "light",
            suggestedFrameOpacity: 0.87,
            preview: ["#E8F4F0", "#FAFEFC", "#059669", "#0EA5E9"],
            tokens: {
                frameBase: "#E4F1EC", windowBase: "#F0F8F5", surfaceCard: "#FFFFFF",
                surfaceCardHover: "#E8F5F0", surfaceElevated: "#D9EDE5", surfaceInput: "#E6F2EE",
                borderSubtle: "#C4E0D5", borderStrong: "#97C4B3", borderInnerFrame: "#059669",
                textPrimary: "#0F241D", textSecondary: "#3E5E53", textMuted: "#719186",
                textOnAccent: "#FFFFFF", accent: "#059669", accentAlt: "#0284C7",
                success: "#059669", warning: "#D97706", danger: "#DC2626"
            }
        },
        {
            id: "chalk-mono",
            name: "Chalk Monochrome",
            tagline: "High-clarity architectural white with stark obsidian ink",
            polarity: "light",
            suggestedFrameOpacity: 0.91,
            preview: ["#ECECEE", "#FFFFFF", "#18181B", "#52525B"],
            tokens: {
                frameBase: "#E9E9EC", windowBase: "#F4F4F5", surfaceCard: "#FFFFFF",
                surfaceCardHover: "#F0F0F2", surfaceElevated: "#E4E4E7", surfaceInput: "#ECECEF",
                borderSubtle: "#D4D4D8", borderStrong: "#A1A1AA", borderInnerFrame: "#27272A",
                textPrimary: "#09090B", textSecondary: "#3F3F46", textMuted: "#71717A",
                textOnAccent: "#FAFAFA", accent: "#18181B", accentAlt: "#52525B",
                success: "#16A34A", warning: "#D97706", danger: "#DC2626"
            }
        },
        {
            id: "nordic-snow",
            name: "Nordic Snow",
            tagline: "Crisp winter daylight with muted Scandinavian fjord blue",
            polarity: "light",
            suggestedFrameOpacity: 0.88,
            preview: ["#ECEFF4", "#F8FAFC", "#4C566A", "#5E81AC"],
            tokens: {
                frameBase: "#E5E9F0", windowBase: "#EFF2F7", surfaceCard: "#FAFBFD",
                surfaceCardHover: "#EAEFF6", surfaceElevated: "#DDE3ED", surfaceInput: "#E8ECF3",
                borderSubtle: "#CBD3E0", borderStrong: "#A5B2C7", borderInnerFrame: "#5E81AC",
                textPrimary: "#2E3440", textSecondary: "#4C566A", textMuted: "#7B889E",
                textOnAccent: "#ECEFF4", accent: "#5E81AC", accentAlt: "#88C0D0",
                success: "#4F8A5B", warning: "#C28C2B", danger: "#BF616A"
            }
        },
        {
            id: "ivory-editorial",
            name: "Ivory Editorial",
            tagline: "Warm book-page ivory with classic navy & brass accents",
            polarity: "light",
            suggestedFrameOpacity: 0.90,
            preview: ["#F4F1EA", "#FFFDF8", "#1E3A8A", "#B45309"],
            tokens: {
                frameBase: "#EFECE3", windowBase: "#F7F4EC", surfaceCard: "#FFFDF9",
                surfaceCardHover: "#F2EFE6", surfaceElevated: "#E6E1D5", surfaceInput: "#EFECE2",
                borderSubtle: "#DAD4C5", borderStrong: "#B8B09E", borderInnerFrame: "#1E3A8A",
                textPrimary: "#18181B", textSecondary: "#52504A", textMuted: "#878278",
                textOnAccent: "#FFFFFF", accent: "#1E3A8A", accentAlt: "#B45309",
                success: "#15803D", warning: "#B45309", danger: "#B91C1C"
            }
        },
        {
            id: "latte-cream",
            name: "Latte Cream",
            tagline: "Clean daylight milk-glass with vibrant iris & sapphire",
            polarity: "light",
            suggestedFrameOpacity: 0.88,
            preview: ["#E6E9EF", "#EFF1F5", "#8839EF", "#1E66F5"],
            tokens: {
                frameBase: "#E6E9EF", windowBase: "#EFF1F5", surfaceCard: "#FFFFFF",
                surfaceCardHover: "#E6E9EF", surfaceElevated: "#DCE0E8", surfaceInput: "#E8EBF1",
                borderSubtle: "#CCD0DA", borderStrong: "#ACB0BE", borderInnerFrame: "#8839EF",
                textPrimary: "#4C4F69", textSecondary: "#5C5F77", textMuted: "#8C8FA1",
                textOnAccent: "#FFFFFF", accent: "#8839EF", accentAlt: "#1E66F5",
                success: "#40A02B", warning: "#DF8E1D", danger: "#D20F39"
            }
        },
        {
            id: "solarized-parchment",
            name: "Solarized Parchment",
            tagline: "Classic warm cream paper with precision cyan & vermilion",
            polarity: "light",
            suggestedFrameOpacity: 0.90,
            preview: ["#EEE8D5", "#FDF6E3", "#268BD2", "#CB4B16"],
            tokens: {
                frameBase: "#EEE8D5", windowBase: "#F7F0DD", surfaceCard: "#FDF6E3",
                surfaceCardHover: "#EFE8D4", surfaceElevated: "#E5DEC9", surfaceInput: "#F0E9D6",
                borderSubtle: "#D9D1BA", borderStrong: "#B8AF96", borderInnerFrame: "#268BD2",
                textPrimary: "#073642", textSecondary: "#586E75", textMuted: "#93A1A1",
                textOnAccent: "#FDF6E3", accent: "#268BD2", accentAlt: "#CB4B16",
                success: "#859900", warning: "#B58900", danger: "#DC322F"
            }
        },
        {
            id: "everforest-meadow",
            name: "Everforest Meadow",
            tagline: "Sunlit botanical parchment with olive-moss & sky",
            polarity: "light",
            suggestedFrameOpacity: 0.89,
            preview: ["#EFE6CF", "#FDF6E3", "#8DA101", "#3A94C5"],
            tokens: {
                frameBase: "#EDE4CC", windowBase: "#F6EED9", surfaceCard: "#FDF7E7",
                surfaceCardHover: "#EFE7D1", surfaceElevated: "#E4DBBF", surfaceInput: "#EFE7D2",
                borderSubtle: "#D8CEB2", borderStrong: "#B5AA8C", borderInnerFrame: "#8DA101",
                textPrimary: "#3C4841", textSecondary: "#5C6A72", textMuted: "#829181",
                textOnAccent: "#FDF7E7", accent: "#8DA101", accentAlt: "#3A94C5",
                success: "#8DA101", warning: "#DFA000", danger: "#F85552"
            }
        },
        {
            id: "rose-dawn",
            name: "Rosé Dawn",
            tagline: "Soft morning parchment with muted terracotta rose & foam",
            polarity: "light",
            suggestedFrameOpacity: 0.89,
            preview: ["#F2E9E1", "#FAF4ED", "#D7827E", "#56949F"],
            tokens: {
                frameBase: "#F2E9E1", windowBase: "#FAF4ED", surfaceCard: "#FFFAF3",
                surfaceCardHover: "#F2E9DE", surfaceElevated: "#EAE0D5", surfaceInput: "#F4ECE3",
                borderSubtle: "#DFD5C8", borderStrong: "#BEB3A5", borderInnerFrame: "#D7827E",
                textPrimary: "#575279", textSecondary: "#797593", textMuted: "#9893A5",
                textOnAccent: "#FFFAF3", accent: "#D7827E", accentAlt: "#56949F",
                success: "#286983", warning: "#EA9D34", danger: "#B4637A"
            }
        }
    ]

    function byId(presetId: string): var {
        for (let i = 0; i < presets.length; i++) {
            if (presets[i].id === presetId)
                return presets[i];
        }
        return presets[0];
    }
}
