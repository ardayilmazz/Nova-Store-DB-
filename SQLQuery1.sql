/*
========================================================================================================
PROJE: NovaStore E-Ticaret Veri Yönetim Sistemi
YAZAN: Arda Yılmaz
AÇIKLAMA: Software Persona Staj Programı - 2. Eğitim haftası Veri Tabanı & SQL - NovaStore Projesi
========================================================================================================
*/

-- [Veri Tabanı: NovaStoreDB]
-- NovaStorageDB veri tabanı müşteri, sipariş, kategori, ürün ve sipariş detayları verilerini barındıran ilişkisel veri tabanı.
USE master; -- Yeni bir DB oluşturmadan önce sistem veri tabanına geçiş yapılır.
GO

CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB; -- Sorguların doğru veri tabanı üzerinde çalışması garanti altına alınır.

-- Eğer tablolar varsa tersten silinir.
DROP TABLE IF EXISTS OrderDetails;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Customers;
DROP TABLE IF EXISTS Categories;
GO

-- ==========================================================
-- 1. TABLO TANIMLAMALARI (DDL - Data Definition Language)
-- ==========================================================
-- Bu bölümde veri tabanı şeması, tablolar ve ilişkisel 
-- kısıtlamalar (PK, FK, Unique) tanımlanmaktadır.

-- [Tablo: Categories]
-- Ürün kategorilerini tutan tablo. 
CREATE TABLE Categories 
(
	CategoryID INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
	CategoryName NVARCHAR(50) NOT NULL
);

-- [Tablo: Products]
-- Ürün verilerini tutan tablo. CategoryID alanı Categories tablosunda bulunan CategoryID değerlerini referans alır. (FOREIGN KEY)
CREATE TABLE Products
(
	ProductID INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
	ProductName NVARCHAR(100) NOT NULL,
	Price DECIMAL(10,2) NOT NULL,
	Stock INT DEFAULT 0,
	CategoryID INT NOT NULL, -- Parent: Categories

	CONSTRAINT FK_Products_Categories
	FOREIGN KEY (CategoryID)
	REFERENCES Categories(CategoryID)
);

-- [Tablo: Customers]
-- Müşteri bilgilerini tutan tablo. Email UNIQUE kısıtlaması ile mükerrer kayıt önlenmiştir.
CREATE TABLE Customers
(
	CustomerID INT IDENTITY(1,1) PRIMARY KEY NOT NULL,
	FullName NVARCHAR(50) NOT NULL,
	City NVARCHAR(20),
	Email NVARCHAR(100) NOT NULL UNIQUE
);


-- [Tablo: Orders]
-- Sipariş bilgilerini tutan tablo. OrderDate Alanı boş bırakılırsa varsayılan olarak mevcut tarihi uygular.
-- CustomerID alanı Customers tablosunda bulunan CustomerID değerlerini referans alır. (FOREIGN KEY)
CREATE TABLE Orders
(
	OrderID INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	CustomerID INT NOT NULL, -- Parent: Customers
	OrderDate DATETIME DEFAULT GETDATE(),
	TotalAmount DECIMAL(10,2) NOT NULL,
	
	CONSTRAINT FK_Orders_Customers 
	FOREIGN KEY (CustomerID) 
	REFERENCES Customers(CustomerID)
);
-- [Tablo: OrderDetails]
-- Sipariş detaylarının verilerini tutan tablo.
-- OrderID alanı Orders tablosunda bulunan OrderID değerlerini referans alır. (FOREIGN KEY)
-- ProductID alanı Products tablosunda bulunan ProductID değerlerini referans alır. (FOREIGN KEY)
-- Siparişler ve Ürünler arasındaki Many-to-Many ilişkiyi çözen ara tablo (Bridge Table).
CREATE TABLE OrderDetails
(
	DetailID INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
	OrderID INT NOT NULL, -- Parent: Orders
	ProductID INT NOT NULL, -- Parent: Products
	Quantity INT NOT NULL,

	CONSTRAINT FK_OrderDetails_Orders
	FOREIGN KEY (OrderID)
	REFERENCES Orders(OrderID),

	CONSTRAINT FK_OrderDetails_Products
	FOREIGN KEY (ProductID)
	REFERENCES Products(ProductID)
);

-- ==========================================================
-- 2. VERİ GİRİŞİ (DML - Data Manipulation Language)
-- ==========================================================
-- Mevcut envanter, müşteri ve sipariş verilerinin 
-- tablolara aktarıldığı bölümdür.

-- [Veri Girişi: Categories]
-- Mevcut ürünleri içerisinde barındıran kategoriler.
INSERT INTO Categories(CategoryName)
VALUES ('Elektronik'),('Moda & Giyim'),('Ev & Yaşam'),('Kişisel Bakım & Kozmetik'),('Hobi & Oyuncak');

-- [Veri Girişi: Products]
-- Mevcut envanter listesi. CategoryID değerleri Categories tablosundaki tanımlarla eşleşmelidir.
INSERT INTO Products(ProductName, Price, Stock, CategoryID)
VALUES 
	-- Kategori: Elektronik (ID: 1)
	('iphone 16 Pro Max', 75000.00, 15, 1),
	('MSI Gaming Notebook', 60000.00, 30, 1),
	('Sony WH-1000XM5 Kulaklık', 12500.00, 85, 1),

	-- Kategori: Moda & Giyim (ID: 2)
	('Oversize Pamuklu T-Shirt', 1200.00, 110, 2),
	('Klasik Kesim Jean Pantolon', 2000.00, 90, 2),
	('Su Geçirmez Mevsimlik Mont', 2800.00, 36, 2),

	-- Kategori: Ev & Yaşam (ID: 3)
	('Akıllı Robot Süpürge', 26000.00, 12, 3),
	('Döküm Granit Tencere Seti', 4800.00, 24, 3),
	('Dekoratif Çalışma Lambası', 680.00, 75, 3),

	-- Kategor: Kişisel Bakım & Kozmetik (ID: 4)
	('Odunsu Erkek Parfümü 100ml', 1800.00, 12, 4),
	('Nemlendirici Yüz Bakım Kremi', 450.00, 200, 4),
	('Şarjlı Diş Fırçası Pro Serisi', 1900.00, 110, 4),
	
	-- Kategori: Hobi & Oyuncak (ID: 5)
	('LEGO Star Wars Koleksiyonu', 4200.00, 25, 5),
	('Profesyonel Tenis Raketi', 3100.00, 45, 5),
	('Strateji Kutu Oyunu (Catan)', 1200.00, 90, 5);

-- [Veri Girişi: Customers]
-- Müşteri portföy verileri. Email sütunu Unique kısıtlamasına uygundur.
INSERT INTO Customers(FullName, City, Email)
VALUES 
('Çağdaş Ekin', 'İstanbul', 'cagdas.ekin@email.com'),
('Selin Demir', 'Ankara', 'selin.demir@email.com'),
('Mert Kaya', 'İzmir', 'mert.kaya@email.com'),
('Zeynep Çelik', 'Bursa', 'zeynep.celik@email.com'),
('Burak Aydın', 'Antalya', 'burak.aydin@email.com'),
('Ece Yıldız', 'Eskişehir', 'ece.yildiz@email.com');

-- [Veri Girişi: Orders]
-- Sipariş bilgileri. CustomerID, Customers tablosundaki PK değerlerini referans alır.
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount)
VALUES
	(1, '2026-03-01 10:30:00', 75000.00), -- Çağdaş: iPhone aldı
	(2, '2026-03-05 14:20:00', 60000.00), -- Selin: MSI Notebook aldı
	(3, '2026-03-10 09:15:00', 3200.00),  -- Mert: T-shirt ve Jean aldı
	(4, '2026-03-12 18:45:00', 26000.00), -- Zeynep: Robot Süpürge aldı
	(5, '2026-03-15 11:00:00', 1800.00),  -- Burak: Parfüm aldı
	(6, '2026-03-18 16:30:00', 4200.00),  -- Ece: LEGO aldı
	(1, '2026-03-20 12:00:00', 12500.00), -- Çağdaş: Kulaklık aldı (2. siparişi)
	(2, '2026-03-22 15:10:00', 450.00),   -- Selin: Krem aldı (2. siparişi)
	(3, '2026-03-25 08:30:00', 4800.00),  -- Mert: Tencere seti aldı (2. siparişi)
	(4, '2026-03-28 20:00:00', 1900.00);  -- Zeynep: Diş fırçası aldı (2. siparişi)

-- [Veri Girişi: OrderDetails]
-- Sipariş detay bilgileri. OrderID ve ProductID değerleri, Orders ve Products tablolarından referans alır.
INSERT INTO OrderDetails (OrderID, ProductID, Quantity)
VALUES
	(1, 1, 1), -- 1. Sipariş: 1 adet iPhone
	(2, 2, 1), -- 2. Sipariş: 1 adet MSI Notebook
	(3, 4, 1), -- 3. Sipariş: 1 adet T-shirt
	(3, 5, 1), -- 3. Sipariş: 1 adet Jean (Mert iki ürünü tek siparişte aldı)
	(4, 7, 1), -- 4. Sipariş: 1 adet Robot Süpürge
	(5, 10, 1), -- 5. Sipariş: 1 adet Parfüm
	(6, 13, 1), -- 6. Sipariş: 1 adet LEGO
	(7, 3, 1), -- 7. Sipariş: 1 adet Kulaklık
	(8, 11, 1), -- 8. Sipariş: 1 adet Yüz Kremi
	(9, 8, 1), -- 9. Sipariş: 1 adet Tencere Seti
	(10, 12, 1); -- 10. Sipariş: 1 adet Diş Fırçası

-- ==========================================================
-- 3. VERİ SORGULAMA VE ANALİZ (DQL - Data Query Language)
-- ==========================================================
-- İş ihtiyaçlarına yönelik raporlar, filtreleme işlemleri 
-- ve istatistiksel hesaplamalar bu bölümde yer alır.

-- [Analiz: Kritik Stok Takibi]
-- Stok miktarı 20 adetin altına düşen ürünleri, en az stoğu olandan başlayarak listelenir.
SELECT 
	ProductName AS [Ürün İsimleri], 
	Stock AS [Stok Sayısı]
FROM Products 
WHERE Stock < 20
ORDER BY Stock DESC;

-- [Rapor: Genel Sipariş Listesi]
-- Müşterilerin sipariş tarihleri; müşteri adı-soyadı, şehir, toplam tutar bilgisiyle listelenir.
SELECT 
	c.FullName AS [Müşteri İsim-Soyisim], 
	c.City AS [Şehir], 
	o.OrderDate AS [Sipariş Tarihi], 
	o.TotalAmount AS [Sipariş Ücreti]
FROM Customers AS c
INNER JOIN Orders AS o
	ON c.CustomerID = o.CustomerID;

-- [Analiz: Müşteri Satın Alım Geçmişi]
-- Müşteri bazlı olarak; satın alınan ürünler, fiyat ve kategori bilgileri listelenir.
SELECT 
	c.FullName AS [Müşteri İsim-Soyisim],
	p.ProductName AS [Ürün İsmi],
	p.Price AS [Ürün Ücreti],
	ct.CategoryName AS [Ürün Kategorisi]
FROM Customers AS c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
INNER JOIN Products p ON od.ProductID = p.ProductID
INNER JOIN Categories ct ON p.CategoryID = ct.CategoryID
WHERE c.FullName = 'Mert Kaya';

-- [İstatistik: Kategori Bazlı Ürün Dağılımı]
-- Kategori bazlı olarak, hangi kategoride ne kadar ürün bulunduğu listelenir. (Ürün stoğu bulunmayan kategoriler dahil.)
SELECT 
	c.CategoryName AS [Kategori İsmi],
	COUNT(p.ProductID) AS [Ürün Sayısı]
FROM Categories c
LEFT JOIN Products p ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryName;

-- [Rapor: Müşteri Ciro Analizi]
-- Müşterilerin toplam satın alım ücretleri hesaplanır ve azalan sıra ile listelenir.
SELECT 
	c.FullName AS [Müşteri İsim-Soyisim],
	c.City AS [Şehir],
	SUM(o.TotalAmount) AS [Ciro]
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.FullName, c.City
ORDER BY SUM(o.TotalAmount) DESC;

-- [Analiz: Sipariş Yaşı]
-- Siparişlerin üzerinden geçen gün sayısını hesaplayarak bekleyen işlemlerin takibi sağlanarak listelenir.
SELECT 
	o.OrderID AS [Sipariş ID],
	c.FullName AS [Müşteri İsim-Soyisim],
	o.OrderDate AS [Sipariş Tarihi],
	DATEDIFF(DAY, o.OrderDate, GETDATE()) AS [Geçen Gün Sayısı]
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
ORDER BY [Geçen Gün Sayısı] DESC;

-- ==========================================================
-- 4. GELİŞMİŞ OBJELER VE SİSTEM YÖNETİMİ
-- ==========================================================
-- View (Sanal Tablolar) tanımlamaları ve veri tabanı 
-- güvenlik (Backup) işlemleri burada bulunur.

-- [Sanal Tablo: Sipariş Özet]
-- Hedef: 4 farklı tablodaki ilişkisel veriyi (Müşteri, Sipariş, Ürün) tek bir tablo gibi sunulmasını sağlar.
-- Kullanım Amacı: Rpoarlama süreçlerinde kod tekrarını önlemek ve veri erişimini hızlandırmak.
CREATE VIEW vw_SiparisOzet AS
SELECT 
	c.FullName AS [Müşteri İsim-Soyisim],
	o.OrderDate AS [Sipariş Tarihi], 
	p.ProductName AS [Ürün İsmi],
	od.Quantity AS [Ürün Sayısı]
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
INNER JOIN Products p ON od.ProductID = p.ProductID;

-- [Sistem: Veri tabanı Tam Yedekleme (Full Backup)]
-- Hedef: Olası veri kayıplarına karşı tüm veri tabanını fiziksel bir dosyaya yedekler.
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\Backup\NovaStorageDB_Yedek.bak'
WITH FORMAT; -- Mevcut yedek dosyasını sıfırlayarak en güncel halini yazar.
