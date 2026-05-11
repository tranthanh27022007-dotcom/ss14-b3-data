DROP DATABASE IF EXISTS clinic_management;
CREATE DATABASE clinic_management;
USE clinic_management;

CREATE TABLE BenhNhan (
    MaBN INT PRIMARY KEY,
    HoTen VARCHAR(100),
    CongNo DECIMAL(12,2) DEFAULT 0
);

CREATE TABLE Thuoc (
    MaThuoc INT PRIMARY KEY,
    TenThuoc VARCHAR(100),
    DonGia DECIMAL(12,2),
    SoLuongTon INT
);

INSERT INTO BenhNhan VALUES
(1, 'Nguyen Van A', 0),
(2, 'Tran Thi B', 0);

INSERT INTO Thuoc VALUES
(101, 'Paracetamol', 5000, 50),
(102, 'Amoxicillin', 10000, 5);

DELIMITER $$
CREATE PROCEDURE CapPhatThuoc (
    IN p_MaBN INT,
    IN p_MaThuoc INT,
    IN p_SoLuong INT,
    OUT p_ThongBao VARCHAR(255)
)
BEGIN
    DECLARE v_TonKho INT;
    DECLARE v_DonGia DECIMAL(12,2);
    DECLARE v_ThanhTien DECIMAL(12,2);

    START TRANSACTION;
    SELECT SoLuongTon, DonGia
    INTO v_TonKho, v_DonGia
    FROM Thuoc
    WHERE MaThuoc = p_MaThuoc;

    IF v_TonKho < p_SoLuong THEN
        ROLLBACK;
        SET p_ThongBao = 'Lỗi: Số lượng tồn kho không đủ';
    ELSE
        UPDATE Thuoc
        SET SoLuongTon = SoLuongTon - p_SoLuong
        WHERE MaThuoc = p_MaThuoc;
        SET v_ThanhTien = p_SoLuong * v_DonGia;
        UPDATE BenhNhan
        SET CongNo = CongNo + v_ThanhTien
        WHERE MaBN = p_MaBN;
        COMMIT;
        SET p_ThongBao = 'Đã cấp phát thành công';
    END IF;
END $$
DELIMITER ;
CALL CapPhatThuoc(1, 101, 10, @ThongBao);
SELECT @ThongBao;

SELECT * FROM Thuoc;
SELECT * FROM BenhNhan;

CALL CapPhatThuoc(2, 102, 10, @ThongBao);
SELECT @ThongBao;

SELECT * FROM Thuoc;
SELECT * FROM BenhNhan;
