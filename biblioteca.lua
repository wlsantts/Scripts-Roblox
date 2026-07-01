-- CONFIGURAÇÕES
local TECLA_ATIVAR = Enum.KeyCode.G  -- Aperte G para escanear
local TECLA_LIMPAR = Enum.KeyCode.X  -- Aperte X para apagar os brilhos
local COR_BRILHO = Color3.fromRGB(0, 255, 128) -- Verde Neon

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local Mouse = LocalPlayer:GetMouse()

-- Função inteligente para achar a pasta "Books" real em qualquer lugar do mapa
local function encontrarPastaDeLivros()
    -- Se estiver direto no Workspace
    if Workspace:FindFirstChild("Books") then 
        return Workspace.Books 
    end
    
    -- Procura uma pasta ou modelo chamado "Books" nas profundezas do mapa
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj.Name == "Books" and (obj:IsA("Folder") or obj:IsA("Model")) then
            return obj
        end
    end
    
    return nil
end

local PastaBooks = encontrarPastaDeLivros()

-- Função para limpar os brilhos anteriores
local function limparDestaques()
    -- Se não achou a pasta específica, limpa varrendo de forma segura
    if PastaBooks then
        for _, obj in pairs(PastaBooks:GetChildren()) do
            if obj:FindFirstChild("BookCollection_HL") then
                obj.BookCollection_HL:Destroy()
            end
        end
    else
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("Highlight") and obj.Name == "BookCollection_HL" then
                obj:Destroy()
            end
        end
    end
end

local function escanearColecao()
    -- Se não tinha achado a pasta antes, tenta procurar de novo (caso o mapa tenha recarregado)
    if not PastaBooks then
        PastaBooks = encontrarPastaDeLivros()
    end

    local alvoMouse = Mouse.Target
    if not alvoMouse then return end
    
    -- Verifica se o alvo ou o pai dele estão na nossa pasta/lista de livros
    local ehLivroValido = false
    if PastaBooks and (alvoMouse.Parent == PastaBooks or alvoMouse.Parent.Parent == PastaBooks) then
        ehLivroValido = true
    elseif string.find(string.lower(alvoMouse.Name), "manual") or string.find(string.lower(alvoMouse.Name), "book") then
        -- Margem de segurança caso a pasta mude de nome dinamicamente
        ehLivroValido = true
    end

    if not ehLivroValido then
        print("[ESP] Coloque o mouse exatamente em cima de um livro e aperte G!")
        return
    end

    local nomeCompleto = alvoMouse.Name
    -- Remove o "_número" do final (ex: "The Ultimate Lab Manual_3" vira "The Ultimate Lab Manual")
    local nomeBase = string.gsub(nomeCompleto, "_%d+$", "") 
    
    print("[ESP] Coleção identificada: '" .. nomeBase .. "'. Buscando volumes...")
    
    limparDestaques()
    
    -- Define onde vai buscar (usa a pasta direta para evitar lag, ou o Workspace como plano B)
    local escopoBusca = PastaBooks and PastaBooks:GetChildren() or Workspace:GetDescendants()
    
    for _, livro in pairs(escopoBusca) do
        if livro:IsA("MeshPart") or livro:IsA("Part") or livro:IsA("Model") then
            
            -- Se o começo do nome for idêntico ao nome base da categoria
            if string.sub(livro.Name, 1, string.len(nomeBase)) == nomeBase then
                local hl = Instance.new("Highlight")
                hl.Name = "BookCollection_HL"
                hl.FillColor = COR_BRILHO
                hl.FillTransparency = 0.3
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.OutlineTransparency = 0
                hl.Adornee = livro
                hl.Parent = livro
            end
        end
    end
end

-- Ativação por teclas
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == TECLA_ATIVAR then
        escanearColecao()
    elseif input.KeyCode == TECLA_LIMPAR then
        limparDestaques()
        print("[ESP] Todos os brilhos foram limpos!")
    end
end)

if PastaBooks then
    print("[ESP] Pasta 'Books' localizada com sucesso em: " .. PastaBooks:GetFullName())
else
    print("[ESP] Modo de busca geral ativado (Pasta 'Books' oculta).")
end
