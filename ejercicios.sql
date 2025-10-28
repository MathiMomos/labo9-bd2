-- 1. Ejercicio 1 – Control básico de transacciones
SET SERVEROUTPUT ON;

BEGIN
    UPDATE employees
    SET salary = salary * 1.10
    WHERE department_id = 90;

    SAVEPOINT punto1;

    UPDATE employees
    SET salary = salary * 1.05
    WHERE department_id = 60;

    ROLLBACK TO punto1;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Transacción completada correctamente.');
END;
/

-- Preguntas
-- a) Solo el departamento 90 porque el rollback volvio al punto donde ese cambio ya existia y anulo el aumento del departamento 60
-- b) Solo deshizo las operaciones realizadas después del SAVEPOINT punto1
-- c) Se desharian todas las operaciones de la transaccion incluyendo el aumento del departamento 90

-- 2. Ejercicio 2 – Bloqueos entre sesiones

--Sesión 1
UPDATE employees
SET salary = salary + 500
WHERE employee_id = 103;

-- Luego de hacer lo de abajo
ROLLBACK;

--Sesión 2
UPDATE employees
SET salary = salary + 500
WHERE employee_id = 103;

-- Preguntas
-- a) Porque la fila de EMPLOYEE_ID=103 estaba bloqueada por la transaccion abierta de la sesión 1
-- b) COMMIT O ROLLBACK dependiendo de si quieremos confirmar o deshacer los cambios hechos por la sesión 1
-- c) Se pueden ver los bloqueos con V$LOCK, las sesiones con V$SESSION, y relaciones bloqueador/bloqueado con DBA_BLOCKERS y DBA_WAITERS

-- 3. Ejercicio 3 – Transacción controlada con bloque PL/SQL
SET SERVEROUTPUT ON;

DECLARE
    v_employee_id  employees.employee_id%TYPE := 104;
    v_new_dept_id  departments.department_id%TYPE := 110;
    v_old_dept_id  employees.department_id%TYPE;
    v_job_id       employees.job_id%TYPE;
    v_start_date   employees.hire_date%TYPE;
BEGIN
    SELECT department_id, job_id, hire_date
    INTO v_old_dept_id, v_job_id, v_start_date
    FROM employees
    WHERE employee_id = v_employee_id;

    UPDATE employees
    SET department_id = v_new_dept_id
    WHERE employee_id = v_employee_id;

    INSERT INTO job_history (employee_id, start_date, end_date, job_id, department_id)
    VALUES (v_employee_id, v_start_date, SYSDATE, v_job_id, v_old_dept_id);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Transferencia completada y registrada');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error en la transaccion: ' || SQLERRM);
END;
/

-- Preguntas
-- a) Para que tanto la actualizacion como la insercióon se realicen o ninguna se haga para evitar inconsistencias entre EMPLOYEES y JOB_HISTORY
-- b) Se ejecuta el ROLLBACK
-- c) Mediante restricciones de fk sobre employee_id y el manejo correcto de transacciones (ACID)

-- 4. Ejercicio 4 – SAVEPOINT y reversión parcial
SET SERVEROUTPUT ON;

BEGIN
    UPDATE employees
    SET salary = salary * 1.08
    WHERE department_id = 100;
    SAVEPOINT A;

    UPDATE employees
    SET salary = salary * 1.05
    WHERE department_id = 80;
    SAVEPOINT B;

    DELETE FROM employees
    WHERE department_id = 50;

    ROLLBACK TO B;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Cambios confirmados correctamente');
END;
/

-- Preguntas
-- a) Los aumentos de salario en los departamentos 100 y 80
-- b) Se revierten porque la eliminacion ocurrio después del SAVEPOINT B
-- c) Ejecutando consultas SELECT antes del COMMIT, y luego de hacer COMMIT en otra sesión