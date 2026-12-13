-- The "review base": the commit the branch under review is compared against (default `origin`).
-- Allows reviewing a branch stacked on top of another unmerged branch by picking the last commit
-- of that other branch as the base, so only the commits on top of it show up.
-- The base is picked from the current branch's own commits and stored as a SHA, so it only depends
-- on the current branch. If the current branch gets rebased the SHA goes stale; that's detected and
-- the base has to be picked again.
-- Kept per git root, in memory only (resets to `origin` on restart).

local M = {}

M.default = "origin"

---@class ReviewBase
---@field ref string
---@field label string

---@type table<string, ReviewBase> git root -> base
local bases = {}

---@type string? ref of the base of the last opened diff picker, to know whether it can be resumed
local last_opened

local function root() return Snacks.git.get_root() or vim.fn.getcwd() end

---@param args string[]
---@return string[]? output, nil on error
local function git(args)
  local out = vim.fn.systemlist(vim.list_extend({ "git", "-C", root() }, args))
  if vim.v.shell_error ~= 0 then return end
  return out
end

---@return ReviewBase
function M.get() return bases[root()] or { ref = M.default, label = M.default } end

---@param base? ReviewBase `nil` resets to the default
function M.set(base) bases[root()] = base end

-- Whether the base is still part of the current branch (false after rebasing the current branch).
---@return boolean
local function valid()
  if not bases[root()] then return true end
  return git({ "merge-base", "--is-ancestor", M.get().ref, "HEAD" }) ~= nil
end

-- If the base went stale, warns and opens the base picker.
---@return boolean ok
local function check()
  if valid() then return true end
  Snacks.notify.warn(("Review base `%s` is no longer part of the current branch, pick it again"):format(M.get().label))
  M.pick()
  return false
end

-- Commit where the current branch forked off the base. Diffing against it (instead of the base
-- tip) shows only the changes introduced by the current branch.
---@return string?
function M.merge_base()
  if not check() then return end
  local out = git({ "merge-base", "HEAD", M.get().ref })
  if not out or not out[1] then
    Snacks.notify.error(("Could not find merge-base of HEAD and `%s`"):format(M.get().label))
    return
  end
  return out[1]
end

-- Opens a fresh diff picker against the current base.
function M.open()
  if not check() then return end
  local base = M.get()
  last_opened = base.ref
  Snacks.picker.git_diff_origin({ base = base.ref, title = ("  Git Diff (%s)"):format(base.label) })
end

-- Resumes the last diff picker, unless the base changed since it was opened.
function M.resume()
  if last_opened == M.get().ref and valid() then
    Snacks.picker.resume({ source = "git_diff_origin" })
  else
    M.open()
  end
end

-- Picks the base among the current branch's commits (those not in `origin`): the last commit that
-- should NOT be reviewed. Then opens the diff picker against it.
function M.pick()
  Snacks.picker.git_log({
    title = ("Review base: last commit to skip (current: %s)"):format(M.get().label),
    cmd_args = { M.default .. "..HEAD" },
    confirm = function(picker, item)
      picker:close()
      if not item or not item.commit then return end
      local sha = git({ "rev-parse", item.commit })
      if not sha or not sha[1] then
        Snacks.notify.error(("Could not resolve commit `%s`"):format(item.commit))
        return
      end
      M.set({ ref = sha[1], label = ("%s %s"):format(item.commit, item.msg or "") })
      M.open()
    end,
  })
end

function M.reset()
  M.set(nil)
  Snacks.notify.info(("Review base reset to `%s`"):format(M.default))
end

return M
