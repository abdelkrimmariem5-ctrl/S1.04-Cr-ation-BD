

-- Schema et search_path
CREATE SCHEMA IF NOT EXISTS BD_Matski;
SET search_path = BD_Matski;

-- CATEGORIES (catégories principales)
CREATE TABLE categorie (
    numcategorie SERIAL NOT NULL,
    libellecategorie VARCHAR(40),
    CONSTRAINT pk_categorie PRIMARY KEY (numcategorie)
);

-- SOUSCATEGORIE (remplace l'ancienne relation cat_numcategorie2)
CREATE TABLE souscategorie (
    numsouscategorie SERIAL NOT NULL,
    numcategorie INTEGER NOT NULL, -- FK vers categorie (parent)
    libellesouscategorie VARCHAR(40),
    CONSTRAINT pk_souscategorie PRIMARY KEY (numsouscategorie)
);

-- TYPEARTICLE
CREATE TABLE typearticle (
    codetype CHAR(3) NOT NULL,
    libelletype VARCHAR(40),
    CONSTRAINT pk_typearticle PRIMARY KEY (codetype)
);

-- ARTICLE : référence maintenant numsouscategorie (et plus numcategorie)
CREATE TABLE article (
    numarticle SERIAL NOT NULL,
    numsouscategorie INTEGER NOT NULL,
    codetype CHAR(3) NOT NULL,
    nomarticle VARCHAR(50),
    referenceinterne CHAR(10),
    codebarre CHAR(13),
    coutachat NUMERIC(10,2),
    CONSTRAINT pk_article PRIMARY KEY (numarticle)
);

-- CLIENT (sans colonnes d'adresse/contacts déplacées)
CREATE TABLE client (
    numclient SERIAL NOT NULL,
    codeliste VARCHAR(3) NOT NULL,
    codeetiquette VARCHAR(3) NOT NULL,
    nomclient VARCHAR(50),
    telephoneclient VARCHAR(20),
    mailclient VARCHAR(60),
    CONSTRAINT pk_client PRIMARY KEY (numclient)
);

-- ADRESSE : une adresse par client (1:1), PK = numclient (FK vers client)
CREATE TABLE adresse (
    numclient INTEGER NOT NULL, -- PK & FK vers client
    adresserueclient VARCHAR(50),
    adressecodepostalclient VARCHAR(10),
    adressevilleclient VARCHAR(40),
    adressepaysclient VARCHAR(30),
    CONSTRAINT pk_adresse PRIMARY KEY (numclient)
);

-- CONTACT : 1 ligne = 1 contact, FK vers client (plusieurs contacts possible par client)
CREATE TABLE contact (
    numcontact SERIAL NOT NULL,
    numclient INTEGER NOT NULL,
    nomcontact VARCHAR(50),
    telephonecontact VARCHAR(20),
    fonctioncontact VARCHAR(20),
    CONSTRAINT pk_contact PRIMARY KEY (numcontact)
);

-- COMMANDE (corrigée : numclient présent ; montantht et montantttc supprimés)
CREATE TABLE commande (
    numcommande SERIAL NOT NULL,
    numclient INTEGER NOT NULL,
    datecommande DATE NOT NULL,
    montantfrais NUMERIC(10,2),
    CONSTRAINT pk_commande PRIMARY KEY (numcommande)
);

-- DETAILCOMMANDE
CREATE TABLE detailcommande (
    numcommande INTEGER NOT NULL,
    numarticle INTEGER NOT NULL,
    quantitecommandee INTEGER,
    quantitelivree INTEGER,
    CONSTRAINT pk_detailcommande PRIMARY KEY (numcommande, numarticle)
);

-- ETIQUETTE
CREATE TABLE etiquette (
    codeetiquette CHAR(3) NOT NULL,
    libelleetiquette VARCHAR(70),
    codetypetva INTEGER,
    CONSTRAINT pk_etiquette PRIMARY KEY (codeetiquette)
);

-- LISTEPRIX
CREATE TABLE listeprix (
    codeliste CHAR(3) NOT NULL,
    libelleliste VARCHAR(20),
    CONSTRAINT pk_listeprix PRIMARY KEY (codeliste)
);

-- TARIFVENTE (prix par article / par liste)
CREATE TABLE tarifvente (
    numarticle INTEGER NOT NULL,
    codeliste CHAR(3) NOT NULL,
    prixvente NUMERIC(10,2),
    CONSTRAINT pk_tarifvente PRIMARY KEY (numarticle, codeliste)
);

-- Contraintes FK (après créations)
ALTER TABLE article
    ADD CONSTRAINT fk_article_estlie_typearti FOREIGN KEY (codetype) REFERENCES typearticle(codetype);

ALTER TABLE article
    ADD CONSTRAINT fk_article_appartient_souscat FOREIGN KEY (numsouscategorie) REFERENCES souscategorie(numsouscategorie);

ALTER TABLE souscategorie
    ADD CONSTRAINT fk_souscat_appartient_categorie FOREIGN KEY (numcategorie) REFERENCES categorie(numcategorie);

ALTER TABLE client
    ADD CONSTRAINT fk_client_dispose_listepri FOREIGN KEY (codeliste) REFERENCES listeprix(codeliste);

ALTER TABLE client
    ADD CONSTRAINT fk_client_regroupe_etiquett FOREIGN KEY (codeetiquette) REFERENCES etiquette(codeetiquette);

ALTER TABLE adresse
    ADD CONSTRAINT fk_adresse_client FOREIGN KEY (numclient) REFERENCES client(numclient) ON DELETE CASCADE;

ALTER TABLE contact
    ADD CONSTRAINT fk_contact_client FOREIGN KEY (numclient) REFERENCES client(numclient) ON DELETE CASCADE;

ALTER TABLE commande
    ADD CONSTRAINT fk_commande_appartien_client FOREIGN KEY (numclient) REFERENCES client(numclient);

ALTER TABLE detailcommande
    ADD CONSTRAINT fk_detailco_detailcom_article FOREIGN KEY (numarticle) REFERENCES article(numarticle);

ALTER TABLE detailcommande
    ADD CONSTRAINT fk_detailco_detailcom_commande FOREIGN KEY (numcommande) REFERENCES commande(numcommande);

ALTER TABLE tarifvente
    ADD CONSTRAINT fk_tarifven_tarifvent_article FOREIGN KEY (numarticle) REFERENCES article(numarticle);

ALTER TABLE tarifvente
    ADD CONSTRAINT fk_tarifven_tarifvent_listepri FOREIGN KEY (codeliste) REFERENCES listeprix(codeliste);


-- ========== INSERTS D'EXEMPLE (migration des données initiales) ==========
-- NOTE: j'ai reformaté les INSERTs client pour correspondre au nouveau schéma client
-- (numclient, codeliste, codeetiquette, nomclient, telephoneclient, mailclient)

INSERT INTO categorie (numcategorie, libellecategorie) VALUES
(1, 'Matériel ski alpins'),
(2, 'Matériel de snowboard'),
(3, 'Matériel ski nordique'),
(4, 'Matériel ski montagne');

-- Les autres lignes du dump initial qui étaient des "sous-catégories" deviennent des lignes dans souscategorie
INSERT INTO souscategorie (numcategorie, libellesouscategorie) VALUES
(1, 'Chaussures'),   -- origine: numcategorie 5 dans dump initial
(1, 'Skis'),         -- origine: 6
(1, 'Batons'),       -- 7
(2, 'Chaussures'),   -- 8
(2, 'Snowboards'),   -- 9
(3, 'Chaussures'),   -- 10
(3, 'Batons'),       -- 11
(3, 'Skis'),         -- 12
(4, 'Paret'),        -- 13
(4, 'Luges'),        -- 14
(6, 'Polyvalent'),   -- etc. (attention : ces libellés originaux provenaient de l'ancien dump)
(6, 'Freestyle'),
(6, 'Racing'),
(6, 'Freeride'),
(6, 'Randonnée'),
(9, 'Polyvalent'),
(9, 'Freestyle'),
(9, 'Alpine'),
(9, 'Freeride'),
(12, 'Skating'),
(12, 'Alternatif');

-- TYPEARTICLE données
INSERT INTO typearticle VALUES
('C', 'Consommable'),
('P', 'Produit Stockable'),
('S', 'Service');

-- ARTICLES : exemple (numsouscategorie doit référence vals existantes ci-dessus)
-- ATTENTION : j'ai replacé les num de sous-catégories de façon illustrative.
-- Tu devras ajuster numsouscategorie selon le mapping réel souhaité.
INSERT INTO article (numarticle, numsouscategorie, codetype, nomarticle, referenceinterne, codebarre, coutachat) VALUES
(1, 2, 'P', 'SLIDY', 'PA1236', '3245673451456', 3.20),
(2, 2, 'P', 'QUICKY', 'PA1237', '3245674451456', 3.00),
(3, 2, 'P', 'WEEZ 2', 'PA1238', '3245673451457', 16.00),
(4, 2, 'P', 'WAVE1', 'PA1239', '3245673451458', 10.00),
(5, 2, 'P', 'WEEZ  1', 'PA1240', '3245673451460', 8.20),
(6, 2, 'P', 'WAVE 2', 'PA1241', '3245673451461', 12.00),
(7, 3, 'P', 'YOONER', 'PA1242', '3245673451462', 0.00),
(8, 5, 'P', 'GHOST  90', 'PA1243', '3245673451463', 100.00),
(9, 5, 'P', 'LIVE FIT 60', 'PA1244', '3245673451464', 60.00),
(10, 5, 'P', 'LIVE FIT 70', 'PA1245', '3245673451465', 65.00),
(11, 5, 'P', 'QUES MAX 110', 'PA1246', '3245673451466', 180.00),
(12, 5, 'P', 'QUES MAX BC 120', 'PA1247', '3245673451467', 220.00),
(13, 5, 'P', 'LIVE FIT 130', 'PA1248', '3245673451468', 130.00),
(14, 5, 'P', 'X PRO 110', 'PA1249', '3245673451469', 170.00),
(15, 6, 'P', 'Q-90', 'PA1250', '3245673451470', 280.00),
(16, 6, 'P', 'Q-LAB', 'PA1251', '3245673451471', 550.00),
(17, 6, 'P', 'Q-115', 'PA1252', '3245673451472', 380.00),
(18, 6, 'P', 'Q-85', 'PA1253', '3245673451473', 250.00),
(19, 6, 'P', 'Q-98', 'PA1254', '3245673451474', 350.00),
(20, 8, 'P', 'EXPERIENCE 83 TPX', 'PA1234', '3245673451236', 255.00),
(21, 8, 'P', 'SMOKE', 'PA1255', '3245673451475', 230.00),
(22, 8, 'P', 'VR27', 'PA1256', '3245673451476', 150.00),
(23, 8, 'P', 'X-LANDER 6.0', 'PA1257', '3245673451477', 95.60),
(24, 8, 'P', 'VR07', 'PA1258', '3245673451478', 300.00),
(25, 8, 'P', 'AFFINITY AIR', 'PA1259', '3245673451479', 200.00),
(26, 8, 'P', 'BBR 9.0', 'PA1260', '3245673451480', 380.00),
(27, 8, 'P', 'VANTAGE ALIBI', 'PA1261', '3245673451481', 200.00),
(28, 9, 'P', 'SL SERIE', 'PA1235', '3245673451456', 345.00),
(29, 9, 'P', 'XLT', 'PA1262', '3245673451482', 260.00),
(30, 9, 'P', 'SICKSTICK', 'PA1263', '3245673451483', 230.00),
(31, 9, 'P', 'RESERVE', 'PA1264', '3245673451484', 230.00),
(32, 9, 'P', 'DERVY', 'PA1265', '3245673451485', 160.00);

-- LISTEPRIX
INSERT INTO listeprix VALUES
('E', 'Liste prix euros'),
('D', 'Liste prix dollars'),
('S', 'Liste prix special'),
('P', 'Liste prix promotion');

-- ETIQUETTE
INSERT INTO etiquette VALUES
('FR', 'Client Francais', 1),
('GB', 'Client Anglais', 2),
('CH', 'Client Suisse', 2),
('AT', 'Client Autrichien', 3),
('IT', 'Client Italien', 3);

-- CLIENTS (on ne met plus les colonnes d'adresse/contact ici)
INSERT INTO client (numclient, codeliste, codeetiquette, nomclient, telephoneclient, mailclient) VALUES
(1, 'E', 'FR', 'GO Sport Agen', '043423245476', 'gosportA@gmail.fr'),
(2, 'E', 'FR', 'GO Sport Albi', '043623245476', 'gosportAlbi@gmail.fr'),
(3, 'E', 'FR', 'GO Sport Nantes', '044023245476', 'gosportNantes@gmail.fr'),
(4, 'E', 'FR', 'GO Sport Aulnay', '044223245476', 'gosportAnnecy@gmail.fr'),
(5, 'E', 'FR', 'GO Sport Paris 12', '044423245476', 'gosportAnnecy@gmail.fr'),
(6, 'E', 'FR', 'GO Sport Orange', '044523245476', 'gosportAnnecy@gmail.fr'),
(7, 'E', 'FR', 'GO Sport Perpignan', '044623245476', 'gosportAnnecy@gmail.fr'),
(8, 'E', 'CH', 'OCHSNER Sport Neuchatel', '0336237250', 'ochsnerneu@gmail.cf'),
(9, 'E', 'CH', 'OCHSNER Sport Bull', '0337237250', 'ochsnerbulle@gmail.cf'),
(10, 'E', 'CH', 'OCHSNER Sport Luzern', '0338237250', 'ochsnerluzern@gmail.cf'),
(11, 'E', 'CH', 'OCHSNER Sport Stans', '0334237250', 'ochsnerstans@gmail.cf'),
(12, 'E', 'AT', 'SPORT 2000 Natter Talstation Bergbahnen', '43535666603', 'sportnatter@gmail.cf'),
(13, 'E', 'AT', 'Olympiaplatz 2 EKZ Stadion Center', '43635666603', 'olym@gmail.cf'),
(14, 'E', 'AT', 'SPORT 2000 Bich', '43735666606', 'sportbich@gmail.cf'),
(15, 'E', 'IT', 'Foot Locker Rome', '390676985609', 'footlockerrome@gmail.cf'),
(16, 'E', 'IT', 'Foot Locker Firenze', '390776985609', 'footlockerfirenze@gmail.cf'),
(17, 'E', 'IT', 'The North Face Pavia', '390876985609', 'footlockerpavia@gmail.cf'),
(18, 'E', 'IT', 'The North Face Reggio', '390576985609', 'footlockerrome@gmail.cf'),
(19, 'E', 'GB', 'Nike Town', '442076604453', 'nikelondon@gmail.cf'),
(20, 'E', 'GB', 'Lillywhites', '442076604453', 'Lilly@gmail.cf');

-- ADRESSES (migration des colonnes d'adresse du dump initial vers la table adresse)
INSERT INTO adresse (numclient, adresserueclient, adressecodepostalclient, adressevilleclient, adressepaysclient) VALUES
(1, 'Zac agen Sud', '47000', 'Agen', 'France'),
(2, '50 route de Saint Juery', '81000', 'Albi', 'France'),
(3, 'Place de Bretagne', '74000', 'Annecy', 'France'),
(4, 'O Parinot', '93600', 'Aulnay sous Bois', 'France'),
(5, '135 rue Daumesnil', '75012', 'Paris', 'France'),
(6, 'Les vignes', '84100', 'Orange', 'France'),
(7, '1050 Avenue d''Espagne', '66000', 'Perpignan', 'France'),
(8, '10 Rue de la pierre à Mazel', '2000', 'Neuchâtel', 'Suisse'),
(9, '4 rue de l''europe', '1630', 'Bulle', 'Suisse'),
(10, '50 Hertensteinstrasse', '6004', 'Luzerun', 'Suisse'),
(11, '88 Stansstaderstrasse', '6370', 'Stans', 'Suisse'),
(12, 'Hinterbündt 380', '6881', 'Mellau', 'Autriche'),
(13, 'Hinterbündt 380', '1020', 'Wien', 'Autriche'),
(14, 'Bichlstraße 7', '6370', 'Kitzbühel', 'Autriche'),
(15, 'Via Tuscolana 855', '174', 'Rome', 'Italie'),
(16, 'Borgo S. Lorenzo, 19/R', '50123', 'Firenze FI', 'Italie'),
(17, 'Corso Str. Nuova, 24', '27100', 'Pavia', 'Italie'),
(18, 'Corso Giuseppe Garibaldi 11', '42121', 'Reggio Emilia RE', 'Italie'),
(19, '236 Oxford St', '11345', 'Londres', 'Royaume-Uni'),
(20, '24-36 Regent St', '42121', 'Londres', 'Royaume-Uni');

-- CONTACTS (migration : chaque contact1/contact2 de l'ancien dump devient 1 ligne dans contact)
INSERT INTO contact (numclient, nomcontact, telephonecontact, fonctioncontact) VALUES
(1, 'Fallon', '043423245477', 'Commercial'),
(1, 'Colquit', '043423245478', 'Responsable'),
(2, 'Darigan', '043623245477', 'Responsable'),
(2, 'Caney', '043623245478', 'Responsable ventes'),
(3, 'Mudrell', '044023245477', 'Acheteur'),
(3, 'Layton', '044023245478', 'Responsable'),
(4, 'Betser', '044223245477', 'Vendeur'),
(4, 'Polet', '044223245478', 'Accueil'),
(5, 'Weaver', '044423245477', 'Commercial'),
(5, 'Doge', '044423245478', 'Responsable'),
(6, 'Noades', '044523245477', 'Acheteur'),
(6, 'Stegers', '044523245478', 'Commercial'),
(7, 'Alessandrucci', '044623245477', 'Accueil'),
(7, 'Rosson', '044623245478', 'Responsable'),
(8, 'Veermer', '0336237251', 'Accueil'),
(8, 'Keerl', '0336237252', 'Responsable ventes'),
(9, 'Riddeough', '0337237251', 'Acheteur'),
(9, 'Fitz', '0337237251', 'Commercial'),
(10, 'Maclan', '0338237251', 'Commercial'),
(10, 'Saudra', '0338237252', 'Responsable ventes'),
(11, 'Paolino', '0334237251', 'Accueil'),
(11, 'Odde', '0334237252', 'Commercial'),
(12, 'Emeney', '43535666604', 'Accueil'),
-- client 12 had no contact2
(13, 'Keymer', '43635666604', 'Accueil'),
(13, 'Dutteridge', '43635666605', 'Vendeur'),
(14, 'Heady', '43735666605', 'Commercial'),
(14, 'Piddletown', '43735666603', 'Vendeur'),
(15, 'Heady', '390676985610', 'Commercial'),
(15, 'Piddletown', '390676985608', 'Vendeur'),
(16, 'Heady', '390776985610', 'Accueil'),
(16, 'Piddletown', '390776985608', 'Vendeur'),
(17, 'Heady', '390876985610', 'Commercial'),
-- client 17 had no contact2
(18, 'Heady', '390576985610', 'Accueil'),
-- client 18 had no contact2
(19, 'Kirkwood', '442076604454', 'Acheteur'),
(19, 'Benny', '442076604455', 'Vendeur'),
(20, 'Forbes', '442176604454', 'Accueil'),
(20, 'Easum', '442176604455', 'Acheteur');

-- COMMANDE : ajustée (numcommande, numclient, datecommande, montantfrais)
-- Les anciens montants HT/TTC sont supprimés (comme demandé).
INSERT INTO commande (numcommande, numclient, datecommande, montantfrais) VALUES
(1, 1, '2022-07-12', 0.00),
(2, 2, '2022-07-12', 0.00),
(3, 3, '2022-07-12', 0.00),
(4, 4, '2022-07-12', 0.00),
(5, 5, '2022-07-12', 0.00),
(6, 8, '2022-07-12', 0.00),
(7, 9, '2022-07-12', 0.00),
(8, 12, '2022-07-12', 200.00),
(9, 13, '2022-07-12', 200.00),
(10, 16, '2022-07-12', 200.00),
(11, 17, '2022-07-12', 0.00),
(12, 1, '2022-08-01', 0.00),
(13, 2, '2022-08-01', 0.00),
(14, 3, '2022-08-01', 0.00),
(15, 4, '2022-08-01', 0.00),
(16, 5, '2022-08-01', 0.00),
(17, 8, '2022-08-01', 0.00),
(18, 9, '2022-08-01', 0.00),
(19, 12, '2022-08-01', 200.00),
(20, 13, '2022-08-01', 200.00),
(21, 16, '2022-08-01', 200.00),
(22, 17, '2022-08-01', 200.00),
(23, 1, '2022-09-10', 0.00),
(24, 2, '2022-09-10', 0.00),
(25, 3, '2022-09-10', 0.00),
(26, 8, '2022-09-10', 0.00),
(27, 9, '2022-09-10', 0.00),
(28, 10, '2022-09-10', 0.00),
(29, 11, '2022-09-10', 0.00),
(30, 12, '2022-09-10', 200.00),
(31, 16, '2022-09-10', 200.00),
(32, 17, '2022-09-10', 200.00);

-- DETAILCOMMANDE : mêmes données que précédemment (non modifiées)
INSERT INTO detailcommande VALUES (1, 1, 10, 10);
INSERT INTO detailcommande VALUES (1, 5, 15, 10);
INSERT INTO detailcommande VALUES (1, 10, 15, 15);
INSERT INTO detailcommande VALUES (1, 11, 10, 10);
INSERT INTO detailcommande VALUES (2, 1, 10, 10);
INSERT INTO detailcommande VALUES (2, 17, 20, 20);
INSERT INTO detailcommande VALUES (2, 18, 20, 20);
INSERT INTO detailcommande VALUES (3, 3, 8, 0);
INSERT INTO detailcommande VALUES (3, 4, 15, 0);
INSERT INTO detailcommande VALUES (3, 5, 18, 0);
INSERT INTO detailcommande VALUES (4, 20, 8, 8);
INSERT INTO detailcommande VALUES (5, 21, 5, 5);
INSERT INTO detailcommande VALUES (5, 22, 7, 5);
INSERT INTO detailcommande VALUES (5, 23, 9, 9);
INSERT INTO detailcommande VALUES (5, 24, 4, 4);
INSERT INTO detailcommande VALUES (6, 31, 7, 7);
INSERT INTO detailcommande VALUES (7, 32, 10, 10);
INSERT INTO detailcommande VALUES (8, 30, 15, 15);
INSERT INTO detailcommande VALUES (9, 29, 15, 15);
INSERT INTO detailcommande VALUES (9, 28, 15, 15);
INSERT INTO detailcommande VALUES (9, 32, 15, 15);
INSERT INTO detailcommande VALUES (10, 25, 20, 20);
INSERT INTO detailcommande VALUES (10, 26, 25, 25);
INSERT INTO detailcommande VALUES (10, 27, 25, 25);
INSERT INTO detailcommande VALUES (11, 25, 20, 20);
INSERT INTO detailcommande VALUES (11, 26, 25, 25);
INSERT INTO detailcommande VALUES (11, 27, 25, 25);
INSERT INTO detailcommande VALUES (12, 25, 20, 20);
INSERT INTO detailcommande VALUES (12, 26, 25, 25);
INSERT INTO detailcommande VALUES (12, 27, 25, 25);
INSERT INTO detailcommande VALUES (13, 1, 10, 10);
INSERT INTO detailcommande VALUES (13, 5, 15, 10);
INSERT INTO detailcommande VALUES (13, 10, 15, 15);
INSERT INTO detailcommande VALUES (13, 11, 12, 12);
INSERT INTO detailcommande VALUES (14, 1, 12, 12);
INSERT INTO detailcommande VALUES (14, 17, 20, 22);
INSERT INTO detailcommande VALUES (14, 18, 20, 22);
INSERT INTO detailcommande VALUES (15, 3, 8, 8);
INSERT INTO detailcommande VALUES (15, 4, 15, 15);
INSERT INTO detailcommande VALUES (15, 5, 18, 18);
INSERT INTO detailcommande VALUES (15, 20, 18, 18);
INSERT INTO detailcommande VALUES (16, 31, 17, 17);
INSERT INTO detailcommande VALUES (17, 32, 10, 10);
INSERT INTO detailcommande VALUES (18, 30, 15, 15);
INSERT INTO detailcommande VALUES (19, 29, 15, 15);
INSERT INTO detailcommande VALUES (19, 28, 15, 15);
INSERT INTO detailcommande VALUES (19, 32, 15, 15);
INSERT INTO detailcommande VALUES (20, 25, 20, 20);
INSERT INTO detailcommande VALUES (20, 26, 5, 5);
INSERT INTO detailcommande VALUES (20, 27, 5, 5);
INSERT INTO detailcommande VALUES (21, 25, 20, 20);
INSERT INTO detailcommande VALUES (21, 26, 5, 5);
INSERT INTO detailcommande VALUES (21, 27, 5, 5);
INSERT INTO detailcommande VALUES (22, 25, 20, 20);
INSERT INTO detailcommande VALUES (22, 26, 5, 5);
INSERT INTO detailcommande VALUES (22, 27, 25, 25);
INSERT INTO detailcommande VALUES (22, 2, 25, 25);
INSERT INTO detailcommande VALUES (23, 6, 10, 10);
INSERT INTO detailcommande VALUES (23, 5, 15, 10);
INSERT INTO detailcommande VALUES (23, 2, 15, 15);
INSERT INTO detailcommande VALUES (23, 19, 12, 12);
INSERT INTO detailcommande VALUES (24, 1, 12, 12);
INSERT INTO detailcommande VALUES (24, 8, 20, 22);
INSERT INTO detailcommande VALUES (24, 9, 20, 22);
INSERT INTO detailcommande VALUES (25, 12, 8, 8);
INSERT INTO detailcommande VALUES (25, 13, 15, 15);
INSERT INTO detailcommande VALUES (25, 5, 18, 18);
INSERT INTO detailcommande VALUES (25, 14, 18, 18);
INSERT INTO detailcommande VALUES (26, 18, 17, 17);
INSERT INTO detailcommande VALUES (27, 18, 10, 10);
INSERT INTO detailcommande VALUES (27, 17, 10, 10);
INSERT INTO detailcommande VALUES (27, 16, 10, 10);
INSERT INTO detailcommande VALUES (27, 15, 10, 10);
INSERT INTO detailcommande VALUES (28, 30, 15, 15);
INSERT INTO detailcommande VALUES (28, 8, 15, 15);
INSERT INTO detailcommande VALUES (28, 9, 15, 15);
INSERT INTO detailcommande VALUES (29, 19, 15, 15);
INSERT INTO detailcommande VALUES (29, 1, 15, 15);
INSERT INTO detailcommande VALUES (29, 16, 15, 15);
INSERT INTO detailcommande VALUES (30, 25, 20, 20);
INSERT INTO detailcommande VALUES (30, 19, 5, 5);
INSERT INTO detailcommande VALUES (30, 27, 5, 5);
INSERT INTO detailcommande VALUES (31, 25, 15, 15);
INSERT INTO detailcommande VALUES (32, 26, 15, 15);

-- TARIFVENTE (exemples, inchangés)
INSERT INTO tarifvente VALUES (1, 'E', 4.50);
INSERT INTO tarifvente VALUES (2, 'E', 3.50);
INSERT INTO tarifvente VALUES (3, 'E', 19.00);
INSERT INTO tarifvente VALUES (4, 'E', 12.00);
INSERT INTO tarifvente VALUES (5, 'E', 10.00);
INSERT INTO tarifvente VALUES (6, 'E', 14.00);
INSERT INTO tarifvente VALUES (7, 'E', 55.00);
INSERT INTO tarifvente VALUES (8, 'E', 170.00);
INSERT INTO tarifvente VALUES (9, 'E', 100.00);
INSERT INTO tarifvente VALUES (10, 'E', 120.00);
INSERT INTO tarifvente VALUES (11, 'E', 320.00);
INSERT INTO tarifvente VALUES (12, 'E', 400.00);
INSERT INTO tarifvente VALUES (13, 'E', 220.00);
INSERT INTO tarifvente VALUES (14, 'E', 300.00);
INSERT INTO tarifvente VALUES (15, 'E', 350.00);
INSERT INTO tarifvente VALUES (16, 'E', 650.00);
INSERT INTO tarifvente VALUES (17, 'E', 500.00);
INSERT INTO tarifvente VALUES (18, 'E', 350.00);
INSERT INTO tarifvente VALUES (19, 'E', 400.00);
INSERT INTO tarifvente VALUES (20, 'E', 548.00);
INSERT INTO tarifvente VALUES (21, 'E', 400.00);
INSERT INTO tarifvente VALUES (22, 'E', 250.00);
INSERT INTO tarifvente VALUES (23, 'E', 132.40);
INSERT INTO tarifvente VALUES (24, 'E', 500.00);
INSERT INTO tarifvente VALUES (25, 'E', 320.00);
INSERT INTO tarifvente VALUES (26, 'E', 500.00);
INSERT INTO tarifvente VALUES (27, 'E', 548.00);
INSERT INTO tarifvente VALUES (28, 'E', 549.00);
INSERT INTO tarifvente VALUES (29, 'E', 470.00);
INSERT INTO tarifvente VALUES (30, 'E', 430.00);
INSERT INTO tarifvente VALUES (31, 'E', 410.00);
INSERT INTO tarifvente VALUES (32, 'E', 300.00);

-- Fin du script SQL