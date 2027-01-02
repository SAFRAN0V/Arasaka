# Arasaka Gratis — Script Modular

Script Lua para Roblox, modularizado por abas. Cada arquivo contém o código de uma aba específica, executados em cadeia pelo `loader.lua`.

## Estrutura de arquivos

| Arquivo | Descrição |
|---------|-----------|
| `hub.lua` | UI shell + setup compartilhado (Core, Utils, ArasakaI18n, etc.) |
| `inicio.lua` | Aba Início |
| `doar.lua` | Aba Doar |
| `extras.lua` | Estilos compartilhados (ArasakaOptionSizing) |
| `calculadora.lua` | Aba Calculadora |
| `chat.lua` | Aba Chat |
| `farms.lua` | Farm Força + Rebirth + Boss (lógica compartilhada) |
| `natal.lua` | Aba Natal (bosses de natal, shop, corridor test) |
| `encantamentos.lua` | Aba Encantamentos |
| `teleportes.lua` | Aba Teleportes |
| `pets.lua` | Aba Pets |
| `visual.lua` | Aba Visual |
| `configuracoes.lua` | Aba Configurações |
| `loader.lua` | Carregador — baixa e executa todos os arquivos na ordem |

## Como usar

1. Suba todos os arquivos para um repositório GitHub (público).
2. No `loader.lua`, ajuste a variável `BASE` para apontar para seu repositório.
3. Execute o `loader.lua` no seu executor Roblox.

## Ordem de execução

```
hub.lua → inicio.lua → doar.lua → extras.lua → calculadora.lua → chat.lua → farms.lua → natal.lua → encantamentos.lua → teleportes.lua → pets.lua → visual.lua → configuracoes.lua
```

## Como remover uma aba

Para remover uma aba (ex: Natal), basta:
1. Deletar o arquivo correspondente (`natal.lua`)
2. Remover o nome do arquivo da lista no `loader.lua`

## Observações

- O `hub.lua` contém todo o setup compartilhado e a criação da shell UI. As abas são criadas dentro dele.
- Os arquivos de aba usam `UI.Tabs["..."].container` para acessar seus containers.
- A ordem de execução no loader é crítica — não altere a ordem.