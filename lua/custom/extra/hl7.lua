-- 1. Função genérica para ler os arquivos JSON
local function load_json(filename)
    local path = vim.fn.stdpath("config") .. "/syntax/" .. filename
    local file = io.open(path, "r")
    if not file then return {} end
    local content = file:read("*a")
    file:close()
    local success, decoded = pcall(vim.json.decode, content)
    return success and decoded or {}
end

local hl7_segments = load_json("segments.json")
local hl7_datatypes = load_json("fields.json")

-- 2. Cria o Comando de Análise
vim.api.nvim_create_user_command("HL7", function()
    local line = vim.api.nvim_get_current_line()
    if line == "" then
        print("Linha vazia.")
        return
    end

    local seg_name = string.sub(line, 1, 3)
    local seg_def = hl7_segments[seg_name]

    if not seg_def then
        print("Segmento " .. seg_name .. " não encontrado no JSON.")
        return
    end

    -- Delimitadores padrão do HL7
    local field_sep = string.sub(line, 4, 4)
    if field_sep == "" then field_sep = "|" end
    local comp_sep = "^" 
    local rep_sep = "~"
    
    -- Se for MSH, extrai os delimitadores da própria string (ex: ^~\&)
    if seg_name == "MSH" and #line >= 6 then
        comp_sep = string.sub(line, 5, 5)
        rep_sep = string.sub(line, 6, 6)
    end

    local fields_data = vim.split(line, field_sep, { plain = true })
    
    local output = {
        string.format("📊 %s - %s", seg_name, (seg_def.desc or "Desconhecido")),
        string.rep("━", 90)
    }

    local is_msh = (seg_name == "MSH")
    local offset = is_msh and 1 or 0

    for i = 2, #fields_data do
        local raw_field_val = fields_data[i]
        local field_idx = i - 1 + offset

        if raw_field_val and raw_field_val ~= "" then
            local field_def = seg_def.fields and seg_def.fields[field_idx]
            local field_desc = field_def and field_def.desc or "Campo não documentado"
            local field_dt = field_def and field_def.datatype

            -- Corta o campo usando o separador de repetição (~)
            local repetitions = vim.split(raw_field_val, rep_sep, { plain = true })

            for r, rep_val in ipairs(repetitions) do
                -- Formata o cabeçalho (ex: PID-3[1] Patient Identifier List:)
                local header = string.format("%s-%d[%d] %s:", seg_name, field_idx, r, field_desc)
                table.insert(output, header)

                -- Se tiver subcomponentes (^)
                if string.find(rep_val, comp_sep, 1, true) then
                    local comps = vim.split(rep_val, comp_sep, { plain = true })
                    local dt_def = hl7_datatypes[field_dt]

                    for j, comp_val in ipairs(comps) do
                        local comp_desc = "Undefined"
                        if dt_def and dt_def.subfields and dt_def.subfields[j] then
                            comp_desc = dt_def.subfields[j].desc
                        end
                        
                        -- Decide se usa ├ ou └ para a árvore visual
                        local tree_char = (j == #comps) and "└" or "├"
                        
                        -- Monta a label da esquerda (ex:  ├ PID-3[1].1 (ID Number))
                        local label = string.format(" %s %s-%d[%d].%d (%s)", tree_char, seg_name, field_idx, r, j, comp_desc)
                        
                        -- Usa %-60s para alinhar o texto à esquerda em 60 caracteres, empurrando o valor para a direita
                        table.insert(output, string.format("%-60s %s", label, comp_val))
                    end
                else
                    -- Se não tiver componentes, mostra apenas o valor direto
                    local label = string.format(" └ %s-%d[%d] (%s)", seg_name, field_idx, r, field_desc)
                    table.insert(output, string.format("%-60s %s", label, rep_val))
                end
            end
        end
    end

    -- 3. Exibe o resultado na Janela Flutuante
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, output)
    
    -- Ajustamos a largura para 95 para caber as colunas alinhadas
    vim.api.nvim_open_win(buf, true, {
        relative = "cursor",
        row = 1,
        col = 0,
        width = 95, 
        height = math.min(#output, 35),
        style = "minimal",
        border = "rounded"
    })
    
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
end, {})
