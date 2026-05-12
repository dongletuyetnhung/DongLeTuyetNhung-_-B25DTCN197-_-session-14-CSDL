DELIMITER //
CREATE PROCEDURE PayHospitalFee(IN p_patient_id INT, IN p_amount DECIMAL(18,2)) 
BEGIN
start transaction;
-- Bước 1: Trừ tiền trong ví
UPDATE Wallets
 SET balance = balance - p_amount
 WHERE patient_id = p_patient_id;
-- Giả lập sự cổ hệ thông bất ngờ xảy ra tại đây (Cúp điện, rớt mạng ... ) 
if p_amount > 0 then 
rollback;
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lôi: Hệ thống gặp sự có mạng đột ngột!'; 
end if ;
-- Bước 2: Giảm trừ công nợ (Lệnh này không kịp chạy) 
UPDATE Patient_Invoices 
SET total_due = total_due - p_amount 
WHERE patient_id = p_patient_id; 
END //
DELIMITER ;

call PayHospitalFee (1,500);

-- sự cố số tiền đã trừ nợ nhưng nợ không giảm vi phạm nguyên tử atomicity trong ACID
-- atomicity yêu cầu toàn bộ transaction phải thực hiện thành công hoàn toàn hoặc thất bại hoàn toàn
-- nếu chỉ trừ tiền thành công nhưng cập nhật công nợ thất bại thì dữ liệu sẽ bị dang dở, không đồng nhất.