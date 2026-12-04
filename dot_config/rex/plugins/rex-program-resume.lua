local M = {}

function M.setup()
  local home = assert(os.getenv("HOME"), "Rex program resume requires HOME")
  rex.set("resume.trust.traex-resume", {
    command = { "/bin/bash", home .. "/.local/bin/traex-resume", rex.match.uuid },
  })
end

return M
