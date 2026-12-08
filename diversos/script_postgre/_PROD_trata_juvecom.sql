

SELECT table_name FROM information_schema.tables
WHERE table_schema = 'public';

GRANT USAGE ON SCHEMA public TO app_juvecom;

GRANT SELECT ON TABLE
    public.vw_usuario,
    public.vw_cliente_contrato,
    public.vw_dash_adm,
    public.vw_dash_fin,
    public.vw_cobranca_proximos,
    public.vw_cobranca_inadimplentes
TO app_juvecom;

SELECT DISTINCT view_schema, view_name
FROM information_schema.view_table_usage
WHERE table_schema = 'public'
AND table_name = 'vw_cliente_contrato';


SELECT p.proname, pg_get_function_identity_arguments(p.oid) AS argumentos
FROM pg_proc p
JOIN pg_namespace n ON p.pronamespace = n.oid
WHERE n.nspname = 'public'
AND p.prokind = 'f'
AND p.prosrc ILIKE '%vw_cliente_contrato%';

GRANT USAGE ON SCHEMA public TO app_juvecom;

GRANT SELECT ON TABLE
tb_cliente_link
TO app_juvecom;


-- Table ---------------------------------------
select * from tb_pessoa;
select * from tb_cliente;
select * from tb_cliente_status;
select * from tb_contato;
select * from tb_loja;
select * from tb_plano;
select * from tb_plano_servico;
select * from tb_servico;
select * from tb_contrato_status;
select * from tb_contrato;
select * from tb_contrato_documento;
select * from tb_contrato_modelo;
select * from tb_parcelas;
select * from tb_desconto_loja;
select * from tb_contrato_loja;
select * from tb_usuario;
select * from tb_usuario_nivel;
select * from tb_cliente_link;
select * from tb_logusuario;
select * from tb_evento_log;
select * from tb_encargo_atraso;

-- Views ---------------------------------------
select * from vw_usuario;
select * from vw_cliente_contrato;
select * from vw_dash_adm;
select * from vw_dash_fin;
select * from vw_cobranca_proximos;
select * from vw_cobranca_inadimplentes;

--(excluída) select * from vw_cobranca_vencidos; 

-- ========================================================================================================================================================= *
-- Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos *
-- ========================================================================================================================================================= *

-- Relatório Contrato Status --------------------------------------------------------------------
select a.cd_contrato, a.cd_status_contrato, a.nm_pessoa, b.nm_status, count(*) as qtd, sum(vl_contrato) as vl_contrato
from vw_cliente_contrato a inner join tb_contrato_status b
on a.cd_status_contrato = b.cd_status
group by a.cd_contrato, a.cd_status_contrato, b.nm_status, a.nm_pessoa
order by b.nm_status, a.nm_pessoa, a.cd_status_contrato;

select * from vw_cliente_contrato
where cd_contrato in (39, 2)


select * from vw_cliente_contrato
where cpf_cnpj = '66442594000107'

select * from tb_contrato
where cd_status = 1;

-- ==============================================================================
SELECT * FROM public.fn_listar_contratos();  -- Todos
SELECT * FROM public.fn_listar_contratos(1); -- Sem assinatura
SELECT * FROM public.fn_listar_contratos(2); -- Vigente
SELECT * FROM public.fn_listar_contratos(3); -- Inadimplente
SELECT * FROM public.fn_listar_contratos(4); -- Liquidado
SELECT * FROM public.fn_listar_contratos(5); -- Cancelado

-- ==============================================================================
SELECT s.cd_status, s.nm_status, COUNT(c.cd_contrato) AS contratos
FROM public.tb_contrato_status s
LEFT JOIN public.tb_contrato c ON c.cd_status = s.cd_status
GROUP BY s.cd_status, s.nm_status
ORDER BY s.cd_status;




-- ============================================================================================================================================================= *
-- Parcelas Vencidas * Parcelas Vencidas * Parcelas Vencidas * Parcelas Vencidas * Parcelas Vencidas * Parcelas Vencidas * Parcelas Vencidas * Parcelas Vencidas *
-- ============================================================================================================================================================= *

-- Relatório Parcelas Vencidas  ------------------------------------------------------------
select b.cd_contrato, a.Nr_parcela, b.nm_pessoa, dt_vencimento, a.vl_parcela, b.vl_contrato
from tb_parcelas a inner join vw_cliente_contrato b
on a.cd_contrato = b.cd_contrato
WHERE dt_pagamento IS NULL
AND CURRENT_DATE - a.dt_vencimento > 1
AND b.cd_status_contrato  in(2,3);



-- ============================================================================================================================================================== *
-- Parcelas a Vencer  * Parcelas a Vencer * Parcelas a Vencer * Parcelas a Vencer * Parcelas a Vencer * Parcelas a Vencer * Parcelas a Vencer * Parcelas a Vencer *
-- ============================================================================================================================================================== *

-- Relatório Parcelas a Vencer --------------------------------------------------------------------
SELECT p.cd_parcela, p.cd_contrato, p.nr_parcela, pe.nm_pessoa, pe.telefone, pe.email, c.nm_plano,
p.dt_vencimento, p.dt_vencimento - CURRENT_DATE AS dias_para_vencer, p.vl_parcela AS vl_a_pagar
FROM tb_parcelas p
JOIN tb_contrato c ON c.cd_contrato = p.cd_contrato
JOIN tb_contrato_status st ON st.cd_status = c.cd_status
JOIN tb_cliente cl ON cl.cd_cliente = c.cd_cliente
JOIN tb_pessoa pe ON pe.cd_pessoa = cl.cd_pessoa
WHERE p.dt_pagamento IS NULL
AND p.dt_vencimento BETWEEN CURRENT_DATE + 1 AND CURRENT_DATE + 30
AND st.cd_status IN (2, 3);



-- ======================================================================================================================================================= *
-- Contatos * Contatos * Contatos * Contatos * Contatos * Contatos * Contatos * Contatos * Contatos * Contatos * Contatos * Contatos * Contatos * Contatos *
-- ======================================================================================================================================================= *

-- Relatório Contatos Status  --------------------------------------------------------------------
select cd_status, nm_contato, celular, dt_cadastro,
case when cd_status = 1 then 'Pendente' 
     when cd_status = 2 then 'Atendido'
     when cd_status = 3 then 'Perdido' end as nm_status,  count(cd_status) as qtd
from tb_contato
group by cd_status, nm_contato, celular, dt_cadastro
order by cd_status;


-- ======================================================================================================================================================= *
-- Diversos * Diversos * Diversos * Diversos * Diversos * Diversos * Diversos * Diversos * Diversos * Diversos * Diversos * Diversos * Diversos * Diversos *
-- ======================================================================================================================================================= *

-- Ultimas Atualizações ------------------------------------ 
select * from
(select max(dt_atualizacao) as tb_pessoa from tb_pessoa) a
cross join
(select max(dt_atualizacao) as tb_cliente from tb_cliente) b
cross join
(select max(dt_atualizacao) as tb_contrato from tb_contrato) c
cross join
(select max(dt_atualizacao) as tb_loja from tb_loja) d
cross join
(select max(dt_atualizacao) as tb_parcelas from tb_parcelas) e;

select * from tb_cliente_link;

select * from tb_parcelas

select * from tb_cliente
where cd_cliente in (55,51,50,49)


SELECT c.cd_contrato, c.cd_cliente, c.cd_status, c.nm_plano, c.vigencia
FROM public.tb_contrato c
WHERE NOT EXISTS (
    SELECT 1 FROM public.tb_contrato_loja l
    WHERE l.cd_contrato = c.cd_contrato
)
ORDER BY c.cd_contrato;


SELECT a.cd_cliente, la.cd_loja,
       a.cd_contrato AS contrato_a, a.vigencia AS vigencia_a,
       b.cd_contrato AS contrato_b, b.vigencia AS vigencia_b
FROM public.tb_contrato a
JOIN public.tb_contrato_loja la ON la.cd_contrato = a.cd_contrato
JOIN public.tb_contrato_loja lb ON lb.cd_loja = la.cd_loja
JOIN public.tb_contrato b ON b.cd_contrato = lb.cd_contrato
WHERE a.cd_contrato < b.cd_contrato
AND a.cd_cliente = b.cd_cliente
AND a.cd_status <> 5 AND b.cd_status <> 5
AND a.vigencia && b.vigencia;


SELECT l.cd_cliente, l.cd_loja, COUNT(*) AS qtd,
       array_agg(c.cd_contrato ORDER BY c.cd_contrato) AS contratos
FROM public.tb_contrato_loja l
JOIN public.tb_contrato c USING (cd_contrato)
WHERE c.cd_status IN (1, 2, 3)
GROUP BY l.cd_cliente, l.cd_loja
HAVING COUNT(*) > 1;


SELECT * FROM public.tb_contrato_status
ORDER BY cd_status;


SELECT c.cd_contrato, c.cd_cliente, p.nm_pessoa,
       l.cd_loja, l.nm_loja, l.fl_ativo,
       c.nm_plano, c.vigencia, c.vl_contrato
FROM public.tb_contrato c
JOIN public.tb_cliente cli USING (cd_cliente)
JOIN public.tb_pessoa p ON p.cd_pessoa = cli.cd_pessoa
LEFT JOIN public.tb_loja l ON l.cd_cliente = c.cd_cliente
WHERE c.cd_contrato IN (46, 49, 52, 53, 64, 65, 75, 91)
ORDER BY c.cd_contrato, l.cd_loja;



SELECT pg_get_viewdef('public.vw_cliente_negocio'::regclass, true);

-- Contagem -----------------------------------------------------------------
select * from tb_cliente a inner join tb_contrato b
on a.cd_cliente = b.cd_cliente;

select * from tb_contrato a left join tb_cliente b
on a.cd_cliente = b.cd_cliente
where b.cd_cliente is null;

select * from tb_cliente a inner join tb_contrato b
on a.cd_cliente = b.cd_cliente
inner join tb_parcelas c
on b.cd_contrato = c.cd_contrato;

select * from tb_pessoa a inner join tb_cliente b
on a.cd_pessoa = b.cd_pessoa
left join tb_contrato c
on b.cd_cliente = c.cd_cliente
where c.cd_cliente is null;


select * from tb_parcelas a inner join tb_contrato b
on a.cd_contrato = b.cd_contrato
where dt_vencimento < now()
 
select * from tb_contrato
where cd_contrato = 72;


-- Contratos/Parcelas Vencidas ------------------------------------------------------------------------------------------------------------------------
SELECT sum(qtd) AS qtd_parcelas, SUM(vl_parcela) AS vl_parcela, COUNT(*) AS qtd_contratos, SUM(vl_contrato) AS vl_contrato, sum(vl_bruto) AS vl_bruto  from
(SELECT a.cd_contrato, SUM(a.vl_parcela) AS vl_parcela, max(b.vl_bruto) AS vl_bruto, MAX(b.vl_contrato) AS vl_contrato, count(distinct cd_parcela) as qtd
FROM tb_parcelas a INNER JOIN tb_contrato b
ON a.cd_contrato = b.cd_contrato
WHERE a.dt_vencimento < now()::date
AND a.dt_pagamento IS NULL
AND b.cd_status IN (2, 3)
GROUP BY a.cd_contrato) a;

-- Contratos/Parcelas A vencer 30 dias ------------------------------------------------------------------------------------------------------------------------
SELECT sum(qtd) AS qtd_parcelas, SUM(vl_parcela) AS vl_parcela, COUNT(*) AS qtd_contratos, SUM(vl_contrato) AS vl_contrato, sum(vl_bruto) AS vl_bruto  from
(SELECT a.cd_contrato, SUM(a.vl_parcela) AS vl_parcela, max(b.vl_bruto) AS vl_bruto, MAX(b.vl_contrato) AS vl_contrato, count(distinct cd_parcela) as qtd
FROM tb_parcelas a INNER JOIN tb_contrato b
ON a.cd_contrato = b.cd_contrato
WHERE a.dt_vencimento > now()::date and a.dt_vencimento < now()::date+30
AND a.dt_pagamento IS null	
AND b.cd_status IN (2, 3)
GROUP BY a.cd_contrato) a;

select * from tb_parcelas a WHERE a.dt_vencimento < now()::date and a.dt_pagamento IS null
union all
SELECT * FROM tb_parcelas WHERE dt_vencimento > CURRENT_DATE and dt_vencimento < CURRENT_DATE + 30 and dt_pagamento IS null;

select sum(vl_bruto), sum(vl_contrato) from tb_contrato;
--57600.00	57060.00

SELECT sum(vl_parcela) FROM tb_parcelas

SELECT 
       case when dt_vencimento < now()::date and dt_pagamento IS null then sum(vl_parcela) 
            when dt_vencimento > CURRENT_DATE and dt_vencimento < CURRENT_DATE + 30 and dt_pagamento IS null then sum(vl_parcela) end as bb,
       count(*) as qtd FROM tb_parcelas
group by dt_vencimento, dt_pagamento

-- Duplicidades -------------------------------------------------------------
select * from tb_contrato
where cd_cliente in (select cd_cliente from (select cd_cliente, count(*) from tb_contrato
group by cd_cliente
having count(*) > 1) a);

select * from vw_cliente_contrato
where cd_cliente = 17

-- Duplicidades -------------------------------------------------------------
select * from vw_cliente_contrato a inner join tb_loja b
on a.cd_cliente = b.cd_cliente
where b.cd_cliente in (select cd_cliente from (select cd_cliente, count(*) from tb_contrato
group by cd_cliente
having count(*) > 1) a);

-- Exclusão Registros ===================================================================================
BEGIN;
DELETE FROM tb_contrato_documento WHERE cd_contrato = 73;
DELETE FROM tb_contrato_loja WHERE cd_contrato = 73;
DELETE FROM tb_parcelas WHERE cd_contrato = 73;
DELETE FROM tb_contrato WHERE cd_contrato = 73;
DELETE FROM tb_loja WHERE cd_cliente = 17; --AND cd_loja = 49;
DELETE FROM tb_cliente WHERE cd_cliente = 17;
DELETE FROM tb_pessoa WHERE cd_pessoa = 9;

SELECT * FROM tb_contrato_documento WHERE cd_contrato = 73;
SELECT * FROM tb_contrato_loja WHERE cd_contrato = 73;
SELECT * FROM tb_parcelas WHERE cd_contrato = 73;
SELECT * FROM tb_contrato WHERE cd_contrato = 73;
SELECT * FROM tb_loja WHERE cd_cliente = 17;
SELECT * FROM tb_cliente WHERE cd_cliente = 73;
SELECT * FROM tb_pessoa WHERE cd_pessoa = 9;

COMMIT;
--ROLLBACK;
-- ======================================================================================================


-- Produção diária ----------------------------------------------------------------------------


 select * from tb_parcelas
where cast(dt_atualizacao as date) = '2026-11-24'
 
 
select TO_CHAR(dt_vencimento, 'MM-YYYY'), sum(vl_parcela), count(*)
from vw_cobranca_inadimplentes
group by TO_CHAR(dt_vencimento, 'MM-YYYY')


-- ====================================================================================================================================================== *
-- Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc * Ad-Hoc *  
-- ====================================================================================================================================================== *

SELECT confrelid::regclass AS tabela_origem,
       conrelid::regclass AS tabela_dependente,
       conname AS constraint,
       pg_get_constraintdef(oid) AS definicao
FROM pg_constraint
WHERE contype = 'f'
  AND confrelid IN (
      'tb_pessoa'::regclass,
      'tb_cliente'::regclass,
      'tb_loja'::regclass,
      'tb_contrato'::regclass
  )
ORDER BY tabela_origem, tabela_dependente;


SELECT * FROM tb_parcelas WHERE cd_contrato = 78;




-- Contratos sem Loja ---------------------------------------------------------------------------
select * from tb_cliente a left join tb_loja b
on a.cd_cliente = b.cd_cliente
where b.cd_cliente is null

select * from tb_contrato 
where cd_cliente in
(select a.cd_cliente from tb_cliente a left join tb_loja b
on a.cd_cliente = b.cd_cliente
where b.cd_cliente is null)


SELECT a.cd_cliente, a.nm_pessoa, a.nm_responsavel,
       a.cd_contrato, a.nm_status_contrato,
       a.nm_plano_contrato, a.vigencia, a.vl_contrato
FROM vw_cliente_contrato a
WHERE NOT EXISTS (
    SELECT 1 FROM tb_loja b
    WHERE b.cd_cliente = a.cd_cliente
)
ORDER BY a.cd_cliente, a.cd_contrato;



SELECT COUNT(*) FROM public.vw_cliente_negocio;




































