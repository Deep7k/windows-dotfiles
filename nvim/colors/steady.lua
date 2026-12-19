-- Mirrors the "Steady" scheme in windows-terminal-settings.json
vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then vim.cmd("syntax reset") end
vim.g.colors_name = "steady"
vim.o.background = "dark"

local c = {
    bg = "#1B1F27", fg = "#D4D8E0", cursor = "#FFB454", sel = "#3A4A66",
    black = "#232833", red = "#E06C6C", green = "#8CC98A", yellow = "#E5C07B",
    blue = "#6CA8E8", purple = "#B39DDB", cyan = "#6CC5C0", white = "#C5CAD3",
    gray = "#818999", bred = "#FF7A7A", bgreen = "#A8E0A5", byellow = "#FFD68A",
    bblue = "#8EC1FF", bwhite = "#EEF0F4", dim = "#2C3340",
}

local groups = {
    -- UI
    Normal = { fg = c.fg, bg = c.bg },
    NormalFloat = { fg = c.fg, bg = c.black },
    FloatBorder = { fg = c.gray, bg = c.black },
    Cursor = { fg = c.bg, bg = c.cursor },
    CursorLine = { bg = c.black },
    CursorLineNr = { fg = c.cursor, bold = true },
    LineNr = { fg = c.gray },
    SignColumn = { bg = c.bg },
    ColorColumn = { bg = c.black },
    Visual = { bg = c.sel },
    Search = { fg = c.bg, bg = c.yellow },
    IncSearch = { fg = c.bg, bg = c.cursor },
    CurSearch = { fg = c.bg, bg = c.cursor },
    MatchParen = { fg = c.cursor, bold = true, underline = true },
    VertSplit = { fg = c.dim }, WinSeparator = { fg = c.dim },
    Folded = { fg = c.gray, bg = c.black },
    NonText = { fg = c.dim }, EndOfBuffer = { fg = c.bg }, Whitespace = { fg = c.dim },
    Directory = { fg = c.blue },
    Title = { fg = c.blue, bold = true },
    ErrorMsg = { fg = c.red }, WarningMsg = { fg = c.yellow }, MoreMsg = { fg = c.green },
    Question = { fg = c.green },
    StatusLine = { fg = c.fg, bg = c.dim }, StatusLineNC = { fg = c.gray, bg = c.black },
    TabLine = { fg = c.gray, bg = c.black }, TabLineSel = { fg = c.fg, bg = c.bg, bold = true },
    TabLineFill = { bg = c.black },
    Pmenu = { fg = c.fg, bg = c.black }, PmenuSel = { fg = c.fg, bg = c.sel },
    PmenuSbar = { bg = c.dim }, PmenuThumb = { bg = c.gray },
    WildMenu = { fg = c.bg, bg = c.cursor },

    -- Syntax
    Comment = { fg = c.gray, italic = true },
    Constant = { fg = c.yellow }, String = { fg = c.green },
    Character = { fg = c.green }, Number = { fg = c.yellow },
    Boolean = { fg = c.yellow }, Float = { fg = c.yellow },
    Identifier = { fg = c.fg }, Function = { fg = c.blue },
    Statement = { fg = c.purple }, Conditional = { fg = c.purple },
    Repeat = { fg = c.purple }, Label = { fg = c.purple },
    Operator = { fg = c.cyan }, Keyword = { fg = c.purple },
    Exception = { fg = c.purple },
    PreProc = { fg = c.cyan }, Include = { fg = c.purple },
    Define = { fg = c.purple }, Macro = { fg = c.cyan },
    Type = { fg = c.cyan }, StorageClass = { fg = c.purple },
    Structure = { fg = c.cyan }, Typedef = { fg = c.cyan },
    Special = { fg = c.bblue }, SpecialChar = { fg = c.cursor },
    Delimiter = { fg = c.white }, Tag = { fg = c.blue },
    Underlined = { fg = c.blue, underline = true },
    Todo = { fg = c.bg, bg = c.yellow, bold = true },
    Error = { fg = c.red },

    -- Diagnostics
    DiagnosticError = { fg = c.red }, DiagnosticWarn = { fg = c.yellow },
    DiagnosticInfo = { fg = c.blue }, DiagnosticHint = { fg = c.cyan },
    DiagnosticOk = { fg = c.green },
    DiagnosticUnderlineError = { sp = c.red, undercurl = true },
    DiagnosticUnderlineWarn = { sp = c.yellow, undercurl = true },
    DiagnosticUnderlineInfo = { sp = c.blue, undercurl = true },
    DiagnosticUnderlineHint = { sp = c.cyan, undercurl = true },

    -- Diff / git
    DiffAdd = { bg = "#243428" }, DiffChange = { bg = "#2A3346" },
    DiffDelete = { fg = c.red, bg = "#3A2528" }, DiffText = { bg = c.sel },
    Added = { fg = c.green }, Changed = { fg = c.yellow }, Removed = { fg = c.red },
    GitSignsAdd = { fg = c.green }, GitSignsChange = { fg = c.yellow },
    GitSignsDelete = { fg = c.red },

    -- mini.nvim
    MiniStatuslineModeNormal = { fg = c.bg, bg = c.blue, bold = true },
    MiniStatuslineModeInsert = { fg = c.bg, bg = c.green, bold = true },
    MiniStatuslineModeVisual = { fg = c.bg, bg = c.purple, bold = true },
    MiniStatuslineModeReplace = { fg = c.bg, bg = c.red, bold = true },
    MiniStatuslineModeCommand = { fg = c.bg, bg = c.yellow, bold = true },
    MiniStatuslineModeOther = { fg = c.bg, bg = c.cyan, bold = true },
    MiniStatuslineDevinfo = { fg = c.fg, bg = c.dim },
    MiniStatuslineFilename = { fg = c.fg, bg = c.black },
    MiniStatuslineFileinfo = { fg = c.fg, bg = c.dim },
    MiniStatuslineInactive = { fg = c.gray, bg = c.black },
    MiniPickMatchCurrent = { bg = c.sel },
    MiniPickMatchRanges = { fg = c.cursor, bold = true },
    MiniFilesTitleFocused = { fg = c.cursor, bold = true },
}

for name, spec in pairs(groups) do vim.api.nvim_set_hl(0, name, spec) end

-- Terminal palette for :terminal
local term = { c.black, c.red, c.green, c.yellow, c.blue, c.purple, c.cyan, c.white,
    c.gray, c.bred, c.bgreen, c.byellow, c.bblue, "#CDB8F0", "#8FE0DA", c.bwhite }
for i, col in ipairs(term) do vim.g["terminal_color_" .. (i - 1)] = col end
