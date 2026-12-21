{
  colorschemes = {
    rose-pine = {
      enable = false;

      settings = {
        before_highlight = ''
          function(highlights)
            return {
              CursorLineNr = { fg = highlights.peach, style = {} },
              NavicText = { fg = highlights.text },
            }
          end
        '';
        extend_background_behind_borders = true;
        groups = {
          border = "muted";
          link = "iris";
          panel = "surface";
        };
        styles = {
          transparency = true;
        };
      };
    };

    kanagawa-paper = {
      enable = false;
      settings = {
        auto_plugins = false;
        diag_background = true;
        gutter = false;
        styles = {
          comments = {
            italic = true;
          };
          functions = {
            italic = true;
            bold = true;
          };
          keywords = {
            italic = true;
            bold = true;
          };
          statement_type = {
            bold = true;
          };
          type = {
            bold = true;
          };
        };
        theme = "ink";
        transparent = true;
        color_balance = {
          ink = {
            brightness = 0;
            saturation = 0.4;
          };
        };
      };
    };

    kanagawa = {
      enable = false;
      settings = {
        transparent = true;
      };
    };

    # Carnation, from Sargent's "Carnation, Lily, Lily, Rose". The canonical palette is
    # themes/carnation.nix in KaheroH/nixos; these values must match it.
    base16 = {
      enable = true;
      colorscheme = {
        base00 = "#0d1412";
        base01 = "#162326";
        base02 = "#22343a";
        base03 = "#52646c";
        base04 = "#8a9aa3";
        base05 = "#d2c0c8";
        base06 = "#e2d6db";
        base07 = "#f0e8ea";
        base08 = "#d46673";
        base09 = "#e48d5d";
        base0A = "#e4ad71";
        base0B = "#458a72";
        base0C = "#41897f";
        base0D = "#537fb9";
        base0E = "#a391c3";
        base0F = "#ae6591";
      };
    };

    moonfly = {
      enable = false;
      settings = {
        Italics = true;
        NormalFloat = false;
        TerminalColors = true;
        Transparent = false;
        Undercurls = true;
        UnderlineMatchParen = false;
        VirtualTextColor = false;
        WinSeparator = 1;
      };
    };
  };
}
