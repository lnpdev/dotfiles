local M = {}

local function escape(text)
    return (text:gsub("%%", "%%%%"))
end

-- Branch comes from gitsigns. Calling git here would spawn a process per redraw.
local function git_branch(buf)
    local branch = vim.b[buf].gitsigns_head

    if not branch or branch == "" then
        return ""
    end

    return "  " .. escape(branch)
end

local function diagnostics(buf)
    local count = vim.diagnostic.count(buf)
    local severity = vim.diagnostic.severity
    local parts = {}

    if count[severity.ERROR] then
        table.insert(parts, "%#DiagnosticError#E" .. count[severity.ERROR] .. "%*")
    end

    if count[severity.WARN] then
        table.insert(parts, "%#DiagnosticWarn#W" .. count[severity.WARN] .. "%*")
    end

    return table.concat(parts, " ")
end

function M.render()
    local win = vim.g.statusline_winid or vim.api.nvim_get_current_win()
    local buf = vim.api.nvim_win_get_buf(win)
    local main = vim.fn.fnamemodify(vim.fn.getcwd(), ":~")
    -- The browser already shows its path in the winbar
    local file = vim.bo[buf].filetype == "oil" and "" or "  %t %m"

    return table.concat({
        " " .. escape(main),
        file,
        git_branch(buf),
        "%=",
        diagnostics(buf),
        "  %y",
        " %l:%c ",
    })
end

return M
