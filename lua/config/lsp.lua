vim.lsp.enable('lua_ls')
vim.lsp.enable('rust_analyzer')
vim.lsp.enable('ts_ls')
vim.lsp.enable('jdtls')
vim.lsp.enable('sourcekit')

vim.lsp.config('rust_analyzer', {
    settings = {
        ['rust-analyzer'] = {
            check = {
                command = "clippy",
            },
        },
    },
});

vim.lsp.config('jdtls', {
    cmd = {
        'mise', 'exec', 'java@temurin-21', '--',
        'jdtls',
        '-data', vim.fn.stdpath('cache') .. '/jdtls-workspace/' .. vim.fn.fnamemodify(vim.fn.getcwd(), ':p:t'),
    },
});

-- sourcekit-lsp ships with Xcode / Command Line Tools, so it isn't installed via Mason.
-- Limit it to Swift so it doesn't attach to C/C++/ObjC buffers.
vim.lsp.config('sourcekit', {
    filetypes = { 'swift' },
});

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if not client then return end

        vim.keymap.set('n', 'grd', vim.lsp.buf.definition, { buf = args.buf, desc = '[D]efinition' })
        vim.keymap.set('n', 'grD', vim.lsp.buf.declaration, { buf = args.buf, desc = '[D]eclaration' })
        vim.keymap.set('n', 'gri', vim.lsp.buf.implementation, { buf = args.buf, desc = '[I]mplementation' })
        vim.keymap.set('n', 'grr', function()
            require('telescope.builtin').lsp_references(require('telescope.themes').get_ivy {
                path_display = { 'smart' },
            })
        end, { buf = args.buf, desc = '[R]eferences' })
        vim.keymap.set('n', 'gra', vim.lsp.buf.code_action, { buf = args.buf, desc = 'Code [A]ction' })
        vim.keymap.set('n', 'grn', vim.lsp.buf.rename, { buf = args.buf, desc = 'Re[n]ame' })
        vim.keymap.set('n', 'grt', vim.lsp.buf.type_definition, { buf = args.buf, desc = '[T]ype Definition' })

        vim.keymap.set('n', '<leader>cf', function() vim.lsp.buf.format({ bufnr = args.buf }) end, { buf = args.buf, desc = '[F]ormat' })
        vim.keymap.set('n', '<leader>cl', require('telescope.builtin').lsp_document_symbols, { buf = args.buf, desc = '[L]SP Symbols' })
        vim.keymap.set('n', '<leader>cw', require('telescope.builtin').lsp_workspace_symbols, { buf = args.buf, desc = '[W]orkspace Symbols' })

        if client:supports_method('textDocument/inlayHint') then
            vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
            vim.keymap.set('n', '<leader>ch', function()
                vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = args.buf }), { bufnr = args.buf })
            end, { buf = args.buf, desc = '[H]int Toggle' })
        end

        local filetype = vim.bo[args.buf].filetype

        local no_format = {
            java = true,
            typescript = true,
            javascript = true,
            typescriptreact = true,
            javascriptreact = true,
        }

        if not no_format[filetype] then
            -- Format the current buffer on save
            local group = vim.api.nvim_create_augroup('lsp_format_' .. args.buf .. '_' .. client.id, { clear = true })
            vim.api.nvim_create_autocmd('BufWritePre', {
                group = group,
                buf = args.buf,
                callback = function()
                    vim.lsp.buf.format({ bufnr = args.buf, id = client.id })
                end,
            })
        end
    end,
})

-- Diagnostics
vim.diagnostic.config({
    jump = {
        on_jump = function()
            vim.diagnostic.open_float()
        end,
    },
    float = {
        border = 'rounded',
        pad_top = 1,
        pad_bottom = 1,
    },
})
