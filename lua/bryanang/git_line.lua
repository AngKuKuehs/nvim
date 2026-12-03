-- Show the pull request that introduced the current line.
-- Flow: git blame the line -> commit sha -> GitHub "PRs for this commit" API via `gh`.
local M = {}

local function float(lines, ft)
    vim.lsp.util.open_floating_preview(lines, ft or "markdown", {
        focus_id = "git_line_pr",
        max_width = math.min(100, math.floor(vim.o.columns * 0.8)),
        max_height = math.floor(vim.o.lines * 0.6),
    })
end

local function notify(msg, level)
    vim.schedule(function() vim.notify(msg, level or vim.log.levels.WARN) end)
end

function M.show_pr()
    local file = vim.api.nvim_buf_get_name(0)
    if file == "" or not vim.uv.fs_stat(file) then
        return notify("git_line: buffer is not a file on disk")
    end
    local dir = vim.fs.dirname(file)
    local lnum = vim.fn.line(".")

    vim.system({ "git", "blame", "--porcelain", "-L", lnum .. "," .. lnum, "--", file }, { cwd = dir, text = true }, function(blame)
        if blame.code ~= 0 then
            return notify("git blame failed: " .. vim.trim(blame.stderr))
        end
        local sha = blame.stdout:match("^(%x+)")
        local summary = blame.stdout:match("\nsummary ([^\n]*)") or ""
        if not sha or sha:match("^0+$") then
            return notify("Line is not committed yet")
        end

        vim.system({ "gh", "api", "repos/{owner}/{repo}/commits/" .. sha .. "/pulls" }, { cwd = dir, text = true }, function(res)
            vim.schedule(function()
                if res.code ~= 0 then
                    return vim.notify("gh api failed: " .. vim.trim(res.stderr), vim.log.levels.WARN)
                end
                local ok, prs = pcall(vim.json.decode, res.stdout)
                if not ok or type(prs) ~= "table" or #prs == 0 then
                    return float({ "**No PR found** for `" .. sha:sub(1, 8) .. "`", "", summary })
                end
                -- Prefer a merged PR if the commit appears in several.
                table.sort(prs, function(a, b) return (a.merged_at ~= vim.NIL) and (b.merged_at == vim.NIL) end)
                local pr = prs[1]
                local lines = {
                    ("# #%d %s"):format(pr.number, pr.title),
                    "",
                    ("`%s` · @%s · %s"):format(sha:sub(1, 8), pr.user and pr.user.login or "?", pr.html_url),
                    "",
                }
                local body = (pr.body ~= vim.NIL and pr.body) or "_(no description)_"
                vim.list_extend(lines, vim.split(body:gsub("\r", ""), "\n"))
                float(lines)
                M.last_url = pr.html_url
            end)
        end)
    end)
end

function M.open_pr()
    if M.last_url then vim.ui.open(M.last_url) else vim.notify("Run <leader>gP first") end
end

return M
