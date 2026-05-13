-- Phần A: Phân tích
-- CALL CalculateFinalPayment(-500000, 'BHYT', @final, @msg);
-- # Giải thích: Thủ tục cũ không kiểm tra chi phí âm,
-- nên nếu nhập -500000 thì hệ thống vẫn tính toán, gây sai lệch dữ liệu.
-- Quy tắc: Chi phí phải > 0, nếu không thì trả về 0 và báo lỗi.

-- Phần B: Sửa chữa mã nguồn
DROP PROCEDURE IF EXISTS CalculateFinalPayment;

DELIMITER //

CREATE PROCEDURE CalculateFinalPayment(
    IN p_total_cost DECIMAL(15,2),
    IN p_patient_type VARCHAR(20),
    OUT p_final_amount DECIMAL(15,2),
    OUT p_message VARCHAR(100)
)
BEGIN
    -- Kiểm tra chi phí hợp lệ
    IF p_total_cost <= 0 THEN
        SET p_final_amount = 0;
        SET p_message = 'Lỗi: Chi phí không hợp lệ';
    ELSE
        -- Tính toán theo diện bệnh nhân
        CASE p_patient_type
            WHEN 'BHYT' THEN
                -- BHYT: hỗ trợ 80%, bệnh nhân chỉ trả 20%
                SET p_final_amount = p_total_cost * 0.2;
            WHEN 'VIP' THEN
                -- VIP: giảm giá 10%
                SET p_final_amount = p_total_cost * 0.9;
            WHEN 'THUONG' THEN
                -- THUONG: trả đủ 100%
                SET p_final_amount = p_total_cost;
            ELSE
                -- Nếu nhập sai diện bệnh nhân
                SET p_final_amount = p_total_cost;
                SET p_message = 'Cảnh báo: Diện bệnh nhân không hợp lệ, tính 100%';
                LEAVE proc_end;
        END CASE;

        -- Nếu tính toán thành công
        SET p_message = 'Đã tính toán xong';
    END IF;

    proc_end: END;
//
DELIMITER ;
