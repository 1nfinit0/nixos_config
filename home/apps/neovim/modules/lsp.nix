{ config, pkgs, ... }:
let
  latexindentYaml = pkgs.writeText "latexindent.yaml" ''
    defaultIndent: "  "
  '';
in
{
  programs.neovim = {
    extraPackages = with pkgs; [
      pyright
      typescript-language-server
      jdt-language-server
      lua-language-server
      nil
      texlab
      (texlive.withPackages (ps: with ps; [ chktex latexindent ]))
    ];

    plugins = with pkgs.vimPlugins; [
      nvim-lspconfig
      nvim-jdtls
    ];

    initLua = ''
      -- ==========================================================
      -- Configuración de LSP
      -- ==========================================================
      local caps = require("cmp_nvim_lsp").default_capabilities()
      local map = vim.keymap.set

      vim.lsp.config("pyright", { capabilities = caps })
      vim.lsp.config("ts_ls", { capabilities = caps })
      vim.lsp.config("lua_ls", { capabilities = caps })
      vim.lsp.config("nil_ls", { capabilities = caps })

      vim.lsp.config("texlab", {
        capabilities = caps,
        settings = {
          texlab = {
            chktex = { onOpenAndSave = true, onEdit = false },
            latexFormatter = "latexindent",
            bibtexFormatter = "texlab",
            latexindent = { ["local"] = "${latexindentYaml}" },
            build = { onSave = false },
          },
        },
      })

      vim.lsp.enable("pyright")
      vim.lsp.enable("ts_ls")
      vim.lsp.enable("lua_ls")
      vim.lsp.enable("nil_ls")
      vim.lsp.enable("texlab")

      -- Java (jdtls)
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "java",
        callback = function()
          local ok_jdtls, jdtls = pcall(require, "jdtls")
          if not ok_jdtls then return end

          local ok_setup, jdtls_setup = pcall(require, "jdtls.setup")
          if not ok_setup then return end

          local root_markers = {
            "settings.gradle", "settings.gradle.kts",
            "pom.xml", "build.gradle", "build.gradle.kts",
            "mvnw", "gradlew",
            "build.xml", "nbproject",
            ".project", ".classpath",
            ".git",
          }
          local root_dir = jdtls_setup.find_root(root_markers)
          if root_dir == "" then return end

          local workspace_dir = vim.fn.stdpath("cache")
            .. "/jdtls-workspace/"
            .. root_dir:gsub("[/\\:]", "_")

          local has_build_tool = vim.fn.filereadable(root_dir .. "/pom.xml") == 1
            or vim.fn.filereadable(root_dir .. "/build.gradle") == 1
            or vim.fn.filereadable(root_dir .. "/build.gradle.kts") == 1
            or vim.fn.filereadable(root_dir .. "/.classpath") == 1

          local java_settings = {
            signatureHelp = { enabled = true },
            completion = { favoriteStaticMembers = {} },
          }

          if not has_build_tool then
            java_settings.project = {
              sourcePaths = { "src" },
            }
          end

          jdtls.start_or_attach({
            cmd = { "jdtls", "-data", workspace_dir },
            root_dir = root_dir,
            capabilities = caps,
            settings = { java = java_settings },
            init_options = { settings = { java = java_settings } },
          })
        end,
      })

      -- Keymaps LSP
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local opts = { buffer = ev.buf }

          map("n", "gd", vim.lsp.buf.definition, opts)
          map("n", "K", vim.lsp.buf.hover, opts)
          map("n", "<leader>rn", vim.lsp.buf.rename, opts)
          map("n", "<leader>ca", vim.lsp.buf.code_action, opts)
          map({ "n", "v" }, "<leader>cf", function()
            vim.lsp.buf.format({ async = true })
          end, opts)

          vim.api.nvim_create_user_command("Format", function()
            vim.lsp.buf.format({ async = true })
          end, {})

          map({ "n", "v" }, "<C-.>", vim.lsp.buf.code_action,
            vim.tbl_extend("force", opts, { silent = true, desc = "Code actions" }))

          map("i", "<C-.>", "<Esc><cmd>lua vim.lsp.buf.code_action()<CR>a",
            vim.tbl_extend("force", opts, { silent = true, desc = "Code actions" }))

          map("n", "<leader>d", vim.diagnostic.open_float, opts)
          map("n", "[d", vim.diagnostic.goto_prev, opts)
          map("n", "]d", vim.diagnostic.goto_next, opts)
        end,
      })
    '';
  };
}
