{
  lib,
  pkgs,
  ...
}: {
  programs.nixvim.plugins.image = {
    enable = lib.mkDefault true;

    package = pkgs.vimPlugins.image-nvim.overrideAttrs (old: {
      postPatch =
        (old.postPatch or "")
        + ''
          substituteInPlace lua/image/utils/magic.lua \
            --replace-fail "return is_jpeg and format or nil" "return format"
        '';
    });
    settings = {
      backend = "kitty";

      processor = "magick_rock";

      integrations = {
        markdown = {
          enabled = true;
          clear_in_insert_mode = true;
          download_remote_images = true;
          only_render_image_at_cursor = false;
          filetypes = ["markdown" "quarto"];

          resolve_image_path.__raw = ''
            (function()
              local attachment_dirs = {}

              local attachment_dir = function(vault)
                if attachment_dirs[vault] == nil then
                  local ok, settings = pcall(function()
                    local raw = vim.fn.readfile(vault .. "/.obsidian/app.json")
                    return vim.json.decode(table.concat(raw, "\n"))
                  end)
                  attachment_dirs[vault] = (ok and settings and settings.attachmentFolderPath) or false
                end
                return attachment_dirs[vault]
              end

              return function(document_path, image_path, fallback)
                if image_path:match("^data:image") or image_path:sub(1, 1) == "/" then
                  return image_path
                end

                local name = image_path:gsub("|.*$", "")

                local resolved = fallback(document_path, name)
                if vim.uv.fs_stat(resolved) then return resolved end

                local vault = vim.fs.root(document_path, ".obsidian")
                if vault then
                  local dir = attachment_dir(vault)
                  if dir then
                    local candidate = vault .. "/" .. dir .. "/" .. name
                    if vim.uv.fs_stat(candidate) then return candidate end
                  end
                end

                return resolved
              end
            end)()
          '';
        };
        neorg.enabled = false;
        typst.enabled = false;
        syslang.enabled = false;
        html.enabled = false;
        css.enabled = false;
      };

      max_width_window_percentage = 60;
      max_height_window_percentage = 50;

      window_overlap_clear_enabled = true;
    };
  };
}
