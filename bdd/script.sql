
CREATE DATABASE IF NOT EXISTS gamesup
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gamesup;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_game;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS game;
DROP TABLE IF EXISTS author;
DROP TABLE IF EXISTS publisher;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS = 1;

-- Comptes : rôle ROLE_USER (client) ou ROLE_ADMIN ; mot de passe hashé (BCrypt)
CREATE TABLE users (
  id            BIGINT       NOT NULL AUTO_INCREMENT,
  name          VARCHAR(255) NOT NULL,
  email         VARCHAR(255) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role          ENUM('ROLE_ADMIN','ROLE_USER') DEFAULT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uk_users_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE author (
  id   BIGINT       NOT NULL AUTO_INCREMENT,
  name VARCHAR(255) NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE publisher (
  id   BIGINT       NOT NULL AUTO_INCREMENT,
  name VARCHAR(255) NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE game (
  id             BIGINT         NOT NULL AUTO_INCREMENT,
  name           VARCHAR(255)   NOT NULL,
  genre          VARCHAR(255)   NOT NULL,
  edition_number INT            NOT NULL,
  price          DECIMAL(10,2)  DEFAULT NULL,
  author_id      BIGINT         DEFAULT NULL,
  publisher_id   BIGINT         DEFAULT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_game_author    FOREIGN KEY (author_id)    REFERENCES author (id),
  CONSTRAINT fk_game_publisher FOREIGN KEY (publisher_id) REFERENCES publisher (id)
) ENGINE=InnoDB;

-- Commande : brouillon tant que paid = 0 ; archived pour l'historique
CREATE TABLE orders (
  id         BIGINT      NOT NULL AUTO_INCREMENT,
  user_id    BIGINT      NOT NULL,
  created_at DATETIME(6) NOT NULL,
  paid       BIT(1)      NOT NULL,
  delivered  BIT(1)      NOT NULL,
  archived   BIT(1)      NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

-- Ligne de commande (association commande-jeu) avec prix unitaire figé à l'achat
CREATE TABLE order_game (
  id         BIGINT         NOT NULL AUTO_INCREMENT,
  order_id   BIGINT         NOT NULL,
  game_id    BIGINT         NOT NULL,
  quantity   INT            NOT NULL,
  unit_price DECIMAL(38,2)  NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_order_game_order FOREIGN KEY (order_id) REFERENCES orders (id),
  CONSTRAINT fk_order_game_game  FOREIGN KEY (game_id)  REFERENCES game (id)
) ENGINE=InnoDB;

CREATE INDEX idx_game_author      ON game (author_id);
CREATE INDEX idx_game_publisher   ON game (publisher_id);
CREATE INDEX idx_orders_user      ON orders (user_id);
CREATE INDEX idx_order_game_order ON order_game (order_id);
CREATE INDEX idx_order_game_game  ON order_game (game_id);

-- ----------------------------------------------------------------------------
-- Données de démonstration du catalogue (les comptes sont créés via l'API
-- /api/auth/register afin que les mots de passe soient hashés par Spring).
-- ----------------------------------------------------------------------------
INSERT INTO author (name) VALUES ('Klaus Teuber'), ('Antoine Bauza'), ('Uwe Rosenberg');
INSERT INTO publisher (name) VALUES ('Kosmos'), ('Repos Production'), ('Z-Man Games');
INSERT INTO game (name, genre, edition_number, price, author_id, publisher_id) VALUES
  ('Catan',        'Stratégie', 1, 39.90, 1, 1),
  ('7 Wonders',    'Cartes',    2, 34.50, 2, 2),
  ('Agricola',     'Gestion',   1, 49.00, 3, 3);
