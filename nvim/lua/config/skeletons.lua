local dir = vim.fn.stdpath("config") .. "/skeletons/"

local skeletons = {
    Cfskeleton = "main.c",
    Chskeleton = "main.h",
    Cmakefile = "Makefile",
    Gomain = "main.go",
}

for command, file in pairs(skeletons) do
    vim.api.nvim_create_user_command(command, function()
        vim.cmd("0read " .. vim.fn.fnameescape(dir .. file))
    end, { desc = "Insert the " .. file .. " skeleton" })
end
