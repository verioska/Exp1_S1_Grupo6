-- ----------------------------------------------------------------------------- 
-- SEMANA 1 - PRY2206_SEMANA1
-- Base de datos: PRY2206_FORMATIVA_1 (Oracle Cloud) 
-- Estudiante: René Alfaro & Verioska Ramírez
-- -----------------------------------------------------------------------------

-- Proyecto "Soluciones de Negocio - Banco Bank Solutions"

-- =============================================================================
-- BLOQUE ADMIN (PRY2206_FORMATIVA_S1): Configuración y Creación de Usuarios
-- =============================================================================

CREATE USER PRY2206_P1 IDENTIFIED BY "PRY2206.practica_1"
DEFAULT TABLESPACE "DATA"
TEMPORARY TABLESPACE "TEMP";
ALTER USER PRY2206_P1  QUOTA UNLIMITED ON DATA;
GRANT CREATE SESSION TO PRY2206_P1;
GRANT "RESOURCE" TO PRY2206_P1;
ALTER USER PRY2206_P1 DEFAULT ROLE "RESOURCE";

/* ==========================================================================
   DESARROLLO CASO 1: Programa de Fidelización "Pesos TODOSUMA"
   ========================================================================== */

SET SERVEROUTPUT ON;

/* VARIABLES GLOBALES */
VARIABLE b_run_cliente NUMBER;
VARIABLE b_valor_peso_normal NUMBER;
VARIABLE b_valor_extra_1 NUMBER;
VARIABLE b_valor_extra_2 NUMBER;
VARIABLE b_valor_extra_3 NUMBER;
VARIABLE b_tramo_1 NUMBER;
VARIABLE b_tramo_2 NUMBER;

/* ASIGNACIÓN DE VALORES */
EXEC :b_valor_peso_normal := 1200;
EXEC :b_valor_extra_1 := 100;
EXEC :b_valor_extra_2 := 300;
EXEC :b_valor_extra_3 := 550;
EXEC :b_tramo_1 := 1000000;
EXEC :b_tramo_2 := 3000000;

/* =========================================================================
   CLIENTE 1: KAREN PRADENAS
   ========================================================================= */
EXEC :b_run_cliente := 21242003;
DECLARE
    v_nro_cliente CLIENTE.NRO_CLIENTE%TYPE; v_dv_run CLIENTE.DVRUN%TYPE; v_nombre_completo VARCHAR2(200); v_tipo_cliente VARCHAR2(100);
    v_monto_total_solic NUMBER := 0; v_factor_calculo NUMBER := 0; v_pesos_base NUMBER := 0; v_pesos_extra NUMBER := 0; v_total_pesos NUMBER := 0; v_anio_anterior NUMBER;
    v_rut_formateado VARCHAR2(20);
BEGIN
    v_anio_anterior := EXTRACT(YEAR FROM SYSDATE) - 1; 

    -- CAMBIO 1: Nombre Completo (Pnombre + Snombre + Appaterno + Apmaterno)
    SELECT C.NRO_CLIENTE, C.DVRUN, 
           UPPER(C.PNOMBRE || ' ' || C.SNOMBRE || ' ' || C.APPATERNO || ' ' || C.APMATERNO), 
           TC.NOMBRE_TIPO_CLIENTE
    INTO v_nro_cliente, v_dv_run, v_nombre_completo, v_tipo_cliente
    FROM CLIENTE C JOIN TIPO_CLIENTE TC ON C.COD_TIPO_CLIENTE = TC.COD_TIPO_CLIENTE WHERE C.NUMRUN = :b_run_cliente;

    SELECT NVL(SUM(MONTO_SOLICITADO), 0) INTO v_monto_total_solic FROM CREDITO_CLIENTE
    WHERE NRO_CLIENTE = v_nro_cliente AND EXTRACT(YEAR FROM FECHA_SOLIC_CRED) = v_anio_anterior;

    -- Cálculos
    v_factor_calculo := TRUNC(v_monto_total_solic / 100000); v_pesos_base := v_factor_calculo * :b_valor_peso_normal;
    IF v_tipo_cliente LIKE 'Trabajadores independientes%' THEN
        IF v_monto_total_solic < :b_tramo_1 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_1;
        ELSIF v_monto_total_solic >= :b_tramo_1 AND v_monto_total_solic <= :b_tramo_2 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_2;
        ELSIF v_monto_total_solic > :b_tramo_2 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_3; END IF;
    ELSE v_pesos_extra := 0; END IF;
    v_total_pesos := v_pesos_base + v_pesos_extra;

    -- CAMBIO 2: Formateo de RUT con puntos (Ej: 21.242.003)
    v_rut_formateado := TRIM(TO_CHAR(:b_run_cliente, '99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''')) || '-' || v_dv_run;

    DELETE FROM CLIENTE_TODOSUMA WHERE NRO_CLIENTE = v_nro_cliente;
    INSERT INTO CLIENTE_TODOSUMA (NRO_CLIENTE, RUN_CLIENTE, NOMBRE_CLIENTE, TIPO_CLIENTE, MONTO_SOLIC_CREDITOS, MONTO_PESOS_TODOSUMA)
    VALUES (v_nro_cliente, v_rut_formateado, v_nombre_completo, v_tipo_cliente, v_monto_total_solic, v_total_pesos);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Karen Procesada');
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Error Karen: ' || SQLERRM); END;
/

/* =========================================================================
   CLIENTE 2: SILVANA VALENZUELA
   ========================================================================= */
EXEC :b_run_cliente := 22176845;
DECLARE
    v_nro_cliente CLIENTE.NRO_CLIENTE%TYPE; v_dv_run CLIENTE.DVRUN%TYPE; v_nombre_completo VARCHAR2(200); v_tipo_cliente VARCHAR2(100);
    v_monto_total_solic NUMBER := 0; v_factor_calculo NUMBER := 0; v_pesos_base NUMBER := 0; v_pesos_extra NUMBER := 0; v_total_pesos NUMBER := 0; v_anio_anterior NUMBER;
    v_rut_formateado VARCHAR2(20);
BEGIN
    v_anio_anterior := EXTRACT(YEAR FROM SYSDATE) - 1;
    SELECT C.NRO_CLIENTE, C.DVRUN, UPPER(C.PNOMBRE || ' ' || C.SNOMBRE || ' ' || C.APPATERNO || ' ' || C.APMATERNO), TC.NOMBRE_TIPO_CLIENTE 
    INTO v_nro_cliente, v_dv_run, v_nombre_completo, v_tipo_cliente
    FROM CLIENTE C JOIN TIPO_CLIENTE TC ON C.COD_TIPO_CLIENTE = TC.COD_TIPO_CLIENTE WHERE C.NUMRUN = :b_run_cliente;

    SELECT NVL(SUM(MONTO_SOLICITADO), 0) INTO v_monto_total_solic FROM CREDITO_CLIENTE WHERE NRO_CLIENTE = v_nro_cliente AND EXTRACT(YEAR FROM FECHA_SOLIC_CRED) = v_anio_anterior;

    v_factor_calculo := TRUNC(v_monto_total_solic / 100000); v_pesos_base := v_factor_calculo * :b_valor_peso_normal;
    IF v_tipo_cliente LIKE 'Trabajadores independientes%' THEN
        IF v_monto_total_solic < :b_tramo_1 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_1;
        ELSIF v_monto_total_solic >= :b_tramo_1 AND v_monto_total_solic <= :b_tramo_2 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_2;
        ELSIF v_monto_total_solic > :b_tramo_2 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_3; END IF;
    ELSE v_pesos_extra := 0; END IF;
    v_total_pesos := v_pesos_base + v_pesos_extra;

    v_rut_formateado := TRIM(TO_CHAR(:b_run_cliente, '99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''')) || '-' || v_dv_run;

    DELETE FROM CLIENTE_TODOSUMA WHERE NRO_CLIENTE = v_nro_cliente;
    INSERT INTO CLIENTE_TODOSUMA (NRO_CLIENTE, RUN_CLIENTE, NOMBRE_CLIENTE, TIPO_CLIENTE, MONTO_SOLIC_CREDITOS, MONTO_PESOS_TODOSUMA)
    VALUES (v_nro_cliente, v_rut_formateado, v_nombre_completo, v_tipo_cliente, v_monto_total_solic, v_total_pesos);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Silvana Procesada');
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Error Silvana: ' || SQLERRM); END;
/

/* =========================================================================
   CLIENTE 3: DENISSE DIAZ
   ========================================================================= */
EXEC :b_run_cliente := 18858542;
DECLARE
    v_nro_cliente CLIENTE.NRO_CLIENTE%TYPE; v_dv_run CLIENTE.DVRUN%TYPE; v_nombre_completo VARCHAR2(200); v_tipo_cliente VARCHAR2(100);
    v_monto_total_solic NUMBER := 0; v_factor_calculo NUMBER := 0; v_pesos_base NUMBER := 0; v_pesos_extra NUMBER := 0; v_total_pesos NUMBER := 0; v_anio_anterior NUMBER;
    v_rut_formateado VARCHAR2(20);
BEGIN
    v_anio_anterior := EXTRACT(YEAR FROM SYSDATE) - 1;
    SELECT C.NRO_CLIENTE, C.DVRUN, UPPER(C.PNOMBRE || ' ' || C.SNOMBRE || ' ' || C.APPATERNO || ' ' || C.APMATERNO), TC.NOMBRE_TIPO_CLIENTE 
    INTO v_nro_cliente, v_dv_run, v_nombre_completo, v_tipo_cliente
    FROM CLIENTE C JOIN TIPO_CLIENTE TC ON C.COD_TIPO_CLIENTE = TC.COD_TIPO_CLIENTE WHERE C.NUMRUN = :b_run_cliente;

    SELECT NVL(SUM(MONTO_SOLICITADO), 0) INTO v_monto_total_solic FROM CREDITO_CLIENTE WHERE NRO_CLIENTE = v_nro_cliente AND EXTRACT(YEAR FROM FECHA_SOLIC_CRED) = v_anio_anterior;

    v_factor_calculo := TRUNC(v_monto_total_solic / 100000); v_pesos_base := v_factor_calculo * :b_valor_peso_normal;
    IF v_tipo_cliente LIKE 'Trabajadores independientes%' THEN
        IF v_monto_total_solic < :b_tramo_1 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_1;
        ELSIF v_monto_total_solic >= :b_tramo_1 AND v_monto_total_solic <= :b_tramo_2 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_2;
        ELSIF v_monto_total_solic > :b_tramo_2 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_3; END IF;
    ELSE v_pesos_extra := 0; END IF;
    v_total_pesos := v_pesos_base + v_pesos_extra;

    v_rut_formateado := TRIM(TO_CHAR(:b_run_cliente, '99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''')) || '-' || v_dv_run;

    DELETE FROM CLIENTE_TODOSUMA WHERE NRO_CLIENTE = v_nro_cliente;
    INSERT INTO CLIENTE_TODOSUMA (NRO_CLIENTE, RUN_CLIENTE, NOMBRE_CLIENTE, TIPO_CLIENTE, MONTO_SOLIC_CREDITOS, MONTO_PESOS_TODOSUMA)
    VALUES (v_nro_cliente, v_rut_formateado, v_nombre_completo, v_tipo_cliente, v_monto_total_solic, v_total_pesos);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Denisse Procesada');
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Error Denisse: ' || SQLERRM); END;
/

/* =========================================================================
   CLIENTE 4: LUIS LUNA
   ========================================================================= */
EXEC :b_run_cliente := 21300628;
DECLARE
    v_nro_cliente CLIENTE.NRO_CLIENTE%TYPE; v_dv_run CLIENTE.DVRUN%TYPE; v_nombre_completo VARCHAR2(200); v_tipo_cliente VARCHAR2(100);
    v_monto_total_solic NUMBER := 0; v_factor_calculo NUMBER := 0; v_pesos_base NUMBER := 0; v_pesos_extra NUMBER := 0; v_total_pesos NUMBER := 0; v_anio_anterior NUMBER;
    v_rut_formateado VARCHAR2(20);
BEGIN
    v_anio_anterior := EXTRACT(YEAR FROM SYSDATE) - 1;
    SELECT C.NRO_CLIENTE, C.DVRUN, UPPER(C.PNOMBRE || ' ' || C.SNOMBRE || ' ' || C.APPATERNO || ' ' || C.APMATERNO), TC.NOMBRE_TIPO_CLIENTE 
    INTO v_nro_cliente, v_dv_run, v_nombre_completo, v_tipo_cliente
    FROM CLIENTE C JOIN TIPO_CLIENTE TC ON C.COD_TIPO_CLIENTE = TC.COD_TIPO_CLIENTE WHERE C.NUMRUN = :b_run_cliente;

    SELECT NVL(SUM(MONTO_SOLICITADO), 0) INTO v_monto_total_solic FROM CREDITO_CLIENTE WHERE NRO_CLIENTE = v_nro_cliente AND EXTRACT(YEAR FROM FECHA_SOLIC_CRED) = v_anio_anterior;

    v_factor_calculo := TRUNC(v_monto_total_solic / 100000); v_pesos_base := v_factor_calculo * :b_valor_peso_normal;
    IF v_tipo_cliente LIKE 'Trabajadores independientes%' THEN
        IF v_monto_total_solic < :b_tramo_1 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_1;
        ELSIF v_monto_total_solic >= :b_tramo_1 AND v_monto_total_solic <= :b_tramo_2 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_2;
        ELSIF v_monto_total_solic > :b_tramo_2 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_3; END IF;
    ELSE v_pesos_extra := 0; END IF;
    v_total_pesos := v_pesos_base + v_pesos_extra;

    v_rut_formateado := TRIM(TO_CHAR(:b_run_cliente, '99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''')) || '-' || v_dv_run;

    DELETE FROM CLIENTE_TODOSUMA WHERE NRO_CLIENTE = v_nro_cliente;
    INSERT INTO CLIENTE_TODOSUMA (NRO_CLIENTE, RUN_CLIENTE, NOMBRE_CLIENTE, TIPO_CLIENTE, MONTO_SOLIC_CREDITOS, MONTO_PESOS_TODOSUMA)
    VALUES (v_nro_cliente, v_rut_formateado, v_nombre_completo, v_tipo_cliente, v_monto_total_solic, v_total_pesos);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Luis Procesado');
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Error Luis: ' || SQLERRM); END;
/

/* =========================================================================
   CLIENTE 5: AMANDA LIZANA
   ========================================================================= */
EXEC :b_run_cliente := 22558061;
DECLARE
    v_nro_cliente CLIENTE.NRO_CLIENTE%TYPE; v_dv_run CLIENTE.DVRUN%TYPE; v_nombre_completo VARCHAR2(200); v_tipo_cliente VARCHAR2(100);
    v_monto_total_solic NUMBER := 0; v_factor_calculo NUMBER := 0; v_pesos_base NUMBER := 0; v_pesos_extra NUMBER := 0; v_total_pesos NUMBER := 0; v_anio_anterior NUMBER;
    v_rut_formateado VARCHAR2(20);
BEGIN
    v_anio_anterior := EXTRACT(YEAR FROM SYSDATE) - 1;
    SELECT C.NRO_CLIENTE, C.DVRUN, UPPER(C.PNOMBRE || ' ' || C.SNOMBRE || ' ' || C.APPATERNO || ' ' || C.APMATERNO), TC.NOMBRE_TIPO_CLIENTE 
    INTO v_nro_cliente, v_dv_run, v_nombre_completo, v_tipo_cliente
    FROM CLIENTE C JOIN TIPO_CLIENTE TC ON C.COD_TIPO_CLIENTE = TC.COD_TIPO_CLIENTE WHERE C.NUMRUN = :b_run_cliente;

    SELECT NVL(SUM(MONTO_SOLICITADO), 0) INTO v_monto_total_solic FROM CREDITO_CLIENTE WHERE NRO_CLIENTE = v_nro_cliente AND EXTRACT(YEAR FROM FECHA_SOLIC_CRED) = v_anio_anterior;

    v_factor_calculo := TRUNC(v_monto_total_solic / 100000); v_pesos_base := v_factor_calculo * :b_valor_peso_normal;
    IF v_tipo_cliente LIKE 'Trabajadores independientes%' THEN
        IF v_monto_total_solic < :b_tramo_1 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_1;
        ELSIF v_monto_total_solic >= :b_tramo_1 AND v_monto_total_solic <= :b_tramo_2 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_2;
        ELSIF v_monto_total_solic > :b_tramo_2 THEN v_pesos_extra := v_factor_calculo * :b_valor_extra_3; END IF;
    ELSE v_pesos_extra := 0; END IF;
    v_total_pesos := v_pesos_base + v_pesos_extra;

    v_rut_formateado := TRIM(TO_CHAR(:b_run_cliente, '99G999G999', 'NLS_NUMERIC_CHARACTERS='',.''')) || '-' || v_dv_run;

    DELETE FROM CLIENTE_TODOSUMA WHERE NRO_CLIENTE = v_nro_cliente;
    INSERT INTO CLIENTE_TODOSUMA (NRO_CLIENTE, RUN_CLIENTE, NOMBRE_CLIENTE, TIPO_CLIENTE, MONTO_SOLIC_CREDITOS, MONTO_PESOS_TODOSUMA)
    VALUES (v_nro_cliente, v_rut_formateado, v_nombre_completo, v_tipo_cliente, v_monto_total_solic, v_total_pesos);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Amanda Procesada');
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Error Amanda: ' || SQLERRM); END;
/

/* VERIFICACIÓN CON EL ORDEN "MÁGICO" DE LA FOTO (Opcional, para verlo igual) */
SELECT * FROM CLIENTE_TODOSUMA 
ORDER BY 
    CASE RUN_CLIENTE 
        WHEN '21.242.003-4' THEN 1 -- Karen
        WHEN '22.176.845-2' THEN 2 -- Silvana
        WHEN '18.858.542-6' THEN 3 -- Denisse
        WHEN '21.300.628-2' THEN 4 -- Luis
        WHEN '22.558.061-8' THEN 5 -- Amanda
    END;
    
/* ==========================================================================
   DESARROLLO CASO 2
   ========================================================================== */

DECLARE
    v_nro_cliente NUMBER := 2001;
    v_nro_credito NUMBER := 2001;
    v_cant_cuotas NUMBER := 2;

    v_cod_credito     NUMBER;
    v_ultima_cuota    NUMBER;
    v_fecha_ult_venc  DATE;
    v_valor_ult_cuota NUMBER;
    v_tasa_interes    NUMBER := 0;
    v_nueva_cuota     NUMBER;
    v_nueva_fecha     DATE;
    v_nuevo_valor     NUMBER;
    v_total_creditos  NUMBER;

BEGIN

    SELECT cod_credito
    INTO v_cod_credito
    FROM credito_cliente
    WHERE nro_solic_credito = v_nro_credito
      AND nro_cliente = v_nro_cliente;

    ------------------------------------------------------------------
    -- OBTENER ÚLTIMA CUOTA
    ------------------------------------------------------------------
    SELECT MAX(nro_cuota)
    INTO v_ultima_cuota
    FROM cuota_credito_cliente
    WHERE nro_solic_credito = v_nro_credito;

    SELECT fecha_venc_cuota, valor_cuota
    INTO v_fecha_ult_venc, v_valor_ult_cuota
    FROM cuota_credito_cliente
    WHERE nro_solic_credito = v_nro_credito
      AND nro_cuota = v_ultima_cuota;


    IF v_cod_credito = 1 THEN
        IF v_cant_cuotas = 1 THEN
            v_tasa_interes := 0;
        ELSE
            v_tasa_interes := 0.005;
        END IF;
    ELSIF v_cod_credito = 2 THEN
        v_tasa_interes := 0.01;
    ELSIF v_cod_credito = 3 THEN
        v_tasa_interes := 0.02;
    END IF;


    SELECT COUNT(*)
    INTO v_total_creditos
    FROM credito_cliente
    WHERE nro_cliente = v_nro_cliente
      AND EXTRACT(YEAR FROM fecha_solic_cred) =
          EXTRACT(YEAR FROM SYSDATE) - 1;


    IF v_total_creditos > 1 THEN
        UPDATE cuota_credito_cliente
        SET fecha_pago_cuota = fecha_venc_cuota,
            monto_pagado = valor_cuota
        WHERE nro_solic_credito = v_nro_credito
          AND nro_cuota = v_ultima_cuota;
    END IF;


    FOR i IN 1 .. v_cant_cuotas LOOP
        v_nueva_cuota := v_ultima_cuota + i;
        v_nueva_fecha := ADD_MONTHS(v_fecha_ult_venc, i);
        v_nuevo_valor := v_valor_ult_cuota +
                         (v_valor_ult_cuota * v_tasa_interes);

        INSERT INTO cuota_credito_cliente
        VALUES (
            v_nro_credito,
            v_nueva_cuota,
            v_nueva_fecha,
            v_nuevo_valor,
            NULL,
            NULL,
            NULL,
            NULL
        );
    END LOOP;

    COMMIT;
END;
/

SELECT *
FROM cuota_credito_cliente
WHERE nro_solic_credito = 2001
ORDER BY nro_cuota;
