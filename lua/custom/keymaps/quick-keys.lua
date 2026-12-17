-- Leader key
vim.g.mapleader = " "

-- Quick exit
vim.keymap.set("n", "<leader><s-q>", "<cmd>qa!<cr>", { desc = "Quick Exit", silent = true })

-- Quick save
vim.keymap.set("n", "<leader><s-w>", "<cmd>w<cr>", { desc = "Quick Save", silent = true })

-- Buffer navigation
vim.keymap.set("n", "<C-Left>", "<cmd>bp<cr>", { desc = "Previous Buffer", noremap = true, silent = true })
vim.keymap.set("n", "<C-Right>", "<cmd>bn<cr>", { desc = "Next Buffer", noremap = true, silent = true })
local delete = require("custom.extra.buffers").smart_bufdelete
vim.keymap.set("n", "<C-Up>", delete, { desc = "Close Buffer", noremap = true, silent = true })


-- HL7
-- Executa o analisador HL7 na linha atual pressionando Espaço + h
vim.keymap.set("n", "<leader>h", "<cmd>HL7<cr>", { desc = "Analisar Segmento HL7", silent = true })

-- Copilot
--vim.cmd[[Copilot disable]]

vim.keymap.set('n', '<leader><s-i>e', '<cmd>Copilot enable<cr>', {desc = "Enable Copilot", silent = true})
vim.keymap.set('n', '<leader><s-i>d', '<cmd>Copilot disable<cr>', {desc = "Disable Copilot", silent = true})

local compile_plantuml = function()
    -- O ':p' garante que o Neovim pegue o caminho absoluto exato (ex: /mnt/data/WORK/...)
    local current_file = vim.fn.expand("%:p")
    local output_file = vim.fn.expand("%:p:r") .. ".svg"

    if current_file == "" or vim.bo.filetype ~= "plantuml" then
        print("Erro: Este não é um arquivo PlantUML.")
        return
    end
    print("Compilando PlantUML (SVG) em segundo plano...")
    local compile_cmd = {"plantuml", "-tsvg", current_file}
    vim.fn.jobstart(compile_cmd, {
        on_exit = function(_, exit_code, _)
            if exit_code ~= 0 then
                print("Erro ao gerar o diagrama SVG!")
                return
            end
            print("Diagrama pronto! Abrindo...")
            -- Passamos o caminho absoluto puro, sem "file://"
            local open_cmd = {"firefox", output_file}
            -- Usamos o vim.defer_fn para dar 150ms para o HD/SSD respirar e gravar o arquivo
            vim.defer_fn(function()
                vim.fn.jobstart(open_cmd, { detach = true })
            end, 150)
        end
    })
end

vim.keymap.set("n", "<leader><s-v>p", compile_plantuml, { desc = "Preview PlantUML (Nativo)", silent = true })

-- Markdown
vim.keymap.set("n", "<leader><s-v>m", "<cmd>MarkdownPreviewToggle<cr>", { desc = "Toggle Markdown Preview", silent = true })

-- Lazy
vim.keymap.set("n", "<leader><s-l>", "<cmd>Lazy<cr>", { desc = "Open Lazy", silent = true })

-- Mason
vim.keymap.set("n", "<leader><s-m>", "<cmd>Mason<cr>", { desc = "Open Mason", silent = true })


