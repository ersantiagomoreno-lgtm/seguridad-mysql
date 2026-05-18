CREATE DATABASE inventario_seguro;

USE inventario_seguro;

CREATE TABLE productos(

id INT PRIMARY KEY AUTO_INCREMENT,
nombre VARCHAR(20),
STOCK INT

);

CREATE TABLE auditoria(

id INT PRIMARY KEY AUTO_INCREMENT,
accion VARCHAR(100),
fecha TIMESTAMP  DEFAULT CURRENT_TIMESTAMP

);

INSERT INTO productos (nombre, stock) VALUES
('Laptop', 10),
('Mouse', 50),
('Teclado', 30),
('Monitor', 15),
('Impresora', 8),
('USB', 100),
('DiscoDuro', 25),
('SSD', 20),
('Tablet', 12),
('Celular', 18),
('Router', 9),
('Switch', 6),
('Camara', 14),
('Audifonos', 40),
('Parlantes', 22);

DROP USER IF EXISTS 'admin_pro'@'localhost';
DROP USER IF EXISTS 'empleado_pro'@'localhost';
DROP USER IF EXISTS 'auditor_pro'@'localhost';

CREATE USER 'admin_pro'@'localhost' IDENTIFIED BY '12349';
CREATE USER 'empleado_pro'@'localhost' IDENTIFIED BY '12345';
CREATE USER 'auditor_pro'@'localhost' IDENTIFIED BY '123456';


GRANT ALL PRIVILEGES ON inventario_seguro.* TO 'admin_pro'@'localhost';
GRANT SELECT ON inventario_seguro.productos TO 'empleado_pro'@'localhost';
GRANT SELECT ON inventario_seguro.AUDITORIA TO 'auditor_pro'@'localhost';

FLUSH PRIVILEGES;
-- AUDITOR 

SHOW GRANTS FOR 'admin_pro'@'localhost';
SHOW GRANTS FOR 'empleado_pro'@'localhost';
SHOW GRANTS FOR 'auditor_pro'@'localhost';

DROP PROCEDURE IF EXISTS descontar_stock;
-- procedure 
/*
-PROFE INTENTE CREAR EL PROCEDURE COMO CREATE DEFINER='admin_pro'@'localhost' PERO NO SE PORQUE NO ME SERVIA 
INVESTIGUE Y CON CURRENT_USER "el procedure va a pertenecer al usuario que lo esta creando "
de esa manera logre que mi procedure funcionara para poder ejecutar las validaciones 
aparte con el current usa automaticamnete el usuario activo, no falla por permisos como me estaba pasando aunque segun yo tenia todo
en resumen :

use current_user para evitar problemas de permisos como me estaba pasando y asegurar quer el procedure se ejecutecon el usuario que lo creo
, manteniuendo elm comportamiento de SQL SECURITY DEFINER
*/
DELIMITER //
CREATE DEFINER=CURRENT_USER
PROCEDURE descontar_stock(
	IN p_id INT,
	IN P_cantidad INT
)
SQL SECURITY DEFINER
BEGIN
	
	UPDATE productos
    SET stock = stock - p_cantidad
    WHERE  id = p_id;
    INSERT INTO auditoria(accion)
	VALUES(CONCAT('Descuento realizado al producto ID: ', p_id, ' cantidad: ', p_cantidad));

END //
DELIMITER ;

DELIMITER //

CREATE PROCEDURE mirar_productos()
SQL SECURITY INVOKER
BEGIN

	SELECT * FROM productos;
    
END //
DELIMITER ;

-- pruebas

CALL mirar_productos();
CALL descontar_stock(1,3);

SELECT * FROM productos WHERE id = 1;
SELECT * FROM auditoria;

CALL descontar_stock(2,5);
CALL descontar_stock(2,3);

-- esto me funciono ya que al momento de entraR como admin si me deja, pero al momneto de hacerlo de empleado_pro falla 
UPDATE productos SET stock = 0 WHERE id = 1;

CALL descontar_stock(3,4);
SELECT * FROM auditoria;

CALL descontar_stock(4,1000);

CALL descontar_stock(1,2);
