# Ctrl with the Colemak directions moves between windows, and past Neovim's edge into the
# neighbouring WezTerm pane, wrapping at the outer edges like tmux. forgelink and the WezTerm
# config (helpers.lua) follow the same rule, so the four keys cross all three.
#
# Neovim talks to WezTerm through the terminal itself, so it works over ssh too: at an edge it
# sets the user var `wezterm_move` (OSC 1337 SetUserVar) to the direction, and WezTerm's
# `user-var-changed` handler focuses the pane that way. When Neovim's pane is alone on that line,
# WezTerm sends Alt with the same key back, and Neovim wraps among its own windows. WezTerm keeps
# typed Alt-h/n/e/i for itself, so those keys only ever arrive from it.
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
  mappings =
    f:
    builtins.attrValues (
      builtins.mapAttrs (key: direction: f key direction descriptions.${direction}) directions
    );
in
{
  extraConfigLua = ''
    local wincmd = { Left = "h", Down = "j", Up = "k", Right = "l" }
    local far_side = { Left = "l", Down = "k", Up = "j", Right = "h" }
    local requests = 0

    -- WezTerm's (and iTerm2's) SetUserVar, written straight to the terminal. Over ssh,
    -- TERM_PROGRAM usually doesn't arrive, so only a different terminal rules WezTerm out.
    local function set_user_var(name, value)
      local term = vim.env.TERM_PROGRAM
      if term and term ~= "WezTerm" then
        return false
      end
      local seq = "\27]1337;SetUserVar=" .. name .. "=" .. vim.base64.encode(value) .. "\7"
      vim.api.nvim_chan_send(vim.v.stderr, seq)
      return true
    end

    function _G.wrap_window(direction)
      vim.cmd("999wincmd " .. far_side[direction])
    end

    function _G.navigate_window(direction)
      local before = vim.fn.winnr()
      vim.cmd("wincmd " .. wincmd[direction])
      if vim.fn.winnr() ~= before then
        return
      end
      -- The counter makes every request a change, so asking twice the same way still fires.
      requests = requests + 1
      if not set_user_var("wezterm_move", direction .. ":" .. requests) then
        wrap_window(direction)
      end
    end

    -- Lets WezTerm pass these keys to Neovim rather than moving panes itself. "false", not
    -- empty, on exit: WezTerm may ignore an empty value and keep the old one.
    vim.api.nvim_create_autocmd({ "VimEnter", "VimResume" }, {
      callback = function() set_user_var("IS_NVIM", "true") end,
    })
    vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
      callback = function() set_user_var("IS_NVIM", "false") end,
    })
  '';

  keymaps =
    mappings (
      key: direction: description: {
        mode = "n";
        key = "<C-${key}>";
        action.__raw = "function() navigate_window('${direction}') end";
        options.desc = "Go to the window or WezTerm pane ${description}";
      }
    )
    ++ mappings (
      key: direction: description: {
        mode = "n";
        key = "<M-${key}>";
        action.__raw = "function() wrap_window('${direction}') end";
        options.desc = "Wrap to the far window ${description} (sent by WezTerm)";
      }
    );
}
