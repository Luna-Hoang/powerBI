WITH 
DoanhThuThang AS ( -- Tính doanh thu từng tháng
    SELECT 
        MONTH(NgayGiaoDich) AS Thang,
        YEAR(NgayGiaoDich) AS Nam,
        MAX(DoanhThu) AS DoanhThuThang
    FROM test_category.chi_phi
    GROUP BY YEAR(NgayGiaoDich), MONTH(NgayGiaoDich)
),

DoanhThuLuyKeThang AS ( -- Tính doanh thu lũy kế theo tháng
    SELECT 
        Thang, 
        Nam,
        SUM(DoanhThuThang) OVER (
            PARTITION BY Nam
            ORDER BY Nam, Thang
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS DoanhThuLuyKeThang
    FROM DoanhThuThang
),

DoanhThuLuyKeNam AS ( -- Tính doanh thu lũy kế theo năm
    SELECT
        Nam,
        SUM(DoanhThuThang) OVER (
            PARTITION BY Nam
            ORDER BY Nam
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS DoanhThuLuyKeNam
    FROM DoanhThuThang
),

ChiPhiLuyKeThang AS (
    SELECT 
        MONTH(NgayGiaoDich) AS Thang,
        YEAR(NgayGiaoDich) AS Nam,
        KhoanMuc,
        SUM(ChiPhi) OVER (
            PARTITION BY YEAR(NgayGiaoDich), KhoanMuc
            ORDER BY YEAR(NgayGiaoDich), MONTH(NgayGiaoDich)
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS ChiPhiLuyKeThang
    FROM test_category.chi_phi
),

XepHang AS ( -- Xếp hạng chi phí lũy kế theo tháng
    SELECT
        Thang,
        Nam,
        KhoanMuc,
        MAX(ChiPhiLuyKeThang) AS TongChiPhiLuyKeThang,
        RANK() OVER (PARTITION BY Nam, Thang ORDER BY MAX(ChiPhiLuyKeThang) DESC) AS Hang
    FROM ChiPhiLuyKeThang 
    GROUP BY Nam, Thang, KhoanMuc
)

SELECT -- 5 khoản mục lớn nhất
    X.Thang, 
    X.Nam,
    X.KhoanMuc, 
    1.0 * X.TongChiPhiLuyKeThang / D.DoanhThuLuyKeThang AS TiLeChiPhi, 
    X.Hang
FROM XepHang X
JOIN DoanhThuLuyKeThang D 
    ON X.Thang = D.Thang AND X.Nam = D.Nam
WHERE X.Hang <= 5  

UNION ALL 

SELECT -- Các khoản mục còn lại gộp vào làm một
    X.Thang, 
    X.Nam,
    'Chi phí khác' AS KhoanMuc, 
    1.0 * SUM(X.TongChiPhiLuyKeThang) / D.DoanhThuLuyKeThang AS TiLeChiPhi, 
    6 AS Hang
FROM XepHang X
JOIN DoanhThuLuyKeThang D 
    ON X.Thang = D.Thang AND X.Nam = D.Nam
WHERE X.Hang > 5  
GROUP BY X.Thang, X.Nam, D.DoanhThuLuyKeThang  

ORDER BY Nam, Thang, Hang;