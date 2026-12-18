/* ============================================================
   Projeto Inteligência Comercial — Consultas SQL (SQL Server)
   Autor: Cleverson Santana do Nascimento
   Base fictícia de distribuidora de alimentos, ano de 2025.
   Base limpa: 9.237 itens, 3.699 pedidos, 100 clientes,
   50 produtos, 10 vendedores.
   Faturamento: R$ 4.046.983,98 | Lucro: R$ 1.323.452,41
   Margem: 32,70% | Ticket médio: R$ 1.094,08
   ============================================================ */

-- ------------------------------------------------------------
-- Consulta 1 — Evolução mensal em 2025 (14/dez/2026)
-- Pergunta: como faturamento, lucro, margem, pedidos e
-- ticket médio evoluíram mês a mês?
-- Leitura: janeiro tem o maior faturamento (R$ 370.274,74).
-- A margem fica estável o ano todo, entre 32,25% e 33,09%,
-- ou seja, o lucro acompanha o faturamento sem piora de margem.
-- Margem_Pct = lucro dividido pelo faturamento líquido.
-- Ticket_Medio = faturamento dividido por pedidos distintos.
-- ------------------------------------------------------------
SELECT
    YEAR(v.Data_Venda) AS Ano,
    MONTH(v.Data_Venda) AS Mes,
    COUNT(DISTINCT v.ID_Pedido) AS Pedidos,
    SUM(v.Faturamento_Liquido) AS Faturamento,
    SUM(v.Lucro_Bruto) AS Lucro,
    ROUND(SUM(v.Lucro_Bruto) * 100.0 / SUM(v.Faturamento_Liquido), 2) AS Margem_Pct,
    ROUND(SUM(v.Faturamento_Liquido) / COUNT(DISTINCT v.ID_Pedido), 2) AS Ticket_Medio
FROM dbo.Vendas AS v
GROUP BY YEAR(v.Data_Venda), MONTH(v.Data_Venda)
ORDER BY Ano, Mes;

-- ------------------------------------------------------------
-- Consulta 2A — Vendas por categoria (15/dez/2026)
-- Pergunta: quais categorias vendem mais e quais dão mais margem?
-- Leitura: Bebidas lidera o faturamento (R$ 960.150,83).
-- Mercearia tem a maior margem entre categorias nomeadas (34,56%);
-- Biscoitos e Snacks, a menor (29,75%).
-- "Não Informado" (38,74%) é falta de cadastro, não categoria vencedora.
-- ------------------------------------------------------------
SELECT
    p.Categoria,
    COUNT(*) AS Itens,
    COUNT(DISTINCT v.ID_Pedido) AS Pedidos,
    SUM(v.Faturamento_Liquido) AS Faturamento,
    SUM(v.Lucro_Bruto) AS Lucro,
    ROUND(SUM(v.Lucro_Bruto) * 100.0 / SUM(v.Faturamento_Liquido), 2) AS Margem_Pct
FROM dbo.Vendas AS v
INNER JOIN dbo.Produtos AS p
    ON p.ID_Produto = v.ID_Produto
GROUP BY p.Categoria
ORDER BY Faturamento DESC;

-- ------------------------------------------------------------
-- Consulta 2B — Vendas por produto (15/dez/2026)
-- Pergunta: quais produtos puxam o faturamento e o lucro?
-- Agrupar também pelo ID_Produto: há nomes repetidos em códigos
-- e categorias diferentes (ex.: Shampoo Premium, Chá Leve).
-- Leitura: P012 Suco Premium lidera faturamento e lucro
-- (R$ 191.373,79 e R$ 78.396,77, margem 40,97%).
-- Maior margem: P003 Macarrão Econômico (42,54%, sem categoria).
-- Menor margem: P026 Detergente Tradicional (18,23%).
-- ------------------------------------------------------------
SELECT
    p.ID_Produto,
    p.Categoria,
    p.Produto,
    COUNT(*) AS Itens,
    COUNT(DISTINCT v.ID_Pedido) AS Pedidos,
    SUM(v.Faturamento_Liquido) AS Faturamento,
    SUM(v.Lucro_Bruto) AS Lucro,
    ROUND(SUM(v.Lucro_Bruto) * 100.0 / SUM(v.Faturamento_Liquido), 2) AS Margem_Pct
FROM dbo.Vendas AS v
INNER JOIN dbo.Produtos AS p
    ON p.ID_Produto = v.ID_Produto
GROUP BY
    p.ID_Produto,
    p.Categoria,
    p.Produto
ORDER BY Faturamento DESC;

-- ------------------------------------------------------------
-- Consulta 3A — 20 clientes de maior faturamento (15/dez/2026)
-- Pergunta: a empresa depende de poucos clientes?
-- Leitura: o maior cliente, C035, fez R$ 59.927,83 (1,48% do total).
-- Os 20 maiores somam R$ 1.032.200,01 (25,51% do total):
-- sem concentração forte num cliente só, o risco está espalhado.
-- Ticket_Medio = faturamento dividido por pedidos distintos.
-- ------------------------------------------------------------
SELECT TOP 20
    c.ID_Cliente,
    c.Cliente,
    c.Segmento,
    c.Cidade,
    c.Regiao,
    COUNT(DISTINCT v.ID_Pedido) AS Pedidos,
    COUNT(*) AS Itens,
    SUM(v.Faturamento_Liquido) AS Faturamento,
    ROUND(SUM(v.Faturamento_Liquido) * 100.0
          / SUM(SUM(v.Faturamento_Liquido)) OVER (), 2) AS Participacao_Pct,
    SUM(v.Lucro_Bruto) AS Lucro,
    ROUND(SUM(v.Lucro_Bruto) * 100.0 / SUM(v.Faturamento_Liquido), 2) AS Margem_Pct,
    ROUND(SUM(v.Faturamento_Liquido) / COUNT(DISTINCT v.ID_Pedido), 2) AS Ticket_Medio
FROM dbo.Vendas AS v
INNER JOIN dbo.Clientes AS c
    ON c.ID_Cliente = v.ID_Cliente
GROUP BY
    c.ID_Cliente,
    c.Cliente,
    c.Segmento,
    c.Cidade,
    c.Regiao
ORDER BY Faturamento DESC;

-- ------------------------------------------------------------
-- Consulta 3B — Vendas por segmento (15/dez/2026)
-- Pergunta: quais segmentos concentram receita e lucro?
-- Leitura: Mercearia lidera com R$ 974.260,20 (24,07% do total),
-- mas também é o segmento com mais clientes (23).
-- As margens dos segmentos nomeados ficam perto de 32,5% a 33,0%;
-- Mercado tem o menor ticket médio (R$ 1.029,25).
-- "Não Informado" é falta de cadastro (3 clientes).
-- ------------------------------------------------------------
SELECT
    c.Segmento,
    COUNT(DISTINCT c.ID_Cliente) AS Clientes,
    COUNT(DISTINCT v.ID_Pedido) AS Pedidos,
    COUNT(*) AS Itens,
    SUM(v.Faturamento_Liquido) AS Faturamento,
    ROUND(SUM(v.Faturamento_Liquido) * 100.0
          / SUM(SUM(v.Faturamento_Liquido)) OVER (), 2) AS Participacao_Pct,
    SUM(v.Lucro_Bruto) AS Lucro,
    ROUND(SUM(v.Lucro_Bruto) * 100.0 / SUM(v.Faturamento_Liquido), 2) AS Margem_Pct,
    ROUND(SUM(v.Faturamento_Liquido) / COUNT(DISTINCT v.ID_Pedido), 2) AS Ticket_Medio
FROM dbo.Vendas AS v
INNER JOIN dbo.Clientes AS c
    ON c.ID_Cliente = v.ID_Cliente
GROUP BY c.Segmento
ORDER BY Faturamento DESC;

-- ------------------------------------------------------------
-- Consulta 3C — Vendas por região (15/dez/2026)
-- Pergunta: quais regiões concentram receita e lucro?
-- Leitura: Norte lidera com R$ 840.974,69 (20,78% do total)
-- e também tem mais clientes (21). As cinco regiões ficam
-- entre 19,15% e 20,78%, sem concentração forte.
-- Centro tem a maior margem (33,01%); Oeste, a menor (32,48%).
-- ------------------------------------------------------------
SELECT
    c.Regiao,
    COUNT(DISTINCT c.ID_Cliente) AS Clientes,
    COUNT(DISTINCT v.ID_Pedido) AS Pedidos,
    COUNT(*) AS Itens,
    SUM(v.Faturamento_Liquido) AS Faturamento,
    ROUND(SUM(v.Faturamento_Liquido) * 100.0
          / SUM(SUM(v.Faturamento_Liquido)) OVER (), 2) AS Participacao_Pct,
    SUM(v.Lucro_Bruto) AS Lucro,
    ROUND(SUM(v.Lucro_Bruto) * 100.0 / SUM(v.Faturamento_Liquido), 2) AS Margem_Pct,
    ROUND(SUM(v.Faturamento_Liquido) / COUNT(DISTINCT v.ID_Pedido), 2) AS Ticket_Medio
FROM dbo.Vendas AS v
INNER JOIN dbo.Clientes AS c
    ON c.ID_Cliente = v.ID_Cliente
GROUP BY c.Regiao
ORDER BY Faturamento DESC;

-- ------------------------------------------------------------
-- Consulta 4 — Vendedores versus meta (15/dez/2026)
-- Pergunta: quais vendedores atingem a meta e quem vende
-- muito com margem baixa ou desconto alto?
-- Leitura: todos os 10 vendedores passaram de 100% da meta
-- válida, entre 111,04% e 177,12%, sinal de metas baixas.
-- V007 tem o maior atingimento (177,12%) porque sua meta é
-- a menor; quem mais faturou foi V001 (R$ 439.077,93).
-- Margens (32,26% a 33,62%) e descontos médios (2,54% a
-- 2,81%) são parecidos entre os vendedores.
-- Cuidado: V001, V005 e V008 têm só 11 metas válidas
-- (1 meta inválida cada), então o atingimento deles está
-- inflado por comparar 12 meses de venda com 11 de meta.
-- Por isso a consulta mostra Meses_Meta.
-- Vendas e metas são somadas em CTEs separadas para não
-- multiplicar linhas ao juntar as tabelas.
-- ------------------------------------------------------------
WITH VendasVendedor AS (
    SELECT
        v.ID_Vendedor,
        COUNT(DISTINCT v.ID_Pedido) AS Pedidos,
        COUNT(*) AS Itens,
        SUM(v.Faturamento_Liquido) AS Faturamento,
        SUM(v.Lucro_Bruto) AS Lucro,
        ROUND(AVG(v.Desconto_Pct) * 100.0, 2) AS Desconto_Medio_Pct,
        ROUND(SUM(v.Faturamento_Liquido) / COUNT(DISTINCT v.ID_Pedido), 2) AS Ticket_Medio
    FROM dbo.Vendas AS v
    GROUP BY v.ID_Vendedor
),
MetasVendedor AS (
    SELECT
        m.ID_Vendedor,
        COUNT(*) AS Meses_Meta,
        SUM(m.Meta_Faturamento) AS Meta_Ano
    FROM dbo.Metas AS m
    WHERE m.Status_Meta = 'OK'
    GROUP BY m.ID_Vendedor
)
SELECT
    vd.ID_Vendedor,
    vd.Vendedor,
    vd.Regiao,
    vv.Pedidos,
    vv.Itens,
    vv.Faturamento,
    mv.Meses_Meta,
    mv.Meta_Ano,
    ROUND(vv.Faturamento * 100.0 / mv.Meta_Ano, 2) AS Atingimento_Pct,
    vv.Lucro,
    ROUND(vv.Lucro * 100.0 / vv.Faturamento, 2) AS Margem_Pct,
    vv.Desconto_Medio_Pct,
    vv.Ticket_Medio
FROM dbo.Vendedores AS vd
INNER JOIN VendasVendedor AS vv
    ON vv.ID_Vendedor = vd.ID_Vendedor
INNER JOIN MetasVendedor AS mv
    ON mv.ID_Vendedor = vd.ID_Vendedor
ORDER BY Atingimento_Pct DESC;

-- ------------------------------------------------------------
-- Consulta 5 — Desconto versus lucro e margem (17/dez/2026)
-- Pergunta: descontos maiores estão associados a mais lucro
-- ou apenas reduzem a margem?
-- Leitura: a margem cai em todas as faixas, de 34,60% sem
-- desconto para 28,87% com 8% de desconto. O lucro médio
-- por item também cai, de R$ 155,77 para R$ 118,29.
-- Nesta base fictícia, desconto maior não vem acompanhado
-- de mais lucro por item; ele só reduz margem e lucro.
-- Associação não prova causa: a mistura de produtos de
-- cada faixa também pode influenciar o resultado.
-- ------------------------------------------------------------
SELECT
    ROUND(v.Desconto_Pct * 100.0, 2) AS Desconto_Pct,
    COUNT(*) AS Itens,
    SUM(v.Quantidade) AS Quantidade,
    SUM(v.Quantidade * v.Preco_Unitario) AS Faturamento_Bruto,
    SUM(v.Quantidade * v.Preco_Unitario) - SUM(v.Faturamento_Liquido) AS Valor_Desconto,
    SUM(v.Faturamento_Liquido) AS Faturamento,
    SUM(v.Lucro_Bruto) AS Lucro,
    ROUND(SUM(v.Lucro_Bruto) * 100.0 / SUM(v.Faturamento_Liquido), 2) AS Margem_Pct,
    ROUND(SUM(v.Faturamento_Liquido) / COUNT(*), 2) AS Receita_Media_Item,
    ROUND(SUM(v.Lucro_Bruto) / COUNT(*), 2) AS Lucro_Medio_Item
FROM dbo.Vendas AS v
GROUP BY v.Desconto_Pct
ORDER BY v.Desconto_Pct;

-- ------------------------------------------------------------
-- Consulta 6A — Clientes sem comprar nos últimos 90 dias
-- (17/dez/2026)
-- Pergunta: quais clientes ficaram sem comprar nos últimos
-- 90 dias de 2025 (03/10/2025 a 31/12/2025)?
-- Leitura: nenhum. A consulta retornou 0 linhas também com
-- LEFT JOIN, que mantém cliente cadastrado sem nenhuma venda.
-- Todos os 100 clientes compraram no período.
-- ------------------------------------------------------------
SELECT
    c.ID_Cliente,
    c.Cliente,
    c.Segmento,
    c.Cidade,
    c.Regiao,
    MAX(v.Data_Venda) AS Ultima_Compra,
    DATEDIFF(DAY, MAX(v.Data_Venda), '20251231') AS Dias_Sem_Comprar,
    COUNT(DISTINCT v.ID_Pedido) AS Pedidos,
    COALESCE(SUM(v.Faturamento_Liquido), 0) AS Faturamento
FROM dbo.Clientes AS c
LEFT JOIN dbo.Vendas AS v
    ON v.ID_Cliente = c.ID_Cliente
GROUP BY
    c.ID_Cliente,
    c.Cliente,
    c.Segmento,
    c.Cidade,
    c.Regiao
HAVING MAX(v.Data_Venda) IS NULL
    OR MAX(v.Data_Venda) < '20251003'
ORDER BY Dias_Sem_Comprar DESC;

-- ------------------------------------------------------------
-- Consulta 6B — Clientes que reduziram compras (17/dez/2026)
-- Pergunta: quem reduziu compras nos últimos 90 dias?
-- Comparação: 03/10/2025 a 31/12/2025 contra os 90 dias
-- anteriores, 05/07/2025 a 02/10/2025. Corte: queda de
-- 30% ou mais no faturamento.
-- Leitura: 24 clientes caíram 30% ou mais. A maior queda
-- foi C066, de R$ 14.433,80 para R$ 2.166,63 (-84,99%).
-- C035, maior cliente do ano, também caiu 51,39% no período.
-- Ninguém parou de comprar (Consulta 6A), mas quase um
-- quarto da carteira reduziu forte: é a lista de atenção.
-- ------------------------------------------------------------
SELECT
    c.ID_Cliente,
    c.Cliente,
    c.Segmento,
    c.Cidade,
    c.Regiao,
    COUNT(DISTINCT CASE
        WHEN v.Data_Venda BETWEEN '20250705' AND '20251002'
        THEN v.ID_Pedido
    END) AS Pedidos_Anterior,
    SUM(CASE
        WHEN v.Data_Venda BETWEEN '20250705' AND '20251002'
        THEN v.Faturamento_Liquido
        ELSE 0
    END) AS Faturamento_Anterior,
    COUNT(DISTINCT CASE
        WHEN v.Data_Venda BETWEEN '20251003' AND '20251231'
        THEN v.ID_Pedido
    END) AS Pedidos_Atual,
    SUM(CASE
        WHEN v.Data_Venda BETWEEN '20251003' AND '20251231'
        THEN v.Faturamento_Liquido
        ELSE 0
    END) AS Faturamento_Atual,
    ROUND(
        (
            SUM(CASE
                WHEN v.Data_Venda BETWEEN '20251003' AND '20251231'
                THEN v.Faturamento_Liquido
                ELSE 0
            END)
            -
            SUM(CASE
                WHEN v.Data_Venda BETWEEN '20250705' AND '20251002'
                THEN v.Faturamento_Liquido
                ELSE 0
            END)
        ) * 100.0
        /
        NULLIF(SUM(CASE
            WHEN v.Data_Venda BETWEEN '20250705' AND '20251002'
            THEN v.Faturamento_Liquido
            ELSE 0
        END), 0),
        2
    ) AS Variacao_Pct
FROM dbo.Clientes AS c
INNER JOIN dbo.Vendas AS v
    ON v.ID_Cliente = c.ID_Cliente
WHERE v.Data_Venda BETWEEN '20250705' AND '20251231'
GROUP BY
    c.ID_Cliente,
    c.Cliente,
    c.Segmento,
    c.Cidade,
    c.Regiao
HAVING SUM(CASE
            WHEN v.Data_Venda BETWEEN '20250705' AND '20251002'
            THEN v.Faturamento_Liquido
            ELSE 0
        END) > 0
   AND SUM(CASE
            WHEN v.Data_Venda BETWEEN '20251003' AND '20251231'
            THEN v.Faturamento_Liquido
            ELSE 0
        END)
       <=
       SUM(CASE
            WHEN v.Data_Venda BETWEEN '20250705' AND '20251002'
            THEN v.Faturamento_Liquido
            ELSE 0
        END) * 0.70
ORDER BY Variacao_Pct;

-- ------------------------------------------------------------
-- Consulta 7 — Calibragem das metas mensais (17/dez/2026)
-- Pergunta: as metas mensais estão bem calibradas ou
-- fáceis/difíceis demais para alguns vendedores?
-- Comparação só nos meses com meta válida, para V001, V005
-- e V008 não ficarem inflados.
-- Leitura: todos fecharam acima de 100%, de 111,04% (V006)
-- a 177,12% (V007). V007, V010 e V005 bateram a meta em
-- 100% dos meses válidos: metas fáceis demais para eles.
-- V004 bateu em só 8 de 12 meses, mas ainda fechou 116,58%.
-- Conclusão: as metas estão baixas no geral e desiguais
-- entre vendedores; recalibrar por carteira e histórico.
-- ------------------------------------------------------------
WITH VendasMes AS (
    SELECT
        v.ID_Vendedor,
        YEAR(v.Data_Venda) AS Ano,
        MONTH(v.Data_Venda) AS Mes,
        SUM(v.Faturamento_Liquido) AS Faturamento_Mes
    FROM dbo.Vendas AS v
    GROUP BY
        v.ID_Vendedor,
        YEAR(v.Data_Venda),
        MONTH(v.Data_Venda)
),
Comparacao AS (
    SELECT
        m.ID_Vendedor,
        m.Mes_Referencia,
        m.Meta_Faturamento,
        COALESCE(vm.Faturamento_Mes, 0) AS Faturamento_Mes,
        COALESCE(vm.Faturamento_Mes, 0) * 100.0 / m.Meta_Faturamento AS Atingimento_Mes_Pct
    FROM dbo.Metas AS m
    LEFT JOIN VendasMes AS vm
        ON vm.ID_Vendedor = m.ID_Vendedor
       AND vm.Ano = YEAR(m.Mes_Referencia)
       AND vm.Mes = MONTH(m.Mes_Referencia)
    WHERE m.Status_Meta = 'OK'
)
SELECT
    vd.ID_Vendedor,
    vd.Vendedor,
    vd.Regiao,
    COUNT(*) AS Meses_Meta,
    SUM(CASE WHEN c.Faturamento_Mes >= c.Meta_Faturamento THEN 1 ELSE 0 END) AS Meses_Bateu_Meta,
    ROUND(
        SUM(CASE WHEN c.Faturamento_Mes >= c.Meta_Faturamento THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS Pct_Meses_Bateu,
    SUM(c.Meta_Faturamento) AS Meta_Total,
    SUM(c.Faturamento_Mes) AS Faturamento_Meses_Meta,
    ROUND(SUM(c.Faturamento_Mes) * 100.0 / SUM(c.Meta_Faturamento), 2) AS Atingimento_Total_Pct,
    ROUND(MIN(c.Atingimento_Mes_Pct), 2) AS Menor_Atingimento_Mes_Pct,
    ROUND(MAX(c.Atingimento_Mes_Pct), 2) AS Maior_Atingimento_Mes_Pct,
    ROUND(AVG(c.Atingimento_Mes_Pct), 2) AS Atingimento_Medio_Mensal_Pct
FROM Comparacao AS c
INNER JOIN dbo.Vendedores AS vd
    ON vd.ID_Vendedor = c.ID_Vendedor
GROUP BY
    vd.ID_Vendedor,
    vd.Vendedor,
    vd.Regiao
ORDER BY Atingimento_Total_Pct DESC;
