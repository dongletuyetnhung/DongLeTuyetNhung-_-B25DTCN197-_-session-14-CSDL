DELIMITER //

CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_total DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Lỗi hệ thống';
    END;

    START TRANSACTION;

    SELECT stock_quantity, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    IF p_quantity > v_stock THEN

        ROLLBACK;

        SET p_message = 'Lỗi: Số lượng tồn kho không đủ';

    ELSE

        UPDATE Medicines
        SET stock_quantity = stock_quantity - p_quantity
        WHERE medicine_id = p_medicine_id;

        SET v_total = p_quantity * v_price;

        UPDATE Patients
        SET total_debt = total_debt + v_total
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Đã cấp phát thành công';

    END IF;

END //

DELIMITER ;