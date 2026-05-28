-- Yemeksepeti Klonu - Veritabanı Tasarımı

-- tabloları sıfırdan oluşturmak için varsa sil
DROP TABLE IF EXISTS coupons CASCADE;
DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS couriers CASCADE;
DROP TABLE IF EXISTS menu_items CASCADE;
DROP TABLE IF EXISTS restaurant_categories CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS restaurants CASCADE;
DROP TABLE IF EXISTS addresses CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE addresses (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(50), -- ev, iş, anne evi vb.
    full_address TEXT NOT NULL,
    city VARCHAR(100) NOT NULL,
    district VARCHAR(100),
    latitude DECIMAL(10,8),
    longitude DECIMAL(11,8),
    is_default BOOLEAN DEFAULT FALSE
);

CREATE TABLE restaurants (
    id SERIAL PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    phone VARCHAR(20),
    city VARCHAR(100) NOT NULL,
    district VARCHAR(100),
    address TEXT NOT NULL,
    logo_url VARCHAR(255),
    min_order_amount DECIMAL(8,2) DEFAULT 0,
    delivery_fee DECIMAL(6,2) DEFAULT 0,
    avg_delivery_time INT, -- dakika
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

-- restoran - kategori ilişkisi (many-to-many)
CREATE TABLE restaurant_categories (
    restaurant_id INT NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    category_id INT NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
    PRIMARY KEY (restaurant_id, category_id)
);

CREATE TABLE menu_items (
    id SERIAL PRIMARY KEY,
    restaurant_id INT NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    category_id INT REFERENCES categories(id) ON DELETE SET NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    price DECIMAL(8,2) NOT NULL,
    image_url VARCHAR(255),
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE couriers (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    vehicle_type VARCHAR(30), -- motor, bisiklet
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    restaurant_id INT NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    address_id INT REFERENCES addresses(id) ON DELETE SET NULL,
    courier_id INT REFERENCES couriers(id) ON DELETE SET NULL,
    status VARCHAR(30) DEFAULT 'pending', -- pending, confirmed, preparing, on_the_way, delivered, cancelled
    total_amount DECIMAL(10,2) NOT NULL,
    delivery_fee DECIMAL(6,2) DEFAULT 0,
    note TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    menu_item_id INT NOT NULL REFERENCES menu_items(id) ON DELETE CASCADE,
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(8,2) NOT NULL,
    total_price DECIMAL(8,2) NOT NULL
);

CREATE TABLE reviews (
    id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    restaurant_id INT NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    rating INT CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE coupons (
    id SERIAL PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    discount_type VARCHAR(20), -- percentage, fixed
    discount_value DECIMAL(8,2) NOT NULL,
    min_order_amount DECIMAL(8,2) DEFAULT 0,
    expiry_date DATE,
    is_active BOOLEAN DEFAULT TRUE
);

INSERT INTO users (first_name, last_name, email, password_hash, phone) VALUES
('Serkan', 'Aydın', 'serkan@gmail.com', 'hashed_pw_1', '05321112233'),
('Büşra', 'Yılmaz', 'busra@gmail.com', 'hashed_pw_2', '05334445566'),
('Tolga', 'Çetin', 'tolga@hotmail.com', 'hashed_pw_3', '05347778899'),
('Selin', 'Kurt', 'selin@gmail.com', 'hashed_pw_4', '05358889900'),
('Kaan', 'Arslan', 'kaan@gmail.com', 'hashed_pw_5', '05361234567');

INSERT INTO addresses (user_id, title, full_address, city, district, is_default) VALUES
(1, 'Ev', 'Atatürk Cad. No:24 Daire:5', 'İstanbul', 'Kadıköy', TRUE),
(1, 'İş', 'Levent Plaza Kat:3', 'İstanbul', 'Beşiktaş', FALSE),
(2, 'Ev', 'Bağcılar Mah. No:7', 'İstanbul', 'Bağcılar', TRUE),
(3, 'Ev', 'Kızılay Mah. No:12', 'Ankara', 'Çankaya', TRUE),
(4, 'Ev', 'Alsancak Mah. No:3', 'İzmir', 'Konak', TRUE),
(5, 'Ev', 'Koşuyolu Cad. No:8', 'İstanbul', 'Kadıköy', TRUE);

INSERT INTO restaurants (name, description, phone, city, district, address, min_order_amount, delivery_fee, avg_delivery_time) VALUES
('Köfteci Ramiz', 'En lezzetli köfte ve ızgara çeşitleri.', '02161234567', 'İstanbul', 'Kadıköy', 'Bahariye Cad. No:45', 80.00, 15.00, 35),
('Pizza House', 'Odun fırınında pişirilmiş İtalyan pizzaları.', '02129876543', 'İstanbul', 'Beşiktaş', 'Barbaros Bulvarı No:18', 100.00, 20.00, 40),
('Çıtır Burger', 'El yapımı taze burgerlerin adresi.', '02164567890', 'İstanbul', 'Kadıköy', 'Moda Cad. No:32', 75.00, 12.00, 30),
('Dönerci Usta', 'Geleneksel Türk döneri ve lahmacun.', '03121234567', 'Ankara', 'Çankaya', 'Tunalı Hilmi Cad. No:67', 60.00, 10.00, 25),
('Sushi Bar', 'Taze malzemelerle hazırlanan Japon mutfağı.', '02322345678', 'İzmir', 'Konak', 'Kordon Boyu No:12', 150.00, 25.00, 45);

INSERT INTO categories (name) VALUES
('Izgara & Köfte'),
('Pizza'),
('Burger'),
('Döner & Lahmacun'),
('Sushi & Japon'),
('Tatlı'),
('İçecek');

INSERT INTO restaurant_categories (restaurant_id, category_id) VALUES
(1, 1), (1, 6),
(2, 2),
(3, 3),
(4, 4),
(5, 5);

INSERT INTO menu_items (restaurant_id, category_id, name, description, price, is_available) VALUES
(1, 1, 'Izgara Köfte (6 Adet)', 'Özel baharatlı ızgara köfte, pilav ve salata ile', 145.00, TRUE),
(1, 1, 'Kanat (8 Adet)', 'Çıtır tavuk kanat, sos ile birlikte', 120.00, TRUE),
(1, 6, 'Sütlaç', 'Fırın sütlaç', 45.00, TRUE),
(2, 2, 'Karışık Pizza (Büyük)', 'Mantar, sosis, biber, mısır', 195.00, TRUE),
(2, 2, 'Margarita Pizza (Orta)', 'Klasik domates soslu margarita', 130.00, TRUE),
(3, 3, 'Klasik Burger', 'Dana eti, marul, domates, özel sos', 110.00, TRUE),
(3, 3, 'Cheeseburger', 'Çift peynirli özel burger', 135.00, TRUE),
(4, 4, 'Tavuk Döner (Porsiyon)', 'Lavaşta tavuk döner', 85.00, TRUE),
(4, 4, 'Lahmacun (3 Adet)', 'İnce hamurlu lahmacun', 70.00, TRUE),
(5, 5, 'Salmon Roll (8 Parça)', 'Avokadolu somon rulo', 220.00, TRUE),
(5, 5, 'Maki Set (12 Parça)', 'Karışık maki seti', 195.00, TRUE);

INSERT INTO couriers (first_name, last_name, phone, vehicle_type, is_active) VALUES
('Mehmet', 'Erdoğan', '05451112233', 'motor', TRUE),
('Ahmet', 'Yıldız', '05462223344', 'motor', TRUE),
('Kerem', 'Şahin', '05473334455', 'bisiklet', TRUE);

INSERT INTO orders (user_id, restaurant_id, address_id, courier_id, status, total_amount, delivery_fee, note) VALUES
(1, 1, 1, 1, 'delivered', 335.00, 15.00, NULL),
(1, 2, 1, 2, 'delivered', 195.00, 20.00, 'Zil çalışmıyor, kapıya gelince arayın'),
(2, 3, 3, 1, 'delivered', 245.00, 12.00, NULL),
(3, 4, 4, 3, 'preparing', 155.00, 10.00, 'Az acılı olsun'),
(4, 5, 5, NULL, 'confirmed', 415.00, 25.00, NULL),
(5, 1, 6, 2, 'on_the_way', 265.00, 15.00, NULL);

INSERT INTO order_items (order_id, menu_item_id, quantity, unit_price, total_price) VALUES
(1, 1, 2, 145.00, 290.00),
(1, 3, 1, 45.00, 45.00),
(2, 4, 1, 195.00, 195.00),
(3, 6, 1, 110.00, 110.00),
(3, 7, 1, 135.00, 135.00),
(4, 8, 1, 85.00, 85.00),
(4, 9, 1, 70.00, 70.00),
(5, 10, 1, 220.00, 220.00),
(5, 11, 1, 195.00, 195.00),
(6, 1, 1, 145.00, 145.00),
(6, 2, 1, 120.00, 120.00);

INSERT INTO reviews (order_id, user_id, restaurant_id, rating, comment) VALUES
(1, 1, 1, 5, 'Köfteler çok lezzetliydi, sıcak geldi. Kesinlikle tekrar sipariş vereceğim.'),
(2, 1, 2, 4, 'Pizza güzeldi ama biraz geç geldi.'),
(3, 2, 3, 5, 'Harika burger! Fiyat performans çok iyi.');

INSERT INTO coupons (code, discount_type, discount_value, min_order_amount, expiry_date, is_active) VALUES
('HOSGELDIN20', 'percentage', 20.00, 100.00, '2024-12-31', TRUE),
('YEMEK50', 'fixed', 50.00, 200.00, '2024-08-31', TRUE),
('ILKYEMEK', 'percentage', 15.00, 80.00, '2024-10-01', FALSE);
