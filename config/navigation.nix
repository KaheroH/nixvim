# Ctrl with the Colemak directions moves between windows, and past Neovim's edge into the
# neighbouring WezTerm pane, wrapping at the outer edges like tmux. forgelink and the WezTerm
# config (helpers.lua) follow the same rule, so the four keys cross all three.
#
# smart-splits.nvim does this through WEZTERM_PANE, which doesn't reach WSL, so this asks
# `wezterm cli` which pane has focus and activates the target by id instead.
let
  directions = {
    h = "Left";
    n = "Down";
    e = "Up";
    i = "Right";
  };
  descriptions = {
    Left = "left";
    Down = "below";
    Up = "above";
    Right = "right";
  };
in
{
  extraConfigLua = ''
    local wincmd = { Left = "h", Down = "j", Up = "k", Right = "l" }
    local far_side = { Left = "l", Down = "k", Up = "j", Right = "h" }

    -- Linux WezTerm is `wezterm`; from WSL the Windows one is `wezterm.exe` on the PATH.
    local function wezterm()
      if vim.env.TERM_PROGRAM ~= "WezTerm" then
        return nil
      end
      for _, program in ipairs({ "wezterm", "wezterm.exe" }) do
        if vim.fn.executable(program) == 1 then
          return program
        end
      end
    end

    local function cli_json(program, args)
      local out = vim.system(vim.list_extend({ program, "cli" }, args), { text = true }):wait()
      if out.code ~= 0 then
        return nil
      end
      local ok, decoded = pcall(vim.json.decode, out.stdout)
      return ok and decoded or nil
    end

    local function overlap(a0, a1, b0, b1)
      return math.max(0, math.min(a1, b1) - math.max(a0, b0))
    end

    -- The WezTerm pane `direction` of `ours`: the nearest past its edge that shares some of its
    -- height (or width), the most shared winning ties; with none, the pane at the far side.
    -- The same rule as forgelink's `layout::neighbour` and `layout::wrap`.
    local function target(panes, ours, direction)
      local c
      for _, p in ipairs(panes) do
        if p.pane_id == ours then
          c = p
        end
      end
      if not c then
        return nil
      end
      local function rect(p)
        return p.left_col, p.top_row, p.left_col + p.size.cols, p.top_row + p.size.rows
      end
      local cl, ct, cr, cb = rect(c)
      local function shared(p)
        local l, t, r, b = rect(p)
        if direction == "Left" or direction == "Right" then
          return overlap(ct, cb, t, b)
        end
        return overlap(cl, cr, l, r)
      end
      local function gap(p)
        local l, t, r, b = rect(p)
        if direction == "Left" then return cl - r end
        if direction == "Right" then return l - cr end
        if direction == "Up" then return ct - b end
        return t - cb
      end
      local best, best_gap, best_shared
      for _, p in ipairs(panes) do
        local g, s = gap(p), shared(p)
        if p.tab_id == c.tab_id and p.pane_id ~= ours and g >= 0 and s > 0 then
          if not best or g < best_gap or (g == best_gap and s > best_shared) then
            best, best_gap, best_shared = p, g, s
          end
        end
      end
      if best then
        return best.pane_id
      end
      local far, far_edge, far_shared
      for _, p in ipairs(panes) do
        local s = shared(p)
        if p.tab_id == c.tab_id and s > 0 then
          local l, t, r, b = rect(p)
          local edge = ({ Up = b, Down = -t, Left = r, Right = -l })[direction]
          if not far or edge > far_edge or (edge == far_edge and s > far_shared) then
            far, far_edge, far_shared = p, edge, s
          end
        end
      end
      if far and far.pane_id ~= ours then
        return far.pane_id
      end
    end

    -- Focus the WezTerm pane past Neovim's edge. False outside WezTerm, or when Neovim's pane
    -- is alone on that line, so the caller wraps among Neovim's windows instead.
    local function hand_off(direction)
      local program = wezterm()
      if not program then
        return false
      end
      local clients = cli_json(program, { "list-clients", "--format", "json" })
      local panes = cli_json(program, { "list", "--format", "json" })
      local ours = clients and clients[1] and clients[1].focused_pane_id
      if not (ours and panes) then
        return false
      end
      local to = target(panes, ours, direction)
      if not to then
        return false
      end
      -- Activating takes a few hundred milliseconds through WSL; don't wait for it.
      vim.system({ program, "cli", "activate-pane", "--pane-id", tostring(to) })
      return true
    end

    function _G.navigate_window(direction)
      local before = vim.fn.winnr()
      vim.cmd("wincmd " .. wincmd[direction])
      if vim.fn.winnr() ~= before or hand_off(direction) then
        return
      end
      vim.cmd("999wincmd " .. far_side[direction])
    end
  '';

  keymaps = builtins.attrValues (
    builtins.mapAttrs (key: direction: {
      mode = "n";
      key = "<C-${key}>";
      action.__raw = "function() navigate_window('${direction}') end";
      options.desc = "Go to the window or WezTerm pane ${descriptions.${direction}}";
    }) directions
  );
}
