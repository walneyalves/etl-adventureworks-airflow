-- Consultas para os KPIs definidos

-- 1. Faturamento total mensal
SELECT dt.ano, dt.mes, SUM(f.valor_total) AS faturamento
FROM fato_vendas f
JOIN dim_tempo dt ON f.id_tempo = dt.id_tempo
GROUP BY dt.ano, dt.mes
ORDER BY dt.ano, dt.mes;

-- 2. Quantidade de pedidos por mês
SELECT dt.ano, dt.mes, COUNT(DISTINCT f.id_venda) AS pedidos
FROM fato_vendas f
JOIN dim_tempo dt ON f.id_tempo = dt.id_tempo
GROUP BY dt.ano, dt.mes
ORDER BY dt.ano, dt.mes;

-- 3. Ticket médio
SELECT dt.ano, dt.mes, SUM(f.valor_total) / COUNT(DISTINCT f.id_venda) AS ticket_medio
FROM fato_vendas f
JOIN dim_tempo dt ON f.id_tempo = dt.id_tempo
GROUP BY dt.ano, dt.mes
ORDER BY dt.ano, dt.mes;

-- 4. Faturamento por categoria de produto
SELECT p.categoria, SUM(f.valor_total) AS faturamento
FROM fato_vendas f
JOIN dim_produto p ON f.id_produto = p.id_produto
GROUP BY p.categoria
ORDER BY faturamento DESC;

-- 5. Total de unidades vendidas por produto
SELECT p.nome_produto, SUM(f.quantidade) AS total_unidades
FROM fato_vendas f
JOIN dim_produto p ON f.id_produto = p.id_produto
GROUP BY p.nome_produto
ORDER BY total_unidades DESC;

-- 6. Faturamento por território
SELECT t.nome_territorio, SUM(f.valor_total) AS faturamento
FROM fato_vendas f
JOIN dim_territorio t ON f.id_territorio = t.id_territorio
GROUP BY t.nome_territorio
ORDER BY faturamento DESC;

-- 7. Top 10 clientes por valor gasto
SELECT c.nome, SUM(f.valor_total) AS total_gasto
FROM fato_vendas f
JOIN dim_cliente c ON f.id_cliente = c.id_cliente
GROUP BY c.nome
ORDER BY total_gasto DESC
LIMIT 10;

-- 8. Crescimento percentual do faturamento mês a mês
WITH faturamento_mensal AS (
  SELECT dt.ano, dt.mes, SUM(f.valor_total) AS faturamento
  FROM fato_vendas f
  JOIN dim_tempo dt ON f.id_tempo = dt.id_tempo
  GROUP BY dt.ano, dt.mes
)
SELECT ano, mes, faturamento,
       LAG(faturamento) OVER (ORDER BY ano, mes) AS faturamento_anterior,
       CASE WHEN LAG(faturamento) OVER (ORDER BY ano, mes) IS NULL THEN NULL
            ELSE (faturamento - LAG(faturamento) OVER (ORDER BY ano, mes)) / LAG(faturamento) OVER (ORDER BY ano, mes) * 100
       END AS crescimento_percentual
FROM faturamento_mensal
ORDER BY ano, mes;

-- 9. Participação de cada categoria no faturamento total
WITH total AS (SELECT SUM(valor_total) AS t FROM fato_vendas)
SELECT p.categoria, SUM(f.valor_total) AS faturamento,
       (SUM(f.valor_total) / (SELECT t FROM total)) * 100 AS participacao_percentual
FROM fato_vendas f
JOIN dim_produto p ON f.id_produto = p.id_produto
GROUP BY p.categoria
ORDER BY participacao_percentual DESC;

-- 10. Margem estimada por produto
SELECT p.nome_produto,
       SUM(f.valor_total - (f.custo_unitario * f.quantidade)) AS margem_total
FROM fato_vendas f
JOIN dim_produto p ON f.id_produto = p.id_produto
GROUP BY p.nome_produto
ORDER BY margem_total DESC;
