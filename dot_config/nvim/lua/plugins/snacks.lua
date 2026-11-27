return {
  "folke/snacks.nvim",
  opts = {
    explorer = { replace_netrw = false },
    dashboard = {
      preset = {
        header = [[

          ████████╗██████╗ ██╗███████╗    ██████╗  ██████╗  █████╗ ███╗   ██╗
          ╚══██╔══╝██╔══██╗██║██╔════╝    ██╔══██╗██╔═══██╗██╔══██╗████╗  ██║
             ██║   ██████╔╝██║███████╗    ██║  ██║██║   ██║███████║██╔██╗ ██║
             ██║   ██╔══██╗██║╚════██║    ██║  ██║██║   ██║██╔══██║██║╚██╗██║
             ██║   ██║  ██║██║███████║    ██████╔╝╚██████╔╝██║  ██║██║ ╚████║
             ╚═╝   ╚═╝  ╚═╝╚═╝╚══════╝    ╚═════╝  ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═══╝
             ]],
      },
    },
    picker = {
      hidden = true,
      ignored = true,
      exclude = { -- add folder names here to exclude
        ".git",
        "node_modules",
      },
    },
    image = {
      enabled = true,
      doc = {
        inline = false,
        max_width = 200,
        max_height = 80,
      },
      convert = {
        -- render at a fixed high scale so zooming only ever scales the image down (stays sharp)
        mermaid = function()
          local theme = vim.o.background == "light" and "neutral" or "dark"
          return { "-i", "{src}", "-o", "{file}", "-b", "transparent", "-t", theme, "-s", "3" }
        end,
      },
    },
  },
  init = function()
    local base_w, base_h = 200, 80
    local function zoom(factor)
      return function()
        local doc = Snacks.image.config.doc
        if factor == 0 then
          doc.max_width, doc.max_height = base_w, base_h
        else
          doc.max_width = math.max(20, math.floor(doc.max_width * factor))
          doc.max_height = math.max(8, math.floor(doc.max_height * factor))
        end
        -- redraw the hover float so it picks up the new size
        Snacks.image.doc.hover_close()
        Snacks.image.doc.hover()
      end
    end
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "markdown",
      callback = function(ev)
        vim.keymap.set("n", "<leader>m+", zoom(1.25), { buffer = ev.buf, desc = "Mermaid zoom in" })
        vim.keymap.set("n", "<leader>m-", zoom(0.8), { buffer = ev.buf, desc = "Mermaid zoom out" })
        vim.keymap.set("n", "<leader>m0", zoom(0), { buffer = ev.buf, desc = "Mermaid zoom reset" })
      end,
    })

    -- snacks hides an image-buffer placement when its buffer leaves every window, but only
    -- inline placements are ever shown again, so a revisited image buffer renders blank
    -- (with the stale "loading" text). Un-hide it as soon as the buffer is visible again.
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      once = true,
      callback = function()
        local placement = Snacks.image.placement
        local new = placement.new
        placement.new = function(buf, src, opts)
          opts = opts or {}
          if opts.conceal and opts.auto_resize then
            local pre = opts.on_update_pre
            opts.on_update_pre = function(p)
              if p.hidden and #p:wins() > 0 then
                p.hidden = false
              end
              if pre then
                pre(p)
              end
            end
          end
          return new(buf, src, opts)
        end
      end,
    })
  end,
}
