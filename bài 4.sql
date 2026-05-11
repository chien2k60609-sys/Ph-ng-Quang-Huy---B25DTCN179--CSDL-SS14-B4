DELIMITER //

CREATE PROCEDURE OneTouchPayment_TestRollback(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_status_message VARCHAR(255)
)
BEGIN
    DECLARE v_balance DECIMAL(18,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status_message = 'HỆ THỐNG ĐÃ ROLLBACK: Tiền ví được bảo toàn do lỗi giả lập!';
    END;

    SELECT balance INTO v_balance FROM Wallets WHERE patient_id = p_patient_id;

    IF v_balance < p_amount THEN
        SET p_status_message = 'Lỗi: Không đủ số dư.';
    ELSE
        START TRANSACTION;

        UPDATE Wallets 
        SET balance = balance - p_amount 
        WHERE patient_id = p_patient_id;

        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Sự cố mạng bất ngờ xảy ra sau khi trừ tiền ví!';

        UPDATE Patient_Invoices 
        SET total_due = total_due - p_amount 
        WHERE patient_id = p_patient_id;

        COMMIT;
        SET p_status_message = 'Thanh toán thành công.';
    END IF;
END //

DELIMITER ;