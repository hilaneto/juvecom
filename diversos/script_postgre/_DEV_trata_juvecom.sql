

SELECT table_name FROM information_schema.tables
WHERE table_schema = 'public';

GRANT SELECT, INSERT, UPDATE, DELETE
ON public.vw_cobranca_inadimplentes TO app_juvecom;

GRANT SELECT
ON public.vw_dash_fin TO app_juvecom;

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
select * from tb_encargo_atraso;
select * from tb_desconto_loja;
select * from tb_contrato_loja;
select * from tb_usuario;
select * from tb_usuario_nivel;
select * from tb_cliente_link;
select * from tb_logusuario;
select * from tb_evento_log;

-- Views ---------------------------------------
select * from vw_usuario;
select * from vw_cliente_contrato;
select * from vw_dash_adm;
select * from vw_dash_fin;
select * from vw_cobranca_proximos;
select * from vw_cobranca_inadimplentes;


-- ========================================================================================================================================================= *
-- Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos * Contratos *
-- ========================================================================================================================================================= *

-- Relatório Contrato Status --------------------------------------------------------------------
select a.cd_contrato, a.cd_status_contrato, a.nm_pessoa, b.nm_status, count(*), sum(vl_contrato)
from vw_cliente_contrato a inner join tb_contrato_status b
on a.cd_status_contrato = b.cd_status
group by a.cd_contrato, a.cd_status_contrato, b.nm_status, a.nm_pessoa
order by b.nm_status, a.nm_pessoa, a.cd_status_contrato;



-- ============================================================================================================================================================= *
-- Parcelas Vencidas * Parcelas Vencidas * Parcelas Vencidas * Parcelas Vencidas * Parcelas Vencidas * Parcelas Vencidas * Parcelas Vencidas * Parcelas Vencidas *
-- ============================================================================================================================================================= *

-- Relatório Parcelas Vencidas  ------------------------------------------------------------
select b.cd_contrato, a.Nr_parcela, b.nm_pessoa, dt_vencimento, a.vl_parcela, b.vl_contrato
from tb_parcelas a inner join vw_cliente_contrato b
on a.cd_contrato = b.cd_contrato
WHERE dt_pagamento IS NULL
AND CURRENT_DATE - a.dt_vencimento > 1
AND b.cd_status_contrato  in(2,3)

select * from tb_encargo_atraso;


select * from tb_parcelas
where cd_contrato = 13

select * from vw_cliente_contrato
where cpf_cnpj = '66442594000107'

BEGIN;

ALTER TABLE public.tb_cliente_link
RENAME COLUMN token TO token_hash;

ALTER TABLE public.tb_cliente_link
ALTER COLUMN token_hash TYPE VARCHAR(64)
USING encode(sha256(convert_to(token_hash, 'UTF8')), 'hex');

SELECT COUNT(*) AS total,
       MIN(LENGTH(token_hash)) AS tamanho_minimo,
       MAX(LENGTH(token_hash)) AS tamanho_maximo,
       COUNT(DISTINCT token_hash) AS distintos
FROM public.tb_cliente_link;


select * from vw_cobranca_inadimplentes;

SELECT cd_parcela, cd_contrato, nr_parcela,
       dt_vencimento, vl_parcela, pc_desconto,
       vl_pago, dt_pagamento, dt_atualizacao
FROM public.tb_parcelas
WHERE cd_contrato = 13
ORDER BY nr_parcela;

select * from tb_parcelas;

select * from tb_contrato;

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


-- Pessoa ------------------------------------
INSERT INTO tb_pessoa
(cd_pessoa, tp_pessoa, nm_pessoa, cpf_cnpj, telefone, email, dados, fl_ativo, dt_cadastro, dt_atualizacao)
OVERRIDING SYSTEM VALUE
values
(0, 'F', 'José Hilário Alves Neto', '06478701859', '11 9 7666-0826', 'hilaneto@yahoo.com.br',
 '{"uf":"","cep":"06075260","bairro":"Cipava","cidade":"Osasco","numero":"185","endereco":"Av. Benedito Lopes da Silva","complemento":"casa"}'::jsonb,
 true, '2026-10-22 14:00:10.755-03', '2026-10-29 13:59:52.628-03'),
 
(1, 'F', 'Juvenal Pereira de Souza', '12345678195', '11 98738-5695', 'variedadesjps@gmail.com',
 '{}'::jsonb, true, '2026-10-22 14:00:10.755-03', '2026-10-22 14:00:10.755-03'),

(2, 'F', 'Rosana Myazi', '07355905830', '11 981419541', 'rosanamyazi1966@gmail.com',
 '{"uf":"SP","cep":"02377000","bairro":"HORTO FLORESTAL","cidade":"São Paulo","numero":"802","endereco":"RUA DO HORTO","complemento":"CASA 20"}'::jsonb,
 true, '2026-10-23 13:24:05.779-03', '2026-10-30 11:39:04.569-03');


-- Usuários -----------------------------------
INSERT INTO tb_usuario (cd_pessoa, cd_nivel, login, senha_hash, fl_ativo) values
(0, 0, 'hilaneto', 'scrypt:32768:8:1$4mjPXrerf5DlpXpO$f8a99dcefa0f79ae3731df309f3e64eb24c34d2d252e79bf8ff4c22321e79b26d1238145047ef14d8fd23c381e249b17d2886e9e1256a9cf6bf57576480dcc8f', true),
(1, 1, 'juvenal' , 'scrypt:32768:8:1$zebpNPKMDH6Ck8IR$97ec87e2c1f9f8a67192ef784f86dab8223eb8e5570764ae86cd2cafd557ae1278eb0a9ab8fbc4c0a16c1df6703ae50815d765989e0ca465ff7a35bc5d820ec0', true),
(2, 2, 'rosana'  , 'scrypt:32768:8:1$zebpNPKMDH6Ck8IR$97ec87e2c1f9f8a67192ef784f86dab8223eb8e5570764ae86cd2cafd557ae1278eb0a9ab8fbc4c0a16c1df6703ae50815d765989e0ca465ff7a35bc5d820ec0', true);



-- tb_cliente_link -----------------------------------
select * from tb_cliente_link;

https://juvaecom.jhan.com.br/cadastro/c1aa7182f2ceea105bc1f1e8162e01d7973f74ac7bd7e4bab14b63684d20f864
https://juvaecom.jhan.com.br/cadastro/4gGl8XpUbnxj3HO186EFH-6U4R3-KFGG_fd90gYWZ2s


-- Pessoa-Cliente -----------------------------------
-- Senha inicial cliente: jps123
-- Casa Um Eventos - casa1234
select * from tb_usuario;






-- ===============================================================================================================================================================*
-- Ad_hoc *Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc * Ad_hoc *  
-- ===============================================================================================================================================================*

select * from tb_contrato_status;


SELECT c.cd_contrato, c.cd_status, c.vigencia
FROM tb_contrato c
JOIN tb_contrato_loja cl ON c.cd_contrato = cl.cd_contrato
WHERE cl.cd_cliente = :cd_cliente
AND cl.cd_loja = :cd_loja
AND c.cd_status <> 4;




-- Function fn_atualizar_status_contratos() ----------------------------
CREATE OR REPLACE FUNCTION public.fn_atualizar_status_contratos()
RETURNS TABLE (qtd_inadimplentes integer, qtd_regularizados integer, qtd_liquidados integer) LANGUAGE plpgsql
AS $$
BEGIN
    -- RN-005: Vigente -> Inadimplente
    UPDATE public.tb_contrato c
    SET cd_status = 3, dt_atualizacao = CURRENT_TIMESTAMP
    WHERE c.cd_status = 2
    AND EXISTS (
        SELECT 1 FROM public.tb_parcelas p
        WHERE p.cd_contrato = c.cd_contrato
        AND p.dt_pagamento IS NULL
        AND p.dt_vencimento < CURRENT_DATE - 1);
    GET DIAGNOSTICS qtd_inadimplentes = ROW_COUNT;

    -- RN-008: Vigente ou Inadimplente -> Liquidado
    UPDATE public.tb_contrato c
    SET cd_status = 4, dt_atualizacao = CURRENT_TIMESTAMP
    WHERE c.cd_status IN (2, 3)
    AND upper(c.vigencia) <= CURRENT_DATE
    AND EXISTS (
        SELECT 1 FROM public.tb_parcelas p
        WHERE p.cd_contrato = c.cd_contrato)
    AND NOT EXISTS (
        SELECT 1 FROM public.tb_parcelas p
        WHERE p.cd_contrato = c.cd_contrato
        AND p.dt_pagamento IS NULL);
    GET DIAGNOSTICS qtd_liquidados = ROW_COUNT;

    -- RN-006: Inadimplente -> Vigente
    UPDATE public.tb_contrato c
    SET cd_status = 2, dt_atualizacao = CURRENT_TIMESTAMP
    WHERE c.cd_status = 3
    AND c.vigencia @> CURRENT_DATE
    AND EXISTS (
        SELECT 1 FROM public.tb_parcelas p
        WHERE p.cd_contrato = c.cd_contrato)
    AND NOT EXISTS (
        SELECT 1 FROM public.tb_parcelas p
        WHERE p.cd_contrato = c.cd_contrato
        AND p.dt_pagamento IS NULL
        AND p.dt_vencimento < CURRENT_DATE - 1);
    GET DIAGNOSTICS qtd_regularizados = ROW_COUNT;

    RETURN NEXT;

END;
$$;



-- vw_cliente_negocio ----------------------------------------------------------------------------------------------------
BEGIN;

DROP VIEW public.vw_cliente_negocio;

CREATE VIEW public.vw_cliente_negocio AS
SELECT c.cd_cliente,
       p.cd_pessoa,
       p.nm_pessoa,
       p.cpf_cnpj,
       c.nm_responsavel,
       c.cd_status AS cd_status_cliente,
       sc.nm_status AS nm_status_cliente,
       l.cd_loja,
       l.nm_loja,
       l.shop_id,
       l.url_loja,
       l.fl_ativo AS fl_ativo_loja,
       ct.cd_contrato,
       ct.cd_status AS cd_status_contrato,
       st.nm_status AS nm_status_contrato,
       ct.cd_plano,
       ct.nm_plano AS nm_plano_contrato,
       ct.vigencia,
       ct.vl_contrato
FROM tb_cliente c
JOIN tb_pessoa p ON p.cd_pessoa = c.cd_pessoa
LEFT JOIN tb_cliente_status sc ON sc.cd_status = c.cd_status
LEFT JOIN tb_loja l ON l.cd_cliente = c.cd_cliente
LEFT JOIN tb_contrato_loja cl ON cl.cd_loja = l.cd_loja
    AND cl.cd_cliente = c.cd_cliente
LEFT JOIN tb_contrato ct ON ct.cd_contrato = cl.cd_contrato
LEFT JOIN tb_contrato_status st ON st.cd_status = ct.cd_status;

COMMIT;
-- -----------------------------------------------------------------------------------------------------------------------------------------
select * from vw_cliente_negocio;


-- fn_contrato_validar ---------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.fn_contrato_validar(
    p_cd_cliente bigint,
    p_lojas bigint[],
    p_dt_inicio date,
    p_dt_fim date,
    p_cd_contrato bigint DEFAULT NULL
)
RETURNS boolean
LANGUAGE plpgsql
AS $$
DECLARE
    v_impedimento record;
    v_vigencia daterange;
BEGIN
    -- RN-004: Obrigatoriedade de loja
    IF COALESCE(cardinality(p_lojas), 0) = 0 THEN
        RAISE EXCEPTION 'Selecione pelo menos uma loja.';
    END IF;

    -- Validar vigência
    IF p_dt_inicio IS NULL OR p_dt_fim IS NULL
       OR p_dt_fim < p_dt_inicio THEN
        RAISE EXCEPTION 'Vigência inválida.';
    END IF;

    v_vigencia := daterange(p_dt_inicio, p_dt_fim + 1, '[)');

    -- Bloqueio transacional das lojas
    PERFORM l.cd_loja FROM public.tb_loja l
    WHERE l.cd_cliente = p_cd_cliente
    AND l.cd_loja = ANY(p_lojas)
    ORDER BY l.cd_loja
    FOR UPDATE;

    -- Validar relacionamento cliente/loja
    IF EXISTS (
        SELECT 1 FROM unnest(p_lojas) AS x(cd_loja)
        WHERE NOT EXISTS (
            SELECT 1 FROM public.tb_loja l
            WHERE l.cd_loja = x.cd_loja
            AND l.cd_cliente = p_cd_cliente
        )
    ) THEN
        RAISE EXCEPTION 'Existem lojas inválidas para este cliente.';
    END IF;

    -- RN-007 e RN-002: Impedimento por status
    SELECT c.cd_contrato, l.nm_loja, s.nm_status
    INTO v_impedimento
    FROM public.tb_contrato c
    JOIN public.tb_contrato_loja cl USING (cd_contrato)
    JOIN public.tb_loja l ON l.cd_loja = cl.cd_loja
    JOIN public.tb_contrato_status s ON s.cd_status = c.cd_status
    WHERE cl.cd_cliente = p_cd_cliente
    AND cl.cd_loja = ANY(p_lojas)
    AND c.cd_contrato IS DISTINCT FROM p_cd_contrato
    AND c.cd_status NOT IN (4, 5)
    ORDER BY c.cd_contrato
    LIMIT 1;

    IF FOUND THEN
        RAISE EXCEPTION
            'Loja % possui contrato impeditivo nº % (%).',
            v_impedimento.nm_loja,
            v_impedimento.cd_contrato,
            v_impedimento.nm_status;
    END IF;

    -- RN-001: Sobreposição de vigência
    SELECT c.cd_contrato, l.nm_loja, c.vigencia
    INTO v_impedimento
    FROM public.tb_contrato c
    JOIN public.tb_contrato_loja cl USING (cd_contrato)
    JOIN public.tb_loja l ON l.cd_loja = cl.cd_loja
    WHERE cl.cd_cliente = p_cd_cliente
    AND cl.cd_loja = ANY(p_lojas)
    AND c.cd_contrato IS DISTINCT FROM p_cd_contrato
    AND c.cd_status <> 5
    AND c.vigencia && v_vigencia
    ORDER BY c.cd_contrato
    LIMIT 1;

    IF FOUND THEN
        RAISE EXCEPTION
            'Loja % possui sobreposição com o contrato nº % (%).',
            v_impedimento.nm_loja,
            v_impedimento.cd_contrato,
            v_impedimento.vigencia;
    END IF;

    RETURN TRUE;
END;
$$;
-- ---------------------------------------------------------------------------------------------------------------------

SELECT cd_cliente, cd_loja, nm_loja,
       cd_contrato, cd_status_contrato,
       nm_status_contrato, vigencia
FROM public.vw_cliente_negocio
WHERE cd_cliente = 2 AND cd_loja = 2;

SELECT public.fn_contrato_validar(
    2,
    ARRAY[2]::bigint[],
    CURRENT_DATE,
    CURRENT_DATE + 90
);


SELECT DISTINCT cd_loja, nm_loja, shop_id
FROM vw_cliente_negocio
WHERE cd_cliente = 4
AND cd_loja IS NOT NULL;

SELECT cd_loja, nm_loja, shop_id
FROM vw_cliente_negocio
WHERE cd_contrato = 6;

select * from tb_loja;


select * from fn_listar_contratos();

select * from fn_listar_clientes(4);

select * from tb_cliente;

SELECT pg_get_viewdef('public.vw_cliente_negocio'::regclass, TRUE);

porque manter a fn_listar_contratos() e fn_listar_clientes()
se a vw_cliente_contrato contempla tudo que precisamos



select * from fn_listar_contratos();

select cd_cliente, nm_pessoa, nm_status_contrato from vw_cliente_contrato
WHERE cd_status_cliente = 4;

SELECT c.cd_cliente, p.nm_pessoa
    FROM public.tb_cliente c
    JOIN public.tb_pessoa p ON p.cd_pessoa = c.cd_pessoa
    WHERE c.cd_status = 4;



-- **************   Testes controlados Contratos Anti-Duplicidade ******************************

BEGIN;

CREATE TEMP TABLE tmp_juv031_ad (
    teste varchar(10) PRIMARY KEY,
    descricao varchar(150),
    esperado boolean NOT NULL,
    obtido boolean,
    mensagem text
) ON COMMIT PRESERVE ROWS;


INSERT INTO tmp_juv031_ad (teste, descricao, esperado)
VALUES
('T01', 'Loja sem contrato', TRUE),
('T02', 'Contrato sem assinatura', FALSE),
('T03', 'Contrato vigente com sobreposicao', FALSE),
('T04', 'Contrato vigente sem sobreposicao', FALSE),
('T05', 'Contrato inadimplente com vigencia encerrada', FALSE),
('T06', 'Contrato liquidado sem sobreposicao', TRUE),
('T07', 'Contrato liquidado com sobreposicao', FALSE),
('T08', 'Contrato cancelado com sobreposicao', TRUE),
('T09', 'Nenhuma loja selecionada', FALSE),
('T10', 'Loja pertencente a outro cliente', FALSE),
('T11', 'Alteracao do proprio contrato', TRUE),
('T12', 'Vigencia invalida', FALSE),
('T13', 'Multiplas lojas, uma impeditiva', FALSE),
('T14', 'Multiplas lojas, todas permitidas', TRUE),
('T15', 'Historico liquidado e inadimplente', FALSE);

select * from tmp_juv031_ad;


DO $$
DECLARE
    v_loja1 bigint;
    v_loja2 bigint;
    v_contrato bigint;
    v_contrato2 bigint;
    v_cliente bigint := 2;
    v_plano bigint := 2;
    v_lojas bigint[];
    v_inicio date;
    v_fim date;
    v_edicao bigint;
    v_resultado boolean;
    v_mensagem text;
    r record;
BEGIN

    -- Criar lojas exclusivas para os testes
    INSERT INTO tb_loja (cd_cliente, nm_loja)
    VALUES (v_cliente, 'JUV-031-AD-LOJA-01')
    RETURNING cd_loja INTO v_loja1;

    INSERT INTO tb_loja (cd_cliente, nm_loja)
    VALUES (v_cliente, 'JUV-031-AD-LOJA-02')
    RETURNING cd_loja INTO v_loja2;

    -- Criar contrato ficticio principal
    INSERT INTO tb_contrato (
        cd_cliente, cd_plano, cd_status, nm_plano,
        vigencia, vl_bruto, vl_contrato, ds_observacao
    )
    VALUES (
        v_cliente, v_plano, 1, 'Safira',
        daterange(CURRENT_DATE - 30, CURRENT_DATE + 30, '[)'),
        100.00, 100.00, 'JUV-031-AD-01'
    )
    RETURNING cd_contrato INTO v_contrato;

    -- Criar segundo contrato ficticio
    INSERT INTO tb_contrato (
        cd_cliente, cd_plano, cd_status, nm_plano,
        vigencia, vl_bruto, vl_contrato, ds_observacao
    )
    VALUES (
        v_cliente, v_plano, 3, 'Safira',
        daterange(CURRENT_DATE - 120, CURRENT_DATE - 60, '[)'),
        100.00, 100.00, 'JUV-031-AD-02'
    )
    RETURNING cd_contrato INTO v_contrato2;

    FOR r IN
        SELECT * FROM tmp_juv031_ad ORDER BY teste
    LOOP

        -- Restaurar as condicoes iniciais
        DELETE FROM tb_contrato_loja
        WHERE cd_contrato IN (v_contrato, v_contrato2);

        UPDATE tb_contrato
        SET cd_status = 1,
            vigencia = daterange(
                CURRENT_DATE - 30, CURRENT_DATE + 30, '[)'
            )
        WHERE cd_contrato = v_contrato;

        v_lojas := ARRAY[v_loja1];
        v_inicio := CURRENT_DATE;
        v_fim := CURRENT_DATE + 90;
        v_edicao := NULL;

        -- Vinculo principal, exceto nos cenarios sem contrato
        IF r.teste NOT IN ('T01', 'T14') THEN
            INSERT INTO tb_contrato_loja
                (cd_contrato, cd_loja, cd_cliente)
            VALUES (v_contrato, v_loja1, v_cliente);
        END IF;

        CASE r.teste

            WHEN 'T02' THEN
                UPDATE tb_contrato SET cd_status = 1
                WHERE cd_contrato = v_contrato;

            WHEN 'T03' THEN
                UPDATE tb_contrato SET cd_status = 2
                WHERE cd_contrato = v_contrato;

            WHEN 'T04' THEN
                UPDATE tb_contrato SET cd_status = 2
                WHERE cd_contrato = v_contrato;

                v_inicio := CURRENT_DATE + 60;
                v_fim := CURRENT_DATE + 150;

            WHEN 'T05' THEN
                UPDATE tb_contrato
                SET cd_status = 3,
                    vigencia = daterange(
                        CURRENT_DATE - 90, CURRENT_DATE - 30, '[)'
                    )
                WHERE cd_contrato = v_contrato;

            WHEN 'T06' THEN
                UPDATE tb_contrato
                SET cd_status = 4,
                    vigencia = daterange(
                        CURRENT_DATE - 90, CURRENT_DATE, '[)'
                    )
                WHERE cd_contrato = v_contrato;

            WHEN 'T07' THEN
                UPDATE tb_contrato
                SET cd_status = 4,
                    vigencia = daterange(
                        CURRENT_DATE - 90, CURRENT_DATE, '[)'
                    )
                WHERE cd_contrato = v_contrato;

                v_inicio := CURRENT_DATE - 10;

            WHEN 'T08' THEN
                UPDATE tb_contrato SET cd_status = 5
                WHERE cd_contrato = v_contrato;

            WHEN 'T09' THEN
                v_lojas := ARRAY[]::bigint[];

            WHEN 'T10' THEN
                SELECT ARRAY[cd_loja] INTO v_lojas
                FROM tb_loja
                WHERE cd_cliente <> v_cliente
                ORDER BY cd_loja LIMIT 1;

            WHEN 'T11' THEN
                v_edicao := v_contrato;

            WHEN 'T12' THEN
                v_fim := CURRENT_DATE - 1;

            WHEN 'T13' THEN
                v_lojas := ARRAY[v_loja1, v_loja2];

            WHEN 'T14' THEN
                v_lojas := ARRAY[v_loja1, v_loja2];

            WHEN 'T15' THEN
                UPDATE tb_contrato
                SET cd_status = 4,
                    vigencia = daterange(
                        CURRENT_DATE - 60, CURRENT_DATE, '[)'
                    )
                WHERE cd_contrato = v_contrato;

                INSERT INTO tb_contrato_loja
                    (cd_contrato, cd_loja, cd_cliente)
                VALUES (v_contrato2, v_loja1, v_cliente);

            ELSE
                NULL;

        END CASE;

        -- Executar a validacao e capturar impedimentos
        BEGIN

            v_resultado := public.fn_contrato_validar(
                v_cliente, v_lojas, v_inicio, v_fim, v_edicao
            );

            v_mensagem := 'Contratacao permitida';

        EXCEPTION
            WHEN raise_exception THEN
                v_resultado := FALSE;
                v_mensagem := SQLERRM;
        END;

        UPDATE tmp_juv031_ad
        SET obtido = v_resultado, mensagem = v_mensagem
        WHERE teste = r.teste;

    END LOOP;
END;
$$;



SELECT teste, descricao, esperado, obtido,
       CASE WHEN esperado = obtido
            THEN 'PASSOU' ELSE 'FALHOU' END AS resultado,
       mensagem
FROM tmp_juv031_ad
ORDER BY teste;


ROLLBACK;

SELECT COUNT(*) FROM tb_contrato
WHERE ds_observacao LIKE 'JUV-031-AD-%';

SELECT COUNT(*) FROM tb_loja
WHERE nm_loja LIKE 'JUV-031-AD-%';



SELECT pg_backend_pid();
-- 2489762

BEGIN;
SELECT public.fn_contrato_validar(
    2, ARRAY[2]::bigint[],
    CURRENT_DATE, CURRENT_DATE + 90
);


-- -----------------
BEGIN;
SET LOCAL lock_timeout = '5s';
SELECT public.fn_contrato_validar(
    2, ARRAY[2]::bigint[],
    CURRENT_DATE, CURRENT_DATE + 90
);

true


SELECT pid, state, wait_event_type, wait_event,
       pg_blocking_pids(pid) AS bloqueadores
FROM pg_stat_activity
WHERE pid IN (2489762, 2490229);

ROLLBACK;


BEGIN ISOLATION LEVEL READ COMMITTED;

SELECT public.fn_contrato_validar(
    2, ARRAY[2]::bigint[],
    CURRENT_DATE, CURRENT_DATE + 90
);


WITH novo AS (
    INSERT INTO tb_contrato (
        cd_cliente, cd_plano, cd_status, nm_plano,
        vigencia, vl_bruto, vl_contrato, ds_observacao
    )
    VALUES (
        2, 2, 1, 'Safira',
        daterange(CURRENT_DATE, CURRENT_DATE + 91, '[)'),
        100.00, 100.00, 'JUV-031-CONCORRENCIA'
    )
    RETURNING cd_contrato
)
INSERT INTO tb_contrato_loja (cd_contrato, cd_loja, cd_cliente)
SELECT cd_contrato, 2, 2 FROM novo
RETURNING cd_contrato;

COMMIT;


BEGIN;

DELETE FROM tb_contrato_loja WHERE cd_contrato = 32;

DELETE FROM tb_contrato
WHERE cd_contrato = 32
AND ds_observacao = 'JUV-031-CONCORRENCIA';

COMMIT;


SELECT * FROM tb_contrato WHERE cd_contrato = 32;


SELECT * FROM public.vw_cliente_negocio
WHERE cd_cliente = 2;


SELECT * FROM public.tb_contrato_loja
WHERE cd_loja = 2;

SELECT c.cd_contrato, c.cd_cliente, l.cd_loja,
       c.nm_plano, c.cd_status, c.vigencia, c.vl_contrato
FROM public.tb_contrato c
INNER JOIN public.tb_contrato_loja l USING (cd_contrato)
WHERE l.cd_loja = 2;

SELECT c.cd_contrato, c.cd_cliente, l.cd_loja,
       c.cd_status, c.vigencia, c.vl_contrato
FROM public.tb_contrato c
INNER JOIN public.tb_contrato_loja l USING (cd_contrato)
WHERE l.cd_loja = 2;



select * from tb_contrato;

select * from vw_cliente_negocio;


SELECT cd_contrato, cd_cliente, cd_status, nm_plano, vigencia
FROM public.tb_contrato
ORDER BY cd_contrato;

SELECT c.cd_contrato, c.cd_cliente, c.cd_status, c.nm_plano
FROM public.tb_contrato c
WHERE NOT EXISTS (
    SELECT 1 FROM public.tb_contrato_loja l
    WHERE l.cd_contrato = c.cd_contrato
)
ORDER BY c.cd_contrato;


SELECT c.cd_contrato, c.cd_cliente, c.cd_status, c.nm_plano
FROM public.tb_contrato c
WHERE NOT EXISTS (
    SELECT 1 FROM public.tb_contrato_loja l
    WHERE l.cd_contrato = c.cd_contrato
)
ORDER BY c.cd_contrato;

