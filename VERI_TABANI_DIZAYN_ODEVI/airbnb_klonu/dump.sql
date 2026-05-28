-- Airbnb Klonu - Veritabanı Tasarımı

-- tabloları sıfırdan oluşturmak için varsa sil
DROP TABLE IF EXISTS wishlists CASCADE;
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS bookings CASCADE;
DROP TABLE IF EXISTS property_amenities CASCADE;
DROP TABLE IF EXISTS amenities CASCADE;
DROP TABLE IF EXISTS property_images CASCADE;
DROP TABLE IF EXISTS properties CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- kullanıcılar hem ev sahibi hem kiracı olabilir
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    profile_image VARCHAR(255),
    is_host BOOLEAN DEFAULT FALSE,
    is_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE properties (
    id SERIAL PRIMARY KEY,
    host_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    property_type VARCHAR(50), -- daire, villa, oda, yazlık
    country VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    price_per_night DECIMAL(10,2) NOT NULL,
    max_guests INT NOT NULL,
    bedrooms INT DEFAULT 1,
    bathrooms INT DEFAULT 1,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE property_images (
    id SERIAL PRIMARY KEY,
    property_id INT NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    image_url VARCHAR(255) NOT NULL,
    is_cover BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE amenities (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

-- mülk - özellik ilişkisi (many-to-many)
CREATE TABLE property_amenities (
    property_id INT NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    amenity_id INT NOT NULL REFERENCES amenities(id) ON DELETE CASCADE,
    PRIMARY KEY (property_id, amenity_id)
);

CREATE TABLE bookings (
    id SERIAL PRIMARY KEY,
    property_id INT NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    guest_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    guests_count INT NOT NULL,
    status VARCHAR(20) DEFAULT 'pending', -- pending, confirmed, cancelled, completed
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE reviews (
    id SERIAL PRIMARY KEY,
    booking_id INT NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    reviewer_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    property_id INT NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    rating INT CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE payments (
    id SERIAL PRIMARY KEY,
    booking_id INT NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50), -- kredi_karti, banka_transferi
    payment_status VARCHAR(20) DEFAULT 'pending', -- pending, completed, refunded
    paid_at TIMESTAMP
);

CREATE TABLE wishlists (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    property_id INT NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
    saved_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(user_id, property_id)
);

INSERT INTO users (first_name, last_name, email, password_hash, phone, is_host, is_verified) VALUES
('Ali', 'Şahin', 'ali@gmail.com', 'hashed_pw_1', '05321234567', TRUE, TRUE),
('Fatma', 'Kaya', 'fatma@gmail.com', 'hashed_pw_2', '05339876543', TRUE, TRUE),
('Murat', 'Özdemir', 'murat@hotmail.com', 'hashed_pw_3', '05441112233', FALSE, TRUE),
('Elif', 'Yıldız', 'elif@gmail.com', 'hashed_pw_4', '05352223344', FALSE, FALSE),
('Hasan', 'Güneş', 'hasan@gmail.com', 'hashed_pw_5', '05363334455', TRUE, TRUE),
('Ayşe', 'Doğan', 'ayse@gmail.com', 'hashed_pw_6', '05374445566', FALSE, TRUE);

INSERT INTO properties (host_id, title, description, property_type, country, city, address, latitude, longitude, price_per_night, max_guests, bedrooms, bathrooms) VALUES
(1, 'Boğaz Manzaralı Lüks Daire', 'İstanbul Boğazı''na bakan harika manzaralı daire. Merkezi konumda.', 'daire', 'Türkiye', 'İstanbul', 'Beşiktaş, Barbaros Bulvarı No:12', 41.04389, 29.00914, 850.00, 4, 2, 1),
(1, 'Kadıköy''de Şık Studio', 'Kadıköy çarşısına yürüme mesafesinde modern stüdyo daire.', 'daire', 'Türkiye', 'İstanbul', 'Kadıköy, Moda Cad. No:7', 40.98559, 29.02469, 450.00, 2, 1, 1),
(2, 'Bodrum''da Denize Sıfır Villa', 'Özel havuzlu, denize sıfır müstakil villa. Harika tatil fırsatı.', 'villa', 'Türkiye', 'Bodrum', 'Yalıkavak Mah. Sahil Yolu No:3', 37.10120, 27.28640, 3200.00, 8, 4, 3),
(5, 'Antalya Kaleiçi''nde Taş Ev', 'Tarihi Kaleiçi''nde restore edilmiş 200 yıllık taş ev.', 'ev', 'Türkiye', 'Antalya', 'Kaleiçi, Hesapçı Sokak No:15', 36.88360, 30.70390, 1100.00, 5, 3, 2),
(5, 'Kapadokya''da Mağara Oda', 'Göreme''de otantik mağara odası. Eşsiz bir deneyim.', 'oda', 'Türkiye', 'Nevşehir', 'Göreme, Aydınlı Mah. No:8', 38.64330, 34.82870, 950.00, 2, 1, 1);

INSERT INTO property_images (property_id, image_url, is_cover) VALUES
(1, 'images/prop1_1.jpg', TRUE),
(1, 'images/prop1_2.jpg', FALSE),
(2, 'images/prop2_1.jpg', TRUE),
(3, 'images/prop3_1.jpg', TRUE),
(3, 'images/prop3_2.jpg', FALSE),
(4, 'images/prop4_1.jpg', TRUE),
(5, 'images/prop5_1.jpg', TRUE);

INSERT INTO amenities (name) VALUES
('Wifi'),
('Klima'),
('Havuz'),
('Otopark'),
('Mutfak'),
('Çamaşır Makinesi'),
('TV'),
('Balkon');

INSERT INTO property_amenities (property_id, amenity_id) VALUES
(1, 1), (1, 2), (1, 7), (1, 8),
(2, 1), (2, 2), (2, 7),
(3, 1), (3, 2), (3, 3), (3, 4), (3, 5), (3, 8),
(4, 1), (4, 5), (4, 6),
(5, 1), (5, 2);

INSERT INTO bookings (property_id, guest_id, check_in, check_out, total_price, guests_count, status) VALUES
(1, 3, '2024-06-10', '2024-06-14', 3400.00, 3, 'completed'),
(1, 4, '2024-07-01', '2024-07-05', 3400.00, 2, 'confirmed'),
(2, 6, '2024-06-15', '2024-06-17', 900.00, 1, 'completed'),
(3, 3, '2024-08-01', '2024-08-07', 19200.00, 6, 'confirmed'),
(4, 4, '2024-09-20', '2024-09-23', 3300.00, 4, 'pending'),
(5, 6, '2024-10-05', '2024-10-08', 2850.00, 2, 'confirmed');

INSERT INTO reviews (booking_id, reviewer_id, property_id, rating, comment) VALUES
(1, 3, 1, 5, 'Harika bir deneyimdi! Manzara muhteşemdi, ev çok temizdi.'),
(3, 6, 2, 4, 'Konumu çok iyiydi, her şeye yakındı. Tekrar geleceğim.');

INSERT INTO payments (booking_id, amount, payment_method, payment_status, paid_at) VALUES
(1, 3400.00, 'kredi_karti', 'completed', '2024-05-25 10:30:00'),
(2, 3400.00, 'kredi_karti', 'completed', '2024-06-20 14:15:00'),
(3, 900.00, 'banka_transferi', 'completed', '2024-06-10 09:00:00'),
(4, 19200.00, 'kredi_karti', 'completed', '2024-07-15 16:45:00'),
(5, 3300.00, 'kredi_karti', 'pending', NULL),
(6, 2850.00, 'kredi_karti', 'completed', '2024-09-20 11:00:00');

INSERT INTO wishlists (user_id, property_id) VALUES
(3, 3), (3, 5),
(4, 1), (4, 3),
(6, 4), (6, 5);
