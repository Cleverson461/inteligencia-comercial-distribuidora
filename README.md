# Inteligência Comercial — Distribuidora de Alimentos

Projeto de portfólio em **Excel, SQL Server e Power BI**, usando uma base **fictícia** de uma distribuidora de alimentos em 2025. Os dados foram simulados para estudo; nenhuma empresa real é representada.

![Visão geral do dashboard](imagens/01-visao-geral.png)

## Perguntas de negócio

1. Como faturamento, lucro, margem e ticket médio evoluíram mês a mês?
2. Quais categorias e produtos geram mais faturamento e quais têm a melhor margem?
3. Quais clientes, segmentos e regiões concentram receita e lucro?
4. Quais vendedores atingem a meta e quem vende com margem baixa ou desconto alto?
5. Descontos maiores estão associados a mais lucro ou apenas reduzem a margem?
6. Quais clientes reduziram compras nos últimos 90 dias do ano?
7. As metas mensais estão bem calibradas?

## Processo

- **Excel:** validação da base, identificação de duplicidades, datas inválidas, descontos fora da regra, cadastros inconsistentes e separação de 41 linhas em quarentena.
- **SQL Server:** importação da base limpa e consultas com agregações, `JOIN`, `COUNT(DISTINCT)`, CTEs, `LEFT JOIN` e agregação condicional com `CASE WHEN`.
- **Power BI:** modelagem entre Vendas, Clientes, Produtos, Vendedores e Metas; medidas DAX de faturamento, lucro, margem, pedidos, ticket médio, meta válida, atingimento e variação de clientes em 90 dias; dashboard com 5 páginas, incluindo conclusões e recomendações.

## Base limpa

- 9.237 itens de venda
- 3.699 pedidos
- 100 clientes
- 50 produtos
- 10 vendedores
- 117 metas válidas e 3 metas inválidas separadas na análise
- Faturamento líquido: **R$ 4.046.983,98**
- Lucro bruto: **R$ 1.323.452,41**
- Margem bruta: **32,70%**
- Ticket médio: **R$ 1.094,08**

Cada linha da tabela de vendas representa **um item de um pedido**, não o pedido inteiro.

## Principais descobertas

- **Bebidas** lidera o faturamento por categoria. Entre as categorias nomeadas, **Mercearia** tem a maior margem, com 34,56%; **Biscoitos e Snacks** tem a menor, com 29,75%.
- O maior cliente representa apenas **1,48%** do faturamento. Os 20 maiores somam **25,51%**, sem dependência forte de um cliente só.
- As regiões ficam entre **19,15% e 20,78%** do faturamento, sem concentração regional forte.
- Conforme o desconto sobe, a margem cai de **34,60%** sem desconto para **28,87%** com 8%. O lucro médio por item cai de **R$ 155,77** para **R$ 118,29**. Nesta base fictícia, desconto maior não vem acompanhado de mais lucro por item; associação não prova causa.
- Nenhum cliente ficou sem comprar nos últimos 90 dias de 2025, mas **24 clientes** reduziram o faturamento em 30% ou mais em comparação com os 90 dias anteriores.
- Todos os vendedores fecharam acima de 100% nos meses de meta válida, entre **111,04% e 177,12%**. Isso indica metas baixas no geral e desiguais entre vendedores.
- Três vendedores tinham apenas 11 metas válidas. Por isso, o atingimento compara vendas e metas somente nos meses válidos, evitando inflar o resultado.

## Recomendações

1. Recalibrar as metas por carteira, região e histórico de cada vendedor.
2. Criar uma rotina mensal de acompanhamento dos clientes com queda forte de compras.
3. Revisar a política de desconto e acompanhar margem e lucro por item, não apenas faturamento.
4. Corrigir cadastros marcados como “Não Informado” em categoria, segmento e cidade.
5. Acompanhar categorias de menor margem antes de aumentar descontos.

## Arquivos

- `01_Base_Treino_Inteligencia_Comercial.xlsx` — base de treino com falhas leves para validação.
- `02_Base_Limpa_Inteligencia_Comercial.xlsx` — base limpa, controle e quarentena.
- `03_Importar_Inteligencia_Comercial.sql` — criação e carga das tabelas no SQL Server.
- `04_Consultas_SQL_Inteligencia_Comercial.sql` — consultas que respondem às 7 perguntas.
- `05_Base_PowerBI_Inteligencia_Comercial.xlsx` — tabelas usadas no Power BI.
- `06_Dashboard_Inteligencia_Comercial.pdf` — dashboard exportado com as 5 páginas: Visão Geral, Clientes e Produtos, Vendedores e Metas, Desconto e Clientes em Risco e Conclusões.
- `imagens/` — imagens das 5 páginas do dashboard.
- `temas-powerbi/Tema_03_Claro_Azul_Executivo_v3.json` — tema visual usado no dashboard.

## Autor

Cleverson Santana do Nascimento — projeto de estudo e portfólio em análise de dados.
