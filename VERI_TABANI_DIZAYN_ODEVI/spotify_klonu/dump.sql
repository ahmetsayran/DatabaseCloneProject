-- Spotify Klonu - Veritabanı Tasarımı

-- tabloları sıfırdan oluşturmak için varsa sil
DROP TABLE IF EXISTS listening_history CASCADE;
DROP TABLE IF EXISTS liked_songs CASCADE;
DROP TABLE IF EXISTS user_follows_artist CASCADE;
DROP TABLE IF EXISTS playlist_songs CASCADE;
DROP TABLE IF EXISTS playlists CASCADE;
DROP TABLE IF EXISTS songs CASCADE;
DROP TABLE IF EXISTS albums CASCADE;
DROP TABLE IF EXISTS artists CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    birth_date DATE,
    country VARCHAR(50),
    profile_image VARCHAR(255),
    is_premium BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE artists (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    bio TEXT,
    country VARCHAR(50),
    profile_image VARCHAR(255),
    monthly_listeners INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE albums (
    id SERIAL PRIMARY KEY,
    artist_id INT NOT NULL REFERENCES artists(id) ON DELETE CASCADE,
    title VARCHAR(150) NOT NULL,
    release_date DATE,
    cover_image VARCHAR(255),
    album_type VARCHAR(20) DEFAULT 'album', -- album, single, ep
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE songs (
    id SERIAL PRIMARY KEY,
    album_id INT REFERENCES albums(id) ON DELETE SET NULL,
    artist_id INT NOT NULL REFERENCES artists(id) ON DELETE CASCADE,
    title VARCHAR(150) NOT NULL,
    duration INT NOT NULL, -- saniye cinsinden
    track_number INT,
    play_count INT DEFAULT 0,
    is_explicit BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE playlists (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    cover_image VARCHAR(255),
    is_public BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW()
);

-- çalma listesi - şarkı ilişkisi (many-to-many)
CREATE TABLE playlist_songs (
    id SERIAL PRIMARY KEY,
    playlist_id INT NOT NULL REFERENCES playlists(id) ON DELETE CASCADE,
    song_id INT NOT NULL REFERENCES songs(id) ON DELETE CASCADE,
    added_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(playlist_id, song_id)
);

CREATE TABLE user_follows_artist (
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    artist_id INT NOT NULL REFERENCES artists(id) ON DELETE CASCADE,
    followed_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (user_id, artist_id)
);

CREATE TABLE liked_songs (
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    song_id INT NOT NULL REFERENCES songs(id) ON DELETE CASCADE,
    liked_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (user_id, song_id)
);

CREATE TABLE listening_history (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    song_id INT NOT NULL REFERENCES songs(id) ON DELETE CASCADE,
    listened_at TIMESTAMP DEFAULT NOW()
);

INSERT INTO users (username, email, password_hash, full_name, birth_date, country, is_premium) VALUES
('ahmetyilmaz', 'ahmet@gmail.com', 'hashed_pw_1', 'Ahmet Yılmaz', '1995-03-15', 'Türkiye', TRUE),
('mervecelik', 'merve@gmail.com', 'hashed_pw_2', 'Merve Çelik', '1998-07-22', 'Türkiye', FALSE),
('emircan_k', 'emircan@hotmail.com', 'hashed_pw_3', 'Emircan Kaya', '2000-11-05', 'Türkiye', TRUE),
('zeynep_a', 'zeynep@gmail.com', 'hashed_pw_4', 'Zeynep Arslan', '1997-01-30', 'Türkiye', FALSE),
('burak_d', 'burak@gmail.com', 'hashed_pw_5', 'Burak Demir', '1993-09-18', 'Türkiye', TRUE);

INSERT INTO artists (name, bio, country, monthly_listeners) VALUES
('Tarkan', 'Türkiyenin en çok dinlenen pop sanatçılarından biri.', 'Türkiye', 4200000),
('Duman', 'Türk rock müziğinin önemli gruplarından biri.', 'Türkiye', 2800000),
('Sezen Aksu', 'Türk pop müziğinin efsanevi ismi.', 'Türkiye', 3100000),
('Mor ve Ötesi', 'Türk rock sahnesinin köklü gruplarından.', 'Türkiye', 1900000),
('Semicenk', 'Türkiyenin sevilen arabesk pop sanatçısı.', 'Türkiye', 5600000);

INSERT INTO albums (artist_id, title, release_date, album_type) VALUES
(1, 'Metamorfoz', '2006-11-10', 'album'),
(1, 'Karma', '2001-03-14', 'album'),
(2, 'Seni Kendime Sakladım', '2002-06-20', 'album'),
(3, 'Işık Doğudan Yükselir', '1994-01-01', 'album'),
(4, 'Büyük Dünya', '2005-09-05', 'album'),
(5, 'Gidiyorum Demeden', '2020-04-15', 'album');

INSERT INTO songs (album_id, artist_id, title, duration, track_number, play_count) VALUES
(1, 1, 'Kuzu Kuzu', 213, 1, 18500000),
(1, 1, 'Bounce', 198, 2, 9200000),
(2, 1, 'Şımarık', 225, 1, 32000000),
(3, 2, 'Seni Kendime Sakladım', 241, 1, 12000000),
(3, 2, 'Gece Yarısı', 198, 2, 8700000),
(4, 3, 'Firuze', 267, 1, 21000000),
(5, 4, 'Büyük Dünya', 235, 1, 7600000),
(5, 4, 'Masum Değiliz', 221, 2, 6400000),
(6, 5, 'Gidiyorum Demeden', 248, 1, 41000000),
(6, 5, 'Olmadan', 232, 2, 28000000);

INSERT INTO playlists (user_id, title, description, is_public) VALUES
(1, 'Sabah Listesi', 'Güne başlamak için', TRUE),
(1, 'Araç Müziği', 'Yolculukta dinlediklerim', TRUE),
(2, 'Türkçe Pop', 'En sevdiğim Türkçe şarkılar', TRUE),
(3, 'Rock Klasikleri', NULL, FALSE),
(4, 'Karışık Liste', 'Her şeyden biraz', TRUE);

INSERT INTO playlist_songs (playlist_id, song_id) VALUES
(1, 1), (1, 3), (1, 9),
(2, 2), (2, 4), (2, 10),
(3, 3), (3, 6), (3, 9), (3, 10),
(4, 7), (4, 8),
(5, 1), (5, 5), (5, 9);

INSERT INTO user_follows_artist (user_id, artist_id) VALUES
(1, 1), (1, 3),
(2, 1), (2, 5),
(3, 2), (3, 4),
(4, 3), (4, 5),
(5, 1), (5, 2), (5, 5);

INSERT INTO liked_songs (user_id, song_id) VALUES
(1, 1), (1, 3), (1, 9),
(2, 6), (2, 9), (2, 10),
(3, 4), (3, 7),
(4, 3), (4, 10),
(5, 1), (5, 9);

INSERT INTO listening_history (user_id, song_id, listened_at) VALUES
(1, 1, '2024-05-10 08:15:00'),
(1, 3, '2024-05-10 08:18:00'),
(1, 9, '2024-05-10 08:22:00'),
(2, 10, '2024-05-11 14:30:00'),
(2, 6, '2024-05-11 14:35:00'),
(3, 4, '2024-05-12 21:00:00'),
(3, 7, '2024-05-12 21:05:00'),
(4, 3, '2024-05-13 09:00:00'),
(5, 9, '2024-05-14 17:45:00'),
(5, 1, '2024-05-14 17:49:00');
